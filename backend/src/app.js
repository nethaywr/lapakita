const express = require('express');
const cors = require('cors');
const { tidakDitemukan, penangananGalat } = require('./middleware/error');

const app = express();

app.use(cors()); // supaya aplikasi Flutter di Chrome boleh memanggil API ini
app.use(express.json());

app.use('/api/kesehatan', require('./routes/kesehatan'));
app.use('/api/pasar', require('./routes/pasar'));
app.use('/api/produk', require('./routes/produk'));
app.use('/api/auth', require('./routes/auth'));
app.use('/api/saya', require('./routes/saya'));
app.use('/api/alamat', require('./routes/alamat'));
app.use('/api/keranjang', require('./routes/keranjang'));
app.use('/api/jadwal', require('./routes/jadwal'));
app.use('/api/voucher', require('./routes/voucher'));
app.use('/api/pesanan', require('./routes/pesanan'));
app.use('/api/chat', require('./routes/chat'));
app.use('/api/simulasi', require('./routes/simulasi'));

app.use(tidakDitemukan);
app.use(penangananGalat);

module.exports = app;