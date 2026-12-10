// Menjalankan file SQL ke database, tanpa perlu psql.
//   npm run db:siapkan  -> membuat semua tabel (hanya migrasi yang belum pernah jalan)
//   npm run db:isi      -> mengisi data awal (pasar, produk, voucher)
//   npm run db:ulang    -> HAPUS semua tabel lalu buat dan isi dari awal (hanya untuk database lokal)
const fs = require('fs');
const path = require('path');
require('dotenv').config({ path: path.join(__dirname, '..', '.env') });
const { Client } = require('pg');

const FOLDER_MIGRASI = path.join(__dirname, 'migrations');
const FILE_SEED = path.join(__dirname, 'seed.sql');

async function siapkan(client) {
  await client.query(`
    CREATE TABLE IF NOT EXISTS migrasi_terpasang (
      nama text PRIMARY KEY,
      waktu timestamptz NOT NULL DEFAULT now()
    )`);
  const sudah = new Set((await client.query('SELECT nama FROM migrasi_terpasang')).rows.map((r) => r.nama));
  const berkas = fs.readdirSync(FOLDER_MIGRASI).filter((f) => f.endsWith('.sql')).sort();
  let baru = 0;
  for (const nama of berkas) {
    if (sudah.has(nama)) continue;
    console.log(`Menjalankan ${nama} ...`);
    await client.query('BEGIN');
    try {
      await client.query(fs.readFileSync(path.join(FOLDER_MIGRASI, nama), 'utf8'));
      await client.query('INSERT INTO migrasi_terpasang (nama) VALUES ($1)', [nama]);
      await client.query('COMMIT');
      baru++;
    } catch (e) {
      await client.query('ROLLBACK');
      throw e;
    }
  }
  console.log(baru === 0 ? 'Tabel sudah lengkap, tidak ada yang baru.' : `Selesai: ${baru} migrasi dijalankan.`);
}

async function isi(client) {
  console.log('Mengisi data awal ...');
  await client.query(fs.readFileSync(FILE_SEED, 'utf8'));
  const { rows } = await client.query(
    `SELECT (SELECT count(*) FROM pasar)::int AS pasar,
            (SELECT count(*) FROM produk)::int AS produk,
            (SELECT count(*) FROM voucher)::int AS voucher`,
  );
  console.log(`Selesai: ${rows[0].pasar} pasar, ${rows[0].produk} produk, ${rows[0].voucher} voucher.`);
}

async function ulang(client) {
  const url = process.env.DATABASE_URL || '';
  if (!/@(localhost|127\.0\.0\.1)[:/]/.test(url)) {
    throw new Error('db:ulang hanya boleh untuk database di laptop sendiri (localhost).');
  }
  console.log('Menghapus semua tabel ...');
  await client.query('DROP SCHEMA public CASCADE; CREATE SCHEMA public;');
  await siapkan(client);
  await isi(client);
}

async function main() {
  const perintah = process.argv[2];
  const aksi = { siapkan, isi, ulang }[perintah];
  if (!aksi) {
    console.error('Perintah tidak dikenal. Pakai: siapkan | isi | ulang');
    process.exit(1);
  }
  if (!process.env.DATABASE_URL) {
    console.error('DATABASE_URL belum diisi. Salin .env.example menjadi .env lalu isi.');
    process.exit(1);
  }
  const client = new Client({ connectionString: process.env.DATABASE_URL });
  await client.connect();
  try {
    await aksi(client);
  } finally {
    await client.end();
  }
}

main().catch((e) => {
  console.error('GAGAL:', e.message);
  process.exit(1);
});
