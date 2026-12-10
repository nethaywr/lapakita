const express = require('express');
const db = require('../db');
const pesanan = require('../services/pesanan');
const { waktuDari } = require('./jadwal');
const { GalatApi, bungkus } = require('../middleware/error');
const { wajibMasuk } = require('../middleware/auth');

const router = express.Router();
router.use(wajibMasuk);

const KOLOM = `p.id, p.kode, p.status, p.status_bayar, p.metode_bayar, p.tanggal_kirim, p.batch,
  p.subtotal, p.ongkir, p.biaya_layanan, p.diskon, p.total, p.voucher_kode,
  p.penerima, p.hp, p.alamat, p.catatan_kurir, p.bintang, p.ulasan, p.komplain,
  p.dibuat_pada, p.selesai_pada, p.pasar_id, s.nama AS pasar`;

function ambilId(req) {
  const id = Number(req.params.id);
  if (!Number.isInteger(id)) throw new GalatApi(400, 'ID_SALAH', 'ID pesanan harus angka');
  return id;
}

router.post(
  '/ringkasan',
  bungkus(async (req, res) => {
    const h = await pesanan.hitung(db, req.penggunaId, req.body.voucher);
    res.json({ data: h });
  }),
);

router.post(
  '/',
  bungkus(async (req, res) => {
    const b = req.body;
    const hasil = await db.transaksi((k) =>
      pesanan.buatPesanan(
        k,
        req.penggunaId,
        {
          alamat_id: Number.isInteger(b.alamat_id) ? b.alamat_id : null,
          alamat: b.alamat && typeof b.alamat === 'object' ? b.alamat : null,
          hari: b.hari,
          batch: b.batch,
          metode_bayar: b.metode_bayar,
          voucher: b.voucher,
          catatan_kurir: b.catatan_kurir,
        },
        waktuDari(req),
      ),
    );
    res.status(201).json({ data: hasil });
  }),
);

router.get(
  '/',
  bungkus(async (req, res) => {
    const { rows } = await db.query(
      `SELECT ${KOLOM},
              (SELECT count(*)::int FROM item_pesanan i WHERE i.pesanan_id = p.id) AS jumlah_jenis,
              (SELECT string_agg(nama, ', ' ORDER BY id) FROM item_pesanan i WHERE i.pesanan_id = p.id) AS ringkas
       FROM pesanan p JOIN pasar s ON s.id = p.pasar_id
       WHERE p.pengguna_id = $1
       ORDER BY p.dibuat_pada DESC, p.id DESC`,
      [req.penggunaId],
    );
    res.json({ data: rows });
  }),
);

router.get(
  '/:id',
  bungkus(async (req, res) => {
    const id = ambilId(req);
    const { rows } = await db.query(
      `SELECT ${KOLOM} FROM pesanan p JOIN pasar s ON s.id = p.pasar_id WHERE p.id = $1 AND p.pengguna_id = $2`,
      [id, req.penggunaId],
    );
    if (rows.length === 0) throw new GalatApi(404, 'PESANAN_TIDAK_ADA', 'Pesanan tidak ditemukan');
    const { rows: item } = await db.query(
      `SELECT id, produk_id, nama, satuan, lapak, harga_satuan, jumlah, catatan
       FROM item_pesanan WHERE pesanan_id = $1 ORDER BY id`,
      [id],
    );
    const { rows: riwayat } = await db.query(
      'SELECT status, waktu FROM riwayat_status WHERE pesanan_id = $1 ORDER BY waktu, id',
      [id],
    );
    res.json({ data: { ...rows[0], item, riwayat } });
  }),
);

router.post(
  '/:id/bayar',
  bungkus(async (req, res) => {
    const id = ambilId(req);
    const { rows } = await db.query(
      `UPDATE pesanan SET status_bayar = 'Dibayar'
       WHERE id = $1 AND pengguna_id = $2 AND status <> 'Dibatalkan' AND metode_bayar NOT LIKE 'COD%'
       RETURNING id, kode, status_bayar`,
      [id, req.penggunaId],
    );
    if (rows.length === 0) throw new GalatApi(409, 'TIDAK_BISA_BAYAR', 'Pesanan ini tidak bisa dibayar online');
    res.json({ data: rows[0] });
  }),
);

// POST /api/pesanan/:id/batal : membatalkan pesanan oleh pembeli.
router.post(
  '/:id/batal',
  bungkus(async (req, res) => {
    const id = ambilId(req);
    const hasil = await db.transaksi((k) => pesanan.batalkanPesanan(k, req.penggunaId, id));
    res.json({ data: hasil });
  }),
);

router.post(
  '/:id/ulasan',
  bungkus(async (req, res) => {
    const hasil = await pesanan.beriUlasan(db, req.penggunaId, ambilId(req), req.body.bintang, req.body.ulasan);
    res.json({ data: hasil });
  }),
);

router.post(
  '/:id/komplain',
  bungkus(async (req, res) => {
    const hasil = await pesanan.ajukanKomplain(db, req.penggunaId, ambilId(req), req.body.teks);
    res.json({ data: hasil });
  }),
);

module.exports = router;