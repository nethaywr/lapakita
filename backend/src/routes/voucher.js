const express = require('express');
const db = require('../db');
const pesanan = require('../services/pesanan');
const { bungkus } = require('../middleware/error');
const { wajibMasuk } = require('../middleware/auth');

const router = express.Router();
router.use(wajibMasuk);

// GET /api/voucher : semua voucher, lengkap dengan "bisa" dan "alasan" untuk isi keranjang saat ini.
router.get(
  '/',
  bungkus(async (req, res) => {
    const { rows: vs } = await db.query('SELECT * FROM voucher WHERE aktif ORDER BY kode');
    const h = await pesanan.hitung(db, req.penggunaId, null);
    const pernah = await pesanan.pernahPesan(db, req.penggunaId);
    const data = vs.map((v) => {
      const alasan = pesanan.alasanVoucher(v, h.subtotal, pernah);
      return {
        kode: v.kode,
        judul: v.judul,
        syarat: v.syarat,
        jenis: v.jenis,
        bisa: alasan === null,
        alasan,
        potongan: alasan === null ? pesanan.potongan(v, h.subtotal, h.ongkir) : 0,
      };
    });
    res.json({ data });
  }),
);

module.exports = router;
