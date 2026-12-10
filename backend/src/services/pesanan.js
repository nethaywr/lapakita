// Seluruh aturan checkout ada di sini: hitung harga, cek syarat, simpan pesanan.
const { GalatApi } = require('../middleware/error');
const jadwal = require('./jadwal');

const MINIMUM_BELANJA = 30000;
const BIAYA_LAYANAN = 2000;

const METODE_BAYAR = [
  'OVO',
  'DANA',
  'ShopeePay / SPayLater',
  'GoPay / GoPay Tabungan by Jago',
  'QRIS',
  'BCA Virtual Account',
  'Mandiri Virtual Account',
  'BRI Virtual Account',
  'BNI Virtual Account',
  'COD (bayar tunai ke kurir)',
];
const metodeCOD = (m) => m.startsWith('COD');

const rupiah = (n) => `Rp ${n.toLocaleString('id-ID')}`;
const ongkirUntuk = (jarakKm) => (jarakKm <= 2 ? 5000 : 8000);

function potongan(v, subtotal, ongkir) {
  if (v.jenis === 'persen') return Math.min(Math.floor((subtotal * v.nilai) / 100), v.maks_diskon);
  if (v.jenis === 'ongkir') return ongkir;
  return Math.min(v.nilai, subtotal);
}

function alasanVoucher(v, subtotal, pernahPesan) {
  if (v.hanya_pertama && pernahPesan) return 'Hanya untuk pesanan pertama';
  if (subtotal < v.minimum_belanja) return `Belanja minimal ${rupiah(v.minimum_belanja)}`;
  return null;
}

// q = db atau klien transaksi. kunci = true saat benar-benar membuat pesanan.
async function pernahPesan(q, penggunaId) {
  const { rows } = await q.query(
    "SELECT 1 FROM pesanan WHERE pengguna_id = $1 AND status <> 'Dibatalkan' LIMIT 1",
    [penggunaId],
  );
  return rows.length > 0;
}

// Menghitung isi keranjang jadi ringkasan harga. `masalah` berisi alasan kalau belum bisa dipesan.
async function hitung(q, penggunaId, voucherKode, kunci = false) {
  const { rows: item } = await q.query(
    `SELECT k.produk_id, k.jumlah, k.catatan, p.nama, p.satuan, p.lapak, p.harga, p.tersedia,
            p.pasar_id, s.nama AS pasar, s.jarak_km::float AS jarak_km, s.dalam_jangkauan,
            to_char(s.jam_tutup, 'HH24:MI') AS jam_tutup
     FROM keranjang_item k
     JOIN produk p ON p.id = k.produk_id
     JOIN pasar s ON s.id = p.pasar_id
     WHERE k.pengguna_id = $1
     ORDER BY k.produk_id
     ${kunci ? 'FOR UPDATE OF k' : ''}`,
    [penggunaId],
  );
  const hasil = {
    item,
    pasar: null,
    subtotal: 0,
    ongkir: 0,
    biaya_layanan: 0,
    diskon: 0,
    total: 0,
    voucher: null,
    minimum_belanja: MINIMUM_BELANJA,
    masalah: null,
  };
  if (item.length === 0) {
    hasil.masalah = { kode: 'KERANJANG_KOSONG', pesan: 'Keranjang masih kosong' };
    return hasil;
  }
  const pasar = item[0];
  hasil.pasar = {
    id: pasar.pasar_id,
    nama: pasar.pasar,
    jarak_km: pasar.jarak_km,
    jam_tutup: pasar.jam_tutup,
    dalam_jangkauan: pasar.dalam_jangkauan,
  };
  hasil.subtotal = item.reduce((j, r) => j + r.harga * r.jumlah, 0);
  hasil.ongkir = ongkirUntuk(pasar.jarak_km);
  hasil.biaya_layanan = BIAYA_LAYANAN;

  if (item.some((r) => r.pasar_id !== pasar.pasar_id)) {
    hasil.masalah = { kode: 'BEDA_PASAR', pesan: 'Satu pesanan hanya boleh dari satu pasar' };
  } else if (item.some((r) => !r.tersedia)) {
    const nama = item.filter((r) => !r.tersedia).map((r) => r.nama).join(', ');
    hasil.masalah = { kode: 'PRODUK_HABIS', pesan: `Tidak tersedia: ${nama}` };
  } else if (!pasar.dalam_jangkauan) {
    hasil.masalah = { kode: 'DI_LUAR_JANGKAUAN', pesan: `${pasar.pasar} di luar jangkauan pengantaran` };
  } else if (hasil.subtotal < MINIMUM_BELANJA) {
    hasil.masalah = { kode: 'MINIMUM_BELANJA', pesan: `Minimum belanja ${rupiah(MINIMUM_BELANJA)}` };
  }

  if (voucherKode) {
    const { rows } = await q.query('SELECT * FROM voucher WHERE kode = $1 AND aktif', [String(voucherKode).toUpperCase()]);
    if (rows.length === 0) {
      hasil.masalah = hasil.masalah || { kode: 'VOUCHER_TIDAK_ADA', pesan: 'Voucher tidak ditemukan' };
    } else {
      const alasan = alasanVoucher(rows[0], hasil.subtotal, await pernahPesan(q, penggunaId));
      if (alasan) {
        hasil.masalah = hasil.masalah || { kode: 'VOUCHER_TIDAK_BISA', pesan: alasan };
      } else {
        hasil.voucher = rows[0].kode;
        hasil.diskon = potongan(rows[0], hasil.subtotal, hasil.ongkir);
      }
    }
  }
  hasil.total = hasil.subtotal + hasil.ongkir + hasil.biaya_layanan - hasil.diskon;
  return hasil;
}

async function nomorBerikut(q, tanggal) {
  const prefix = `LPK-${tanggal.slice(2, 4)}${tanggal.slice(5, 7)}${tanggal.slice(8, 10)}-`;
  const { rows } = await q.query('SELECT count(*)::int AS n FROM pesanan WHERE kode LIKE $1', [`${prefix}%`]);
  return `${prefix}${String(rows[0].n + 1).padStart(3, '0')}`;
}

// Membuat pesanan. Harus dipanggil di dalam transaksi (db.transaksi).
async function buatPesanan(q, penggunaId, masuk, waktu) {
  await q.query('SELECT pg_advisory_xact_lock(4242)'); // supaya nomor pesanan tidak kembar
  const hari = masuk.hari;
  const batch = masuk.batch;
  if (hari !== 0 && hari !== 1) throw new GalatApi(400, 'HARI_SALAH', 'hari harus 0 (hari ini) atau 1 (besok)');
  if (![1, 2, 3].includes(batch)) throw new GalatApi(400, 'BATCH_SALAH', 'batch harus 1, 2, atau 3');
  if (!METODE_BAYAR.includes(masuk.metode_bayar)) {
    throw new GalatApi(400, 'METODE_SALAH', 'Metode pembayaran tidak dikenal');
  }

  const h = await hitung(q, penggunaId, masuk.voucher, true);
  if (h.masalah) throw new GalatApi(409, h.masalah.kode, h.masalah.pesan);

  const slot = jadwal.slotUntuk(hari, jadwal.keMenit(h.pasar.jam_tutup), waktu.menit)[batch - 1];
  if (!slot.tersedia) {
    throw new GalatApi(409, 'SLOT_TUTUP', `${slot.nama} ${hari === 0 ? 'hari ini' : 'besok'} sudah tidak bisa dipesan`);
  }

  // Alamat bisa berupa id alamat tersimpan, data alamat langsung (dari aplikasi), atau alamat utama.
  let al;
  const langsung = masuk.alamat;
  if (langsung && langsung.penerima && langsung.hp && langsung.alamat) {
    al = [{
      penerima: String(langsung.penerima).trim().slice(0, 300),
      hp: String(langsung.hp).trim().slice(0, 300),
      alamat: String(langsung.alamat).trim().slice(0, 300),
    }];
  } else if (masuk.alamat_id) {
    al = (await q.query('SELECT * FROM alamat WHERE id = $1 AND pengguna_id = $2', [masuk.alamat_id, penggunaId])).rows;
  } else {
    al = (await q.query('SELECT * FROM alamat WHERE pengguna_id = $1 AND bawaan', [penggunaId])).rows;
  }
  if (al.length === 0) throw new GalatApi(409, 'ALAMAT_KOSONG', 'Pilih atau tambahkan alamat pengantaran dulu');

  const kode = await nomorBerikut(q, waktu.tanggal);
  const { rows: ps } = await q.query(
    `INSERT INTO pesanan (kode, pengguna_id, pasar_id, penerima, hp, alamat, catatan_kurir, tanggal_kirim, batch,
                          subtotal, ongkir, biaya_layanan, diskon, total, metode_bayar, voucher_kode)
     VALUES ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15,$16)
     RETURNING id, kode`,
    [
      kode, penggunaId, h.pasar.id, al[0].penerima, al[0].hp, al[0].alamat,
      String(masuk.catatan_kurir || '').trim().slice(0, 300),
      jadwal.tambahHari(waktu.tanggal, hari), batch,
      h.subtotal, h.ongkir, h.biaya_layanan, h.diskon, h.total, masuk.metode_bayar, h.voucher,
    ],
  );
  const pesananId = ps[0].id;
  for (const r of h.item) {
    await q.query(
      `INSERT INTO item_pesanan (pesanan_id, produk_id, nama, satuan, lapak, harga_satuan, jumlah, catatan)
       VALUES ($1,$2,$3,$4,$5,$6,$7,$8)`,
      [pesananId, r.produk_id, r.nama, r.satuan, r.lapak, r.harga, r.jumlah, r.catatan],
    );
  }
  await q.query("INSERT INTO riwayat_status (pesanan_id, status) VALUES ($1, 'Pesanan Diterima')", [pesananId]);
  await q.query('DELETE FROM keranjang_item WHERE pengguna_id = $1', [penggunaId]);
  return { id: pesananId, kode: ps[0].kode, total: h.total, metode_bayar: masuk.metode_bayar, cod: metodeCOD(masuk.metode_bayar) };
}

module.exports = { hitung, buatPesanan, pernahPesan, alasanVoucher, potongan, METODE_BAYAR, MINIMUM_BELANJA, BIAYA_LAYANAN };
