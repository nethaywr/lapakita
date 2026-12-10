// Aturan jadwal pengantaran. Sama dengan checkout_data.dart di aplikasi.
const BUKA_PESAN = 6 * 60; // batas pesan Batch 1 hari ini pukul 06.00
const DURASI_BELANJA = 120; // picker butuh 2 jam belanja sebelum pasar tutup

const dua = (n) => String(n).padStart(2, '0');
const labelJam = (menit) => `${dua(Math.floor(menit / 60))}.${dua(menit % 60)}`;
const keMenit = (hhmm) => {
  const [j, m] = hhmm.split(':').map(Number);
  return j * 60 + m;
};

// Tanggal dan jam di Jakarta. jamSimulasi ("07:15") hanya dipakai kalau mode simulasi aktif.
function waktuJakarta(jamSimulasi) {
  const bagian = Object.fromEntries(
    new Intl.DateTimeFormat('en-CA', {
      timeZone: 'Asia/Jakarta',
      year: 'numeric',
      month: '2-digit',
      day: '2-digit',
      hour: '2-digit',
      minute: '2-digit',
      hourCycle: 'h23',
    })
      .formatToParts(new Date())
      .map((p) => [p.type, p.value]),
  );
  let menit = Number(bagian.hour) * 60 + Number(bagian.minute);
  if (jamSimulasi && /^\d{1,2}:\d{2}$/.test(jamSimulasi)) menit = keMenit(jamSimulasi);
  return { tanggal: `${bagian.year}-${bagian.month}-${bagian.day}`, menit };
}

function tambahHari(tanggal, n) {
  const [y, m, d] = tanggal.split('-').map(Number);
  return new Date(Date.UTC(y, m - 1, d + n)).toISOString().slice(0, 10);
}

// Batas akhir memesan Batch 2 dan Batch 3 (menit sejak 00.00), dihitung dari jam tutup pasar.
function batasPesan(tutupMenit) {
  const batch2 = Math.min(tutupMenit - DURASI_BELANJA, 10 * 60);
  const batch1 = Math.min(batch2 - 120, 8 * 60);
  return { batch1, batch2 };
}

// hari: 0 = hari ini, 1 = besok.
function slotUntuk(hari, tutupMenit, menitSekarang) {
  const besok = hari === 1;
  const b = batasPesan(tutupMenit);
  return [
    {
      batch: 1,
      nama: 'Batch 1',
      jam: '08.00 - 10.00',
      batas: 'Pesan sebelum 06.00',
      tersedia: besok || menitSekarang < BUKA_PESAN,
    },
    {
      batch: 2,
      nama: 'Batch 2',
      jam: '10.00 - 12.00',
      batas: `Pesan sebelum ${labelJam(b.batch1)}`,
      tersedia: besok || (b.batch1 > BUKA_PESAN && menitSekarang < b.batch1),
    },
    {
      batch: 3,
      nama: 'Batch 3',
      jam: '12.00 - 14.00',
      batas: `Pesan sebelum ${labelJam(b.batch2)}`,
      tersedia: besok || (b.batch2 > BUKA_PESAN && menitSekarang < b.batch2),
    },
  ];
}

module.exports = { waktuJakarta, tambahHari, slotUntuk, keMenit, labelJam };