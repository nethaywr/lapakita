const express = require('express');
const db = require('../db');
const { GalatApi, bungkus } = require('../middleware/error');
const { wajibMasuk } = require('../middleware/auth');

const router = express.Router();
router.use(wajibMasuk);

const MAKS_JUMLAH = 99;

async function isiKeranjang(penggunaId) {
  const { rows } = await db.query(
    `SELECT k.produk_id, p.nama, p.satuan, p.lapak, p.harga, k.jumlah, k.catatan,
            p.pasar_id, s.nama AS pasar, p.berkas_gambar, p.tersedia,
            (p.harga * k.jumlah) AS total_item
     FROM keranjang_item k
     JOIN produk p ON p.id = k.produk_id
     JOIN pasar s ON s.id = p.pasar_id
     WHERE k.pengguna_id = $1
     ORDER BY k.produk_id`,
    [penggunaId],
  );
  const subtotal = rows.reduce((jumlah, r) => jumlah + r.total_item, 0);
  return { item: rows, subtotal };
}

// GET /api/keranjang
router.get(
  '/',
  bungkus(async (req, res) => {
    res.json({ data: await isiKeranjang(req.penggunaId) });
  }),
);

// PUT /api/keranjang/:produkId {jumlah, catatan?} : jumlah 0 = hapus dari keranjang.
router.put(
  '/:produkId',
  bungkus(async (req, res) => {
    const produkId = Number(req.params.produkId);
    const jumlah = req.body.jumlah;
    if (!Number.isInteger(produkId)) throw new GalatApi(400, 'ID_SALAH', 'ID produk harus angka');
    if (!Number.isInteger(jumlah) || jumlah < 0 || jumlah > MAKS_JUMLAH) {
      throw new GalatApi(400, 'JUMLAH_SALAH', `Jumlah harus angka 0 sampai ${MAKS_JUMLAH}`);
    }
    if (jumlah === 0) {
      await db.query('DELETE FROM keranjang_item WHERE pengguna_id = $1 AND produk_id = $2', [req.penggunaId, produkId]);
    } else {
      const { rows } = await db.query('SELECT tersedia FROM produk WHERE id = $1', [produkId]);
      if (rows.length === 0) throw new GalatApi(404, 'PRODUK_TIDAK_ADA', 'Produk tidak ditemukan');
      if (!rows[0].tersedia) throw new GalatApi(409, 'PRODUK_HABIS', 'Produk sedang tidak tersedia');
      const catatan = req.body.catatan === undefined ? null : String(req.body.catatan).trim().slice(0, 200);
      await db.query(
        `INSERT INTO keranjang_item (pengguna_id, produk_id, jumlah, catatan)
         VALUES ($1, $2, $3, COALESCE($4, ''))
         ON CONFLICT (pengguna_id, produk_id)
         DO UPDATE SET jumlah = EXCLUDED.jumlah, catatan = COALESCE($4, keranjang_item.catatan)`,
        [req.penggunaId, produkId, jumlah, catatan],
      );
    }
    res.json({ data: await isiKeranjang(req.penggunaId) });
  }),
);

// DELETE /api/keranjang : kosongkan.
router.delete(
  '/',
  bungkus(async (req, res) => {
    await db.query('DELETE FROM keranjang_item WHERE pengguna_id = $1', [req.penggunaId]);
    res.json({ data: { item: [], subtotal: 0 } });
  }),
);

module.exports = router;
