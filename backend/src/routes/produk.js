const express = require('express');
const db = require('../db');
const { GalatApi, bungkus } = require('../middleware/error');

const router = express.Router();

const KOLOM = `pr.id, pr.pasar_id, pa.nama AS pasar, pr.nama, pr.satuan, pr.lapak,
  pr.harga, pr.kategori, pr.deskripsi, pr.berkas_gambar, pr.tersedia`;
const DARI = 'FROM produk pr JOIN pasar pa ON pa.id = pr.pasar_id';

// GET /api/produk?pasar_id=1&kategori=Sayur&q=bayam
// Produk yang tidak tersedia tidak ditampilkan.
router.get(
  '/',
  bungkus(async (req, res) => {
    const syarat = ['pr.tersedia', 'pa.aktif'];
    const nilai = [];

    if (req.query.pasar_id !== undefined) {
      const pasarId = Number(req.query.pasar_id);
      if (!Number.isInteger(pasarId)) throw new GalatApi(400, 'ID_SALAH', 'pasar_id harus angka');
      nilai.push(pasarId);
      syarat.push(`pr.pasar_id = $${nilai.length}`);
    }
    if (req.query.kategori) {
      nilai.push(String(req.query.kategori));
      syarat.push(`pr.kategori = $${nilai.length}`);
    }
    if (req.query.q) {
      nilai.push(`%${String(req.query.q).trim()}%`);
      syarat.push(`pr.nama ILIKE $${nilai.length}`);
    }

    const { rows } = await db.query(
      `SELECT ${KOLOM} ${DARI} WHERE ${syarat.join(' AND ')} ORDER BY pr.id`,
      nilai,
    );
    res.json({ data: rows });
  }),
);

// GET /api/produk/:id
router.get(
  '/:id',
  bungkus(async (req, res) => {
    const id = Number(req.params.id);
    if (!Number.isInteger(id)) throw new GalatApi(400, 'ID_SALAH', 'ID produk harus angka');
    const { rows } = await db.query(`SELECT ${KOLOM} ${DARI} WHERE pr.id = $1`, [id]);
    if (rows.length === 0) throw new GalatApi(404, 'PRODUK_TIDAK_ADA', 'Produk tidak ditemukan');
    res.json({ data: rows[0] });
  }),
);

module.exports = router;
