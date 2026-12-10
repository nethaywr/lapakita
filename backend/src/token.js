// Token masuk sederhana (HS256), dibuat dengan modul bawaan Node supaya tidak perlu paket tambahan.
const crypto = require('crypto');

const RAHASIA = () => process.env.JWT_SECRET || 'rahasia-lokal-ganti-ini';
const MASA_BERLAKU_DETIK = 60 * 60 * 24 * 30; // 30 hari

const b64 = (x) => Buffer.from(x).toString('base64url');
const tanda = (isi) => crypto.createHmac('sha256', RAHASIA()).update(isi).digest('base64url');

function buat(penggunaId) {
  const kepala = b64(JSON.stringify({ alg: 'HS256', typ: 'JWT' }));
  const isi = b64(JSON.stringify({ sub: Number(penggunaId), exp: Math.floor(Date.now() / 1000) + MASA_BERLAKU_DETIK }));
  return `${kepala}.${isi}.${tanda(`${kepala}.${isi}`)}`;
}

// Mengembalikan id pengguna, atau null kalau token salah / kedaluwarsa.
function periksa(token) {
  const bagian = String(token || '').split('.');
  if (bagian.length !== 3) return null;
  const [kepala, isi, tandaDiterima] = bagian;
  const benar = Buffer.from(tanda(`${kepala}.${isi}`));
  const diterima = Buffer.from(tandaDiterima);
  if (benar.length !== diterima.length || !crypto.timingSafeEqual(benar, diterima)) return null;
  try {
    const data = JSON.parse(Buffer.from(isi, 'base64url').toString());
    if (!Number.isInteger(data.sub) || data.exp < Math.floor(Date.now() / 1000)) return null;
    return data.sub;
  } catch {
    return null;
  }
}

module.exports = { buat, periksa };
