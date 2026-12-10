const express = require('express');
const db = require('../db');
const pesanan = require('../services/pesanan');
const { GalatApi, bungkus } = require('../middleware/error');
const { wajibMasuk } = require('../middleware/auth');

// Endpoint khusus demo. Hanya aktif kalau SIMULASI=true di .env.
const router = express.Router();
router.use((req, res, next) => {
  if (process.env.SIMULASI !== 'true') return next(new GalatApi(404, 'TIDAK_ADA', 'Alamat API tidak ditemukan'));
  next();
});
router.use(wajibMasuk);

// POST /api/simulasi/pesanan/:id/maju : status pesanan maju ke tahap berikutnya.
router.post(
  '/pesanan/:id/maju',
  bungkus(async (req, res) => {
    const id = Number(req.params.id);
    if (!Number.isInteger(id)) throw new GalatApi(400, 'ID_SALAH', 'ID pesanan harus angka');
    const hasil = await db.transaksi((k) => pesanan.majukanStatus(k, req.penggunaId, id));
    res.json({ data: hasil });
  }),
);

// POST /api/simulasi/pesanan/:id/barang-habis : simpan keputusan ganti / hapus / batal beserta refund saldo.
router.post(
  '/pesanan/:id/barang-habis',
  bungkus(async (req, res) => {
    const id = Number(req.params.id);
    if (!Number.isInteger(id)) throw new GalatApi(400, 'ID_SALAH', 'ID pesanan harus angka');
    const hasil = await db.transaksi((k) =>
      pesanan.selesaikanBarangHabis(k, req.penggunaId, id, {
        aksi: req.body.aksi,
        produkId: req.body.produk_id,
        penggantiId: req.body.pengganti_id,
      }),
    );
    res.json({ data: hasil });
  }),
);

module.exports = router;