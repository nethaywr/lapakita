// Galat yang sengaja dilempar oleh aturan aplikasi (bukan bug).
// Contoh: throw new GalatApi(409, 'SLOT_TUTUP', 'Batch ini sudah ditutup');
class GalatApi extends Error {
  constructor(status, kode, pesan) {
    super(pesan);
    this.status = status;
    this.kode = kode;
  }
}

function tidakDitemukan(req, res) {
  res.status(404).json({ kode: 'TIDAK_ADA', pesan: 'Alamat API tidak ditemukan' });
}

// eslint-disable-next-line no-unused-vars
function penangananGalat(err, req, res, next) {
  if (err instanceof GalatApi) {
    return res.status(err.status).json({ kode: err.kode, pesan: err.message });
  }
  if (err.type === 'entity.parse.failed') {
    return res.status(400).json({ kode: 'JSON_SALAH', pesan: 'Isi permintaan bukan JSON yang benar' });
  }
  console.error(err);
  res.status(500).json({ kode: 'GALAT_SERVER', pesan: 'Terjadi kesalahan di server' });
}

// Supaya route async tidak perlu try/catch sendiri.
const bungkus = (fn) => (req, res, next) => Promise.resolve(fn(req, res, next)).catch(next);

module.exports = { GalatApi, tidakDitemukan, penangananGalat, bungkus };
