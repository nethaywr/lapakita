// src/services/batch.js
const BUKA_PESAN = 6 * 60; // 06.00 WIB
const DURASI_BELANJA = 120; // 2 jam

function keMenit(jamStr) {
  const [jam, menit] = jamStr.split(':').map(Number);
  return jam * 60 + menit;
}

function keLabelJam(menit) {
  const j = String(Math.floor(menit / 60)).padStart(2, '0');
  const m = String(menit % 60).padStart(2, '0');
  return `${j}.${m}`;
}

function sekarangWIB() {
  const str = new Date().toLocaleString('en-US', { timeZone: 'Asia/Jakarta' });
  return new Date(str);
}

function hitungJadwalBatch(jamTutupStr, tanggalParam) {
  const tutup = keMenit(jamTutupStr || '12:00');
  const batasB3 = Math.min(10 * 60, tutup - DURASI_BELANJA);
  const batasB2 = Math.min(8 * 60, batasB3 - 120);

  const wib = sekarangWIB();
  const hariIniStr = `${wib.getFullYear()}-${String(wib.getMonth() + 1).padStart(2, '0')}-${String(wib.getDate()).padStart(2, '0')}`;
  const isBesok = tanggalParam && tanggalParam > hariIniStr;
  const menitSekarang = wib.getHours() * 60 + wib.getMinutes();

  return [
    {
      batch: 1,
      nama: 'Batch 1',
      jam: '08.00 - 10.00',
      batas_pesan: '06.00',
      tersedia: Boolean(isBesok),
    },
    {
      batch: 2,
      nama: 'Batch 2',
      jam: '10.00 - 12.00',
      batas_pesan: keLabelJam(batasB2),
      tersedia: Boolean(isBesok || (batasB2 > BUKA_PESAN && menitSekarang < batasB2)),
    },
    {
      batch: 3,
      nama: 'Batch 3',
      jam: '12.00 - 14.00',
      batas_pesan: keLabelJam(batasB3),
      tersedia: Boolean(isBesok || (batasB3 > BUKA_PESAN && menitSekarang < batasB3)),
    },
  ];
}

module.exports = { hitungJadwalBatch };