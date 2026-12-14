const express = require('express');
const { OAuth2Client } = require('google-auth-library');
const db = require('../db');
const token = require('../token');
const { GalatApi, bungkus } = require('../middleware/error');
const { profil } = require('./saya');

const router = express.Router();
const googleClient = new OAuth2Client(process.env.GOOGLE_CLIENT_ID);

// "0812-3456-78", "+62 812...", "62812..." semuanya jadi "81234567..."
function rapikanTelepon(mentah) {
  let d = String(mentah || '').replace(/\D/g, '');
  if (d.startsWith('62')) d = d.slice(2);
  else if (d.startsWith('0')) d = d.slice(1);
  if (d.length < 8 || d.length > 13) {
    throw new GalatApi(400, 'TELEPON_SALAH', 'Nomor telepon tidak valid');
  }
  return d;
}

// GET /api/auth/cek?kontak=... : cek apakah nomor/email sudah terdaftar di database.
router.get(
  '/cek',
  bungkus(async (req, res) => {
    const kontak = String(req.query.kontak || '').trim();
    if (!kontak) throw new GalatApi(400, 'KONTAK_KOSONG', 'Kontak wajib diisi');

    if (kontak.includes('@')) {
      const { rows } = await db.query(
        'SELECT id, nama, telepon FROM pengguna WHERE LOWER(email) = LOWER($1) LIMIT 1',
        [kontak],
      );
      return res.json({
        data: {
          terdaftar: rows.length > 0,
          nama: rows[0]?.nama || '',
          telepon: rows[0]?.telepon || '',
        },
      });
    }

    const telepon = rapikanTelepon(kontak);
    const { rows } = await db.query(
      'SELECT id, nama, telepon FROM pengguna WHERE telepon = $1 LIMIT 1',
      [telepon],
    );
    res.json({
      data: {
        terdaftar: rows.length > 0,
        nama: rows[0]?.nama || '',
        telepon: rows[0]?.telepon || '',
      },
    });
  }),
);

// POST /api/auth/otp {telepon} : kirim OTP (dummy, tidak ada SMS sungguhan).
router.post(
  '/otp',
  bungkus(async (req, res) => {
    rapikanTelepon(req.body.telepon);
    res.json({ data: { pesan: 'Kode OTP dikirim (dummy). Masukkan angka 4-6 digit apa saja, mis. 123456.' } });
  }),
);

// POST /api/auth/masuk {telepon, kode} : masuk, akun dibuat otomatis kalau belum ada.
router.post(
  '/masuk',
  bungkus(async (req, res) => {
    const telepon = rapikanTelepon(req.body.telepon);
    if (!/^\d{4,6}$/.test(String(req.body.kode || ''))) {
      throw new GalatApi(400, 'OTP_SALAH', 'Kode OTP harus 4-6 angka');
    }
    const { rows } = await db.query(
      `INSERT INTO pengguna (telepon) VALUES ($1)
       ON CONFLICT (telepon) DO UPDATE SET telepon = EXCLUDED.telepon
       RETURNING id, (xmax = 0) AS baru`,
      [telepon],
    );
    const pengguna = await profil(rows[0].id);
    res.json({ data: { token: token.buat(rows[0].id), baru: rows[0].baru, pengguna } });
  }),
);

// POST /api/auth/google {idToken, accessToken, email, nama} : masuk atau daftar via Google.
router.post(
  '/google',
  bungkus(async (req, res) => {
    const { idToken, accessToken, email, nama } = req.body;
    let emailValid = String(email || '').trim().toLowerCase();
    let namaValid = String(nama || '').trim();

    if (idToken && process.env.GOOGLE_CLIENT_ID) {
      const ticket = await googleClient.verifyIdToken({
        idToken,
        audience: process.env.GOOGLE_CLIENT_ID,
      });
      const payload = ticket.getPayload();
      emailValid = String(payload.email || '').toLowerCase();
      namaValid = payload.name || namaValid;
    } else if (accessToken) {
      const resp = await fetch('https://www.googleapis.com/oauth2/v3/userinfo', {
        headers: { Authorization: `Bearer ${accessToken}` },
      });
      if (!resp.ok) {
        throw new GalatApi(401, 'GOOGLE_TIDAK_VALID', 'Token Google tidak valid');
      }
      const info = await resp.json();
      emailValid = String(info.email || '').toLowerCase();
      namaValid = info.name || namaValid;
    }

    if (!emailValid) {
      throw new GalatApi(400, 'EMAIL_KOSONG', 'Email Google tidak terbaca');
    }

    const { rows } = await db.query(
      'SELECT id, nama FROM pengguna WHERE LOWER(email) = $1 LIMIT 1',
      [emailValid],
    );

    let penggunaId;
    let baru = false;

    if (rows.length > 0) {
      penggunaId = rows[0].id;
      if (!rows[0].nama && namaValid) {
        await db.query('UPDATE pengguna SET nama = $1 WHERE id = $2', [namaValid.slice(0, 100), penggunaId]);
      }
    } else {
      const nomorSementara = '8' + Date.now().toString().slice(-10);
      const insert = await db.query(
        `INSERT INTO pengguna (telepon, nama, email)
         VALUES ($1, $2, $3)
         RETURNING id`,
        [nomorSementara, (namaValid || emailValid.split('@')[0]).slice(0, 100), emailValid.slice(0, 150)],
      );
      penggunaId = insert.rows[0].id;
      baru = true;
    }

    const pengguna = await profil(penggunaId);
    res.json({ data: { token: token.buat(penggunaId), baru, pengguna } });
  }),
);

module.exports = router;