const { GalatApi } = require('./error');
const token = require('../token');

// Pasang di route yang butuh login. Mengisi req.penggunaId.
function wajibMasuk(req, res, next) {
  const header = req.headers.authorization || '';
  const id = header.startsWith('Bearer ') ? token.periksa(header.slice(7)) : null;
  if (id === null) return next(new GalatApi(401, 'BELUM_MASUK', 'Silakan masuk dulu'));
  req.penggunaId = id;
  next();
}

module.exports = { wajibMasuk };
