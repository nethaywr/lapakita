const express = require('express');
const db = require('../db');
const { GalatApi, bungkus } = require('../middleware/error');

const router = express.Router();

const KOLOM = `id, nama, jarak_km::float AS jarak_km,
  to_char(jam_buka, 'HH24:MI') AS jam_buka,
  to_char(jam_tutup, 'HH24:MI') AS jam_tutup,
  dalam_jangkauan`;

// GET /api/pasar : daftar pasar.
router.get(
  '/',
  bungkus(async (req, res) => {
    const { rows } = await db.query(`SELECT ${KOLOM} FROM pasar WHERE aktif ORDER BY jarak_km`);
    res.json({ data: rows });
  }),
);

// GET /api/pasar/:id
router.get(
  '/:id',
  bungkus(async (req, res) => {
    const id = Number(req.params.id);
    if (!Number.isInteger(id)) throw new GalatApi(400, 'ID_SALAH', 'ID pasar harus angka');
    const { rows } = await db.query(`SELECT ${KOLOM} FROM pasar WHERE id = $1 AND aktif`, [id]);
    if (rows.length === 0) throw new GalatApi(404, 'PASAR_TIDAK_ADA', 'Pasar tidak ditemukan');
    res.json({ data: rows[0] });
  }),
);

module.exports = router;
