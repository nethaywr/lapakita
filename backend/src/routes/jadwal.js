const express = require('express');
const db = require('../db');
const jadwal = require('../services/jadwal');
const { GalatApi, bungkus } = require('../middleware/error');

const router = express.Router();

// Waktu "sekarang" di server. Untuk demo, aplikasi boleh mengirim header X-Jam-Simulasi: 07:15
// (hanya jalan kalau SIMULASI=true di .env).
function waktuDari(req) {
  const sim = process.env.SIMULASI === 'true' ? req.headers['x-jam-simulasi'] : null;
  return jadwal.waktuJakarta(sim);
}

// GET /api/jadwal?pasar_id=1 : slot pengantaran hari ini dan besok untuk pasar itu.
router.get(
  '/',
  bungkus(async (req, res) => {
    const pasarId = Number(req.query.pasar_id);
    if (!Number.isInteger(pasarId)) throw new GalatApi(400, 'ID_SALAH', 'pasar_id harus angka');
    const { rows } = await db.query("SELECT to_char(jam_tutup, 'HH24:MI') AS jam_tutup FROM pasar WHERE id = $1 AND aktif", [pasarId]);
    if (rows.length === 0) throw new GalatApi(404, 'PASAR_TIDAK_ADA', 'Pasar tidak ditemukan');
    const tutup = jadwal.keMenit(rows[0].jam_tutup);
    const w = waktuDari(req);
    res.json({
      data: {
        sekarang: { tanggal: w.tanggal, menit: w.menit },
        hari_ini: { tanggal: w.tanggal, slot: jadwal.slotUntuk(0, tutup, w.menit) },
        besok: { tanggal: jadwal.tambahHari(w.tanggal, 1), slot: jadwal.slotUntuk(1, tutup, w.menit) },
      },
    });
  }),
);

module.exports = router;
module.exports.waktuDari = waktuDari;
