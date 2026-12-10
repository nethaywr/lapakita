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

async function pernahPesan(q, penggunaId) {
  const { rows } = await q.query(
    "SELECT 1 FROM pesanan WHERE pengguna_id = $1 AND status <> 'Dibatalkan' LIMIT 1",
    [penggunaId],
  );
  return rows.length > 0;
}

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

async function buatPesanan(q, penggunaId, masuk, waktu) {
  await q.query('SELECT pg_advisory_xact_lock(4242)');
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

const URUTAN_STATUS = ['Pesanan Diterima', 'Sedang Belanja di Pasar', 'Sedang Dikemas', 'Dalam Pengiriman', 'Selesai'];
const BATAS_KOMPLAIN_JAM = 2;

async function majukanStatus(q, penggunaId, id) {
  const { rows } = await q.query('SELECT status FROM pesanan WHERE id = $1 AND pengguna_id = $2 FOR UPDATE', [id, penggunaId]);
  if (rows.length === 0) throw new GalatApi(404, 'PESANAN_TIDAK_ADA', 'Pesanan tidak ditemukan');
  const i = URUTAN_STATUS.indexOf(rows[0].status);
  if (i < 0 || i >= URUTAN_STATUS.length - 1) {
    throw new GalatApi(409, 'STATUS_AKHIR', `Pesanan sudah ${rows[0].status}, tidak bisa dimajukan lagi`);
  }
  const baru = URUTAN_STATUS[i + 1];
  await q.query(
    "UPDATE pesanan SET status = $1, selesai_pada = CASE WHEN $1 = 'Selesai' THEN now() ELSE selesai_pada END WHERE id = $2",
    [baru, id],
  );
  await q.query('INSERT INTO riwayat_status (pesanan_id, status) VALUES ($1, $2)', [id, baru]);
  return { id, status: baru };
}

// Batalkan pesanan secara langsung oleh pembeli (hanya saat status masih 'Pesanan Diterima').
async function batalkanPesanan(q, penggunaId, id) {
  const { rows: ps } = await q.query('SELECT * FROM pesanan WHERE id = $1 AND pengguna_id = $2 FOR UPDATE', [id, penggunaId]);
  if (ps.length === 0) throw new GalatApi(404, 'PESANAN_TIDAK_ADA', 'Pesanan tidak ditemukan');
  const p = ps[0];
  if (p.status !== 'Pesanan Diterima') {
    throw new GalatApi(409, 'TIDAK_BISA_BATAL', 'Pesanan sudah diproses di pasar sehingga tidak bisa dibatalkan');
  }

  await q.query("UPDATE pesanan SET status = 'Dibatalkan' WHERE id = $1", [id]);
  await q.query("INSERT INTO riwayat_status (pesanan_id, status) VALUES ($1, 'Dibatalkan')", [id]);

  const bayarDimuka = !metodeCOD(p.metode_bayar);
  const refund = bayarDimuka ? p.total : 0;
  if (refund > 0) {
    await q.query('UPDATE pengguna SET saldo = saldo + $1 WHERE id = $2', [refund, penggunaId]);
    await q.query(
      'INSERT INTO mutasi_saldo (pengguna_id, keterangan, jumlah) VALUES ($1, $2, $3)',
      [penggunaId, `Pesanan ${p.kode} dibatalkan`, refund],
    );
  }

  const { rows: penggunaBaru } = await q.query('SELECT saldo FROM pengguna WHERE id = $1', [penggunaId]);
  return { id, status: 'Dibatalkan', refund, saldo: penggunaBaru[0].saldo };
}

async function beriUlasan(q, penggunaId, id, bintang, ulasan) {
  if (!Number.isInteger(bintang) || bintang < 1 || bintang > 5) {
    throw new GalatApi(400, 'BINTANG_SALAH', 'Bintang harus angka 1 sampai 5');
  }
  const { rows } = await q.query(
    `UPDATE pesanan SET bintang = $1, ulasan = $2
     WHERE id = $3 AND pengguna_id = $4 AND status = 'Selesai' AND bintang IS NULL
     RETURNING id, bintang, ulasan`,
    [bintang, String(ulasan || '').trim().slice(0, 500), id, penggunaId],
  );
  if (rows.length === 0) {
    throw new GalatApi(409, 'TIDAK_BISA_ULAS', 'Ulasan hanya bisa untuk pesanan selesai dan hanya sekali');
  }
  return rows[0];
}

async function ajukanKomplain(q, penggunaId, id, teks) {
  const isi = String(teks || '').trim().slice(0, 500);
  if (!isi) throw new GalatApi(400, 'DATA_KURANG', 'Alasan komplain wajib diisi');
  const { rows } = await q.query(
    `UPDATE pesanan SET komplain = $1
     WHERE id = $2 AND pengguna_id = $3 AND status = 'Selesai' AND komplain IS NULL
       AND selesai_pada > now() - interval '${BATAS_KOMPLAIN_JAM} hours'
     RETURNING id, komplain`,
    [isi, id, penggunaId],
  );
  if (rows.length === 0) {
    throw new GalatApi(409, 'TIDAK_BISA_KOMPLAIN', 'Komplain hanya bisa 2 jam setelah pesanan selesai, dan satu kali');
  }
  return rows[0];
}

async function selesaikanBarangHabis(q, penggunaId, id, { aksi, produkId, penggantiId }) {
  const { rows: ps } = await q.query('SELECT * FROM pesanan WHERE id = $1 AND pengguna_id = $2 FOR UPDATE', [id, penggunaId]);
  if (ps.length === 0) throw new GalatApi(404, 'PESANAN_TIDAK_ADA', 'Pesanan tidak ditemukan');
  const p = ps[0];
  if (p.status === 'Selesai' || p.status === 'Dibatalkan') {
    throw new GalatApi(409, 'PESANAN_TUTUP', 'Pesanan sudah selesai atau dibatalkan');
  }

  const { rows: items } = await q.query('SELECT * FROM item_pesanan WHERE pesanan_id = $1 ORDER BY id', [id]);
  const target = items.find((i) => i.produk_id === Number(produkId)) || items[0];
  if (!target) throw new GalatApi(404, 'ITEM_TIDAK_ADA', 'Item pesanan tidak ditemukan');

  let pilihan = aksi;
  if (pilihan === 'hapus' && items.length <= 1) pilihan = 'batal';

  const bayarDimuka = !metodeCOD(p.metode_bayar);
  let refund = 0;
  let keteranganRefund = '';

  if (pilihan === 'ganti') {
    const { rows: baruRows } = await q.query('SELECT * FROM produk WHERE id = $1', [Number(penggantiId)]);
    if (baruRows.length === 0) throw new GalatApi(404, 'PENGGANTI_TIDAK_ADA', 'Produk pengganti tidak ditemukan');
    const baru = baruRows[0];
    const selisih = Math.max(0, (target.harga_satuan - baru.harga) * target.jumlah);

    await q.query(
      `UPDATE item_pesanan
       SET produk_id = $1, nama = $2, satuan = $3, lapak = $4, harga_satuan = $5
       WHERE id = $6`,
      [baru.id, baru.nama, baru.satuan, baru.lapak, baru.harga, target.id],
    );
    await q.query('UPDATE pesanan SET subtotal = subtotal - $1, total = total - $1 WHERE id = $2', [selisih, id]);
    refund = selisih;
    keteranganRefund = `Selisih harga ${p.kode}`;
  } else if (pilihan === 'hapus') {
    const potong = target.harga_satuan * target.jumlah;
    await q.query('DELETE FROM item_pesanan WHERE id = $1', [target.id]);
    await q.query('UPDATE pesanan SET subtotal = subtotal - $1, total = total - $1 WHERE id = $2', [potong, id]);
    refund = potong;
    keteranganRefund = `Barang habis: ${target.nama} (${p.kode})`;
  } else if (pilihan === 'batal') {
    await q.query("UPDATE pesanan SET status = 'Dibatalkan' WHERE id = $1", [id]);
    await q.query("INSERT INTO riwayat_status (pesanan_id, status) VALUES ($1, 'Dibatalkan')", [id]);
    refund = p.total;
    keteranganRefund = `Pesanan ${p.kode} dibatalkan`;
  } else {
    throw new GalatApi(400, 'AKSI_SALAH', 'Aksi harus ganti, hapus, atau batal');
  }

  if (refund > 0 && bayarDimuka) {
    await q.query('UPDATE pengguna SET saldo = saldo + $1 WHERE id = $2', [refund, penggunaId]);
    await q.query(
      'INSERT INTO mutasi_saldo (pengguna_id, keterangan, jumlah) VALUES ($1, $2, $3)',
      [penggunaId, keteranganRefund, refund],
    );
  }

  const { rows: penggunaBaru } = await q.query('SELECT saldo FROM pengguna WHERE id = $1', [penggunaId]);
  return { id, aksi: pilihan, refund: bayarDimuka ? refund : 0, saldo: penggunaBaru[0].saldo };
}

module.exports = {
  majukanStatus,
  batalkanPesanan,
  selesaikanBarangHabis,
  beriUlasan,
  ajukanKomplain,
  hitung,
  buatPesanan,
  pernahPesan,
  alasanVoucher,
  potongan,
  METODE_BAYAR,
  MINIMUM_BELANJA,
  BIAYA_LAYANAN,
};