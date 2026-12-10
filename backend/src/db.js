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

// Semua waktu dihitung dengan zona Asia/Jakarta (diatur langsung saat koneksi dibuka).
const pool = new Pool({
  connectionString: process.env.DATABASE_URL,
  options: '-c timezone=Asia/Jakarta',
});

// Pastikan tabel mutasi_saldo dan pesan_chat tersedia.
pool
  .query(`
    CREATE TABLE IF NOT EXISTS mutasi_saldo (
      id BIGSERIAL PRIMARY KEY,
      pengguna_id BIGINT NOT NULL REFERENCES pengguna(id) ON DELETE CASCADE,
      keterangan TEXT NOT NULL,
      jumlah INTEGER NOT NULL,
      status VARCHAR(40),
      dibuat_pada TIMESTAMPTZ NOT NULL DEFAULT now()
    );
    CREATE TABLE IF NOT EXISTS pesan_chat (
      id BIGSERIAL PRIMARY KEY,
      pengguna_id BIGINT NOT NULL REFERENCES pengguna(id) ON DELETE CASCADE,
      pesanan_kode VARCHAR(40) NOT NULL,
      peran VARCHAR(20) NOT NULL,
      teks TEXT NOT NULL,
      dari_saya BOOLEAN NOT NULL,
      dibuat_pada TIMESTAMPTZ NOT NULL DEFAULT now()
    );
  `)
  .catch((e) => console.error('Gagal memastikan tabel tambahan:', e.message));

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
  query: (teks, nilai) => pool.query(teks, nilai),
};