const express = require('express');
const db = require('../db');
const { GalatApi, bungkus } = require('../middleware/error');
const { wajibMasuk } = require('../middleware/auth');

const router = express.Router();
router.use(wajibMasuk);

const KOLOM = 'id, label, penerima, hp, alamat, catatan, lat, lng, bawaan';

function ambilId(req) {
  const id = Number(req.params.id);
  if (!Number.isInteger(id)) throw new GalatApi(400, 'ID_SALAH', 'ID alamat harus angka');
  return id;
}

function bacaIsi(b, parsial) {
  const hasil = {};
  for (const k of ['label', 'penerima', 'hp', 'alamat']) {
    if (b[k] === undefined && parsial) continue;
    const v = String(b[k] ?? '').trim();
    if (!v) throw new GalatApi(400, 'DATA_KURANG', `Kolom ${k} wajib diisi`);
    hasil[k] = v.slice(0, 300);
  }
  if (b.catatan !== undefined) hasil.catatan = String(b.catatan).trim().slice(0, 300);
  for (const k of ['lat', 'lng']) {
    if (b[k] === undefined) continue;
    if (b[k] !== null && typeof b[k] !== 'number') throw new GalatApi(400, 'DATA_SALAH', `Kolom ${k} harus angka`);
    hasil[k] = b[k];
  }
  return hasil;
}

// Menjalankan beberapa query sekaligus; kalau ada yang gagal, semuanya dibatalkan.
async function transaksi(fn) {
  const klien = await db.pool.connect();
  try {
    await klien.query('BEGIN');
    const hasil = await fn(klien);
    await klien.query('COMMIT');
    return hasil;
  } catch (e) {
    await klien.query('ROLLBACK');
    throw e;
  } finally {
    klien.release();
  }
}

// GET /api/alamat : alamat bawaan paling atas.
router.get(
  '/',
  bungkus(async (req, res) => {
    const { rows } = await db.query(
      `SELECT ${KOLOM} FROM alamat WHERE pengguna_id = $1 ORDER BY bawaan DESC, id`,
      [req.penggunaId],
    );
    res.json({ data: rows });
  }),
);

// POST /api/alamat : alamat pertama otomatis jadi bawaan.
router.post(
  '/',
  bungkus(async (req, res) => {
    const isi = bacaIsi(req.body, false);
    const baris = await transaksi(async (k) => {
      const { rows: ada } = await k.query('SELECT count(*)::int AS n FROM alamat WHERE pengguna_id = $1', [req.penggunaId]);
      const bawaan = ada[0].n === 0 || req.body.bawaan === true;
      if (bawaan) await k.query('UPDATE alamat SET bawaan = false WHERE pengguna_id = $1', [req.penggunaId]);
      const { rows } = await k.query(
        `INSERT INTO alamat (pengguna_id, label, penerima, hp, alamat, catatan, lat, lng, bawaan)
         VALUES ($1, $2, $3, $4, $5, $6, $7, $8, $9) RETURNING ${KOLOM}`,
        [req.penggunaId, isi.label, isi.penerima, isi.hp, isi.alamat, isi.catatan ?? '', isi.lat ?? null, isi.lng ?? null, bawaan],
      );
      return rows[0];
    });
    res.status(201).json({ data: baris });
  }),
);

// PUT /api/alamat/:id : ubah sebagian isi alamat.
router.put(
  '/:id',
  bungkus(async (req, res) => {
    const id = ambilId(req);
    const isi = bacaIsi(req.body, true);
    const sets = [];
    const nilai = [];
    for (const [k, v] of Object.entries(isi)) {
      nilai.push(v);
      sets.push(`${k} = $${nilai.length}`);
    }
    if (sets.length === 0) throw new GalatApi(400, 'DATA_KURANG', 'Tidak ada yang diubah');
    nilai.push(id, req.penggunaId);
    const { rows } = await db.query(
      `UPDATE alamat SET ${sets.join(', ')} WHERE id = $${nilai.length - 1} AND pengguna_id = $${nilai.length} RETURNING ${KOLOM}`,
      nilai,
    );
    if (rows.length === 0) throw new GalatApi(404, 'ALAMAT_TIDAK_ADA', 'Alamat tidak ditemukan');
    res.json({ data: rows[0] });
  }),
);

// POST /api/alamat/:id/bawaan : jadikan alamat utama.
router.post(
  '/:id/bawaan',
  bungkus(async (req, res) => {
    const id = ambilId(req);
    const baris = await transaksi(async (k) => {
      const { rows: cek } = await k.query('SELECT 1 FROM alamat WHERE id = $1 AND pengguna_id = $2', [id, req.penggunaId]);
      if (cek.length === 0) throw new GalatApi(404, 'ALAMAT_TIDAK_ADA', 'Alamat tidak ditemukan');
      await k.query('UPDATE alamat SET bawaan = false WHERE pengguna_id = $1', [req.penggunaId]);
      const { rows } = await k.query(`UPDATE alamat SET bawaan = true WHERE id = $1 RETURNING ${KOLOM}`, [id]);
      return rows[0];
    });
    res.json({ data: baris });
  }),
);

// DELETE /api/alamat/:id : kalau yang dihapus alamat utama, alamat lain yang paling baru jadi utama.
router.delete(
  '/:id',
  bungkus(async (req, res) => {
    const id = ambilId(req);
    await transaksi(async (k) => {
      const { rows } = await k.query('DELETE FROM alamat WHERE id = $1 AND pengguna_id = $2 RETURNING bawaan', [id, req.penggunaId]);
      if (rows.length === 0) throw new GalatApi(404, 'ALAMAT_TIDAK_ADA', 'Alamat tidak ditemukan');
      if (rows[0].bawaan) {
        await k.query(
          `UPDATE alamat SET bawaan = true
           WHERE id = (SELECT id FROM alamat WHERE pengguna_id = $1 ORDER BY id DESC LIMIT 1)`,
          [req.penggunaId],
        );
      }
    });
    res.json({ data: { dihapus: true } });
  }),
);

module.exports = router;
