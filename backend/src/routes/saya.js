const express = require('express');
const db = require('../db');
const { GalatApi, bungkus } = require('../middleware/error');
const { wajibMasuk } = require('../middleware/auth');

const router = express.Router();
router.use(wajibMasuk);

async function profil(id) {
  const { rows } = await db.query(
    `SELECT id, telepon, nama, email, bahasa, notifikasi, metode_utama, saldo
     FROM pengguna WHERE id = $1`,
    [id],
  );
  return rows[0];
}

// GET /api/saya
router.get(
  '/',
  bungkus(async (req, res) => {
    const data = await profil(req.penggunaId);
    if (!data) throw new GalatApi(401, 'BELUM_MASUK', 'Akun tidak ditemukan, silakan masuk lagi');
    res.json({ data });
  }),
);

// PUT /api/saya : ubah sebagian data profil (kirim hanya yang berubah).
router.put(
  '/',
  bungkus(async (req, res) => {
    const b = req.body;
    const sets = [];
    const nilai = [];
    const tambah = (kolom, v) => {
      nilai.push(v);
      sets.push(`${kolom} = $${nilai.length}`);
    };
    if (b.nama !== undefined) tambah('nama', String(b.nama).trim().slice(0, 100));
    if (b.email !== undefined) tambah('email', String(b.email).trim().slice(0, 150));
    if (b.bahasa !== undefined) {
      if (!['id', 'en'].includes(b.bahasa)) throw new GalatApi(400, 'BAHASA_SALAH', 'Bahasa harus id atau en');
      tambah('bahasa', b.bahasa);
    }
    if (b.notifikasi !== undefined) tambah('notifikasi', b.notifikasi === true);
    if (b.metode_utama !== undefined) tambah('metode_utama', b.metode_utama === null ? null : String(b.metode_utama));
    if (sets.length > 0) {
      nilai.push(req.penggunaId);
      await db.query(`UPDATE pengguna SET ${sets.join(', ')} WHERE id = $${nilai.length}`, nilai);
    }
    res.json({ data: await profil(req.penggunaId) });
  }),
);

module.exports = router;
module.exports.profil = profil;
