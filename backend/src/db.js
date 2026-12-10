// Koneksi ke PostgreSQL. Satu "pool" dipakai bersama oleh seluruh server.
require('dotenv').config();
const { Pool, types } = require('pg');

// Kolom bigint (id) secara bawaan dikirim sebagai teks "1". Ubah jadi angka 1 supaya cocok dengan aplikasi.
types.setTypeParser(20, (v) => parseInt(v, 10));
// Kolom date (tanggal_kirim) dikirim apa adanya, mis. "2026-12-11", tanpa diubah zona waktu.
types.setTypeParser(1082, (v) => v);

if (!process.env.DATABASE_URL) {
  console.error('DATABASE_URL belum diisi. Salin .env.example menjadi .env lalu isi.');
  process.exit(1);
}

const pool = new Pool({ connectionString: process.env.DATABASE_URL });

// Semua waktu dihitung dengan zona Asia/Jakarta.
pool.on('connect', (client) => {
  client.query("SET TIME ZONE 'Asia/Jakarta'");
});

// Menjalankan beberapa query sekaligus; kalau ada yang gagal, semuanya dibatalkan.
async function transaksi(fn) {
  const klien = await pool.connect();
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

module.exports = {
  pool,
  transaksi,
  // Pakai: const { rows } = await db.query('SELECT ... WHERE id = $1', [id]);
  query: (teks, nilai) => pool.query(teks, nilai),
};
