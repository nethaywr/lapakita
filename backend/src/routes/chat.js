const express = require('express');
const db = require('../db');
const { GalatApi, bungkus } = require('../middleware/error');
const { wajibMasuk } = require('../middleware/auth');

const router = express.Router();
router.use(wajibMasuk);

// GET /api/chat : ambil semua riwayat chat milik pengguna yang sedang login.
router.get(
  '/',
  bungkus(async (req, res) => {
    const { rows } = await db.query(
      `SELECT p.kode AS pesanan_kode, c.peran, c.teks, c.dari_saya, c.dibuat_pada AS waktu
       FROM pesan_chat c
       JOIN pesanan p ON p.id = c.pesanan_id
       WHERE p.pengguna_id = $1
       ORDER BY c.dibuat_pada ASC, c.id ASC`,
      [req.penggunaId],
    );
    res.json({ data: rows });
  }),
);

// POST /api/chat : simpan satu pesan chat baru.
router.post(
  '/',
  bungkus(async (req, res) => {
    const pesananKode = String(req.body.pesanan_kode || '').trim().slice(0, 40);
    const peran = String(req.body.peran || '').trim().slice(0, 20);
    const teks = String(req.body.teks || '').trim().slice(0, 1000);
    const dariSaya = req.body.dari_saya === true;

    if (!pesananKode || !peran || !teks) {
      throw new GalatApi(400, 'DATA_KURANG', 'pesanan_kode, peran, dan teks wajib diisi');
    }

    const { rows: pesananRows } = await db.query(
      'SELECT id FROM pesanan WHERE kode = $1 AND pengguna_id = $2',
      [pesananKode, req.penggunaId],
    );
    if (pesananRows.length === 0) {
      throw new GalatApi(404, 'PESANAN_TIDAK_ADA', 'Pesanan tidak ditemukan');
    }

    const { rows } = await db.query(
      `INSERT INTO pesan_chat (pesanan_id, peran, teks, dari_saya)
       VALUES ($1, $2, $3, $4)
       RETURNING $5::text AS pesanan_kode, peran, teks, dari_saya, dibuat_pada AS waktu`,
      [pesananRows[0].id, peran, teks, dariSaya, pesananKode],
    );
    res.status(201).json({ data: rows[0] });
  }),
);

module.exports = router;