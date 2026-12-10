const express = require('express');
const db = require('../db');
const { bungkus } = require('../middleware/error');

const router = express.Router();

// GET /api/kesehatan : cek server dan database hidup.
router.get(
  '/',
  bungkus(async (req, res) => {
    const { rows } = await db.query(
      `SELECT
         (SELECT count(*) FROM pasar)::int  AS pasar,
         (SELECT count(*) FROM produk)::int AS produk,
         (SELECT count(*) FROM voucher)::int AS voucher,
         now() AS waktu_server`,
    );
    res.json({ data: { status: 'ok', database: 'terhubung', ...rows[0] } });
  }),
);

module.exports = router;
