const express = require('express');
const db = require('../db');
const { GalatApi, bungkus } = require('../middleware/error');
const { wajibMasuk } = require('../middleware/auth');

const router = express.Router();
router.use(wajibMasuk);

const MINIMUM_TARIK = 10000;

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
    if (b.telepon !== undefined) {
      let d = String(b.telepon || '').replace(/\D/g, '');
      if (d.startsWith('62')) d = d.slice(2);
      else if (d.startsWith('0')) d = d.slice(1);
      if (d.length < 8 || d.length > 13) {
        throw new GalatApi(400, 'TELEPON_SALAH', 'Nomor telepon tidak valid');
      }
      const cek = await db.query('SELECT id FROM pengguna WHERE telepon = $1 AND id <> $2', [d, req.penggunaId]);
      if (cek.rows.length > 0) {
        throw new GalatApi(409, 'TELEPON_DIPAKAI', 'Nomor telepon sudah digunakan akun lain');
      }
      tambah('telepon', d);
    }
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

// DELETE /api/saya : hapus permanen akun pengguna beserta seluruh datanya.
router.delete(
  '/',
  bungkus(async (req, res) => {
    try {
      await db.transaksi(async (k) => {
        const cobaHapus = async (sql) => {
          await k.query('SAVEPOINT sp_hapus');
          try {
            await k.query(sql, [req.penggunaId]);
            await k.query('RELEASE SAVEPOINT sp_hapus');
          } catch (_) {
            await k.query('ROLLBACK TO SAVEPOINT sp_hapus');
          }
        };

        await cobaHapus('DELETE FROM pesan_chat WHERE pengguna_id = $1');
        await cobaHapus('DELETE FROM pesan_chat WHERE pesanan_kode IN (SELECT kode FROM pesanan WHERE pengguna_id = $1)');
        await cobaHapus('DELETE FROM mutasi_saldo WHERE pengguna_id = $1');
        await cobaHapus('DELETE FROM riwayat_status WHERE pesanan_id IN (SELECT id FROM pesanan WHERE pengguna_id = $1)');
        await cobaHapus('DELETE FROM item_pesanan WHERE pesanan_id IN (SELECT id FROM pesanan WHERE pengguna_id = $1)');
        await cobaHapus('DELETE FROM pesanan WHERE pengguna_id = $1');
        await cobaHapus('DELETE FROM keranjang_item WHERE pengguna_id = $1');
        await cobaHapus('DELETE FROM keranjang WHERE pengguna_id = $1');
        await cobaHapus('DELETE FROM alamat WHERE pengguna_id = $1');

        const { rowCount } = await k.query('DELETE FROM pengguna WHERE id = $1', [req.penggunaId]);
        if (rowCount === 0) throw new GalatApi(404, 'AKUN_TIDAK_ADA', 'Akun tidak ditemukan');
      });
    } catch (err) {
      if (err instanceof GalatApi) throw err;
      console.error('Detail error hapus akun:', err);
      throw new GalatApi(500, 'GAGAL_HAPUS', err.detail || err.message || 'Gagal menghapus akun');
    }
    res.json({ data: { dihapus: true } });
  }),
);

// GET /api/saya/saldo : melihat saldo dan riwayat mutasi.
router.get(
  '/saldo',
  bungkus(async (req, res) => {
    const dataProfil = await profil(req.penggunaId);
    if (!dataProfil) throw new GalatApi(401, 'BELUM_MASUK', 'Akun tidak ditemukan');
    const { rows: mutasi } = await db.query(
      `SELECT id, keterangan, jumlah, status, dibuat_pada AS waktu
       FROM mutasi_saldo WHERE pengguna_id = $1 ORDER BY dibuat_pada DESC, id DESC`,
      [req.penggunaId],
    );
    res.json({ data: { saldo: dataProfil.saldo, mutasi } });
  }),
);

// POST /api/saya/saldo/tarik : mengajukan penarikan saldo.
router.post(
  '/saldo/tarik',
  bungkus(async (req, res) => {
    const jumlah = Number(req.body.jumlah);
    const tujuan = String(req.body.tujuan || '').trim().slice(0, 40);
    const nomor = String(req.body.nomor || '').replace(/[^0-9]/g, '');

    if (!tujuan) throw new GalatApi(400, 'TUJUAN_KOSONG', 'Pilih tujuan penarikan dulu');
    if (nomor.length < 8 || nomor.length > 16) throw new GalatApi(400, 'NOMOR_SALAH', 'Nomor tujuan belum benar');
    if (!Number.isInteger(jumlah) || jumlah < MINIMUM_TARIK) {
      throw new GalatApi(400, 'NOMINAL_KURANG', `Penarikan minimal Rp ${MINIMUM_TARIK.toLocaleString('id-ID')}`);
    }

    const hasil = await db.transaksi(async (k) => {
      const { rows } = await k.query('SELECT saldo FROM pengguna WHERE id = $1 FOR UPDATE', [req.penggunaId]);
      if (rows.length === 0) throw new GalatApi(401, 'BELUM_MASUK', 'Akun tidak ditemukan');
      if (jumlah > rows[0].saldo) throw new GalatApi(409, 'SALDO_KURANG', 'Saldo tidak cukup');

      const { rows: updated } = await k.query(
        'UPDATE pengguna SET saldo = saldo - $1 WHERE id = $2 RETURNING saldo',
        [jumlah, req.penggunaId],
      );
      const { rows: mutasiBaru } = await k.query(
        `INSERT INTO mutasi_saldo (pengguna_id, keterangan, jumlah, status)
         VALUES ($1, $2, $3, 'Diproses')
         RETURNING id, keterangan, jumlah, status, dibuat_pada AS waktu`,
        [req.penggunaId, `Tarik saldo ke ${tujuan} (${nomor})`, -jumlah],
      );
      return { saldo: updated[0].saldo, mutasi: mutasiBaru[0] };
    });

    res.json({ data: hasil });
  }),
);

module.exports = router;
module.exports.profil = profil;