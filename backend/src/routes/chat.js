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
      `SELECT pesanan_kode, peran, teks, dari_saya, dibuat_pada AS waktu
       FROM pesan_chat
       WHERE pengguna_id = $1
       ORDER BY dibuat_pada ASC, id ASC`,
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

    const { rows } = await db.query(
      `INSERT INTO pesan_chat (pengguna_id, pesanan_kode, peran, teks, dari_saya)
       VALUES ($1, $2, $3, $4, $5)
       RETURNING pesanan_kode, peran, teks, dari_saya, dibuat_pada AS waktu`,
      [req.penggunaId, pesananKode, peran, teks, dariSaya],
    );
    res.status(201).json({ data: rows[0] });
  }),
);

module.exports = router;