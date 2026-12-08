import '../state/app_state.dart';
import 'dummy_data.dart';
import 'jam_pasar.dart';

// Aturan dan data contoh untuk Checkout.

const int minimumBelanja = 30000;
const int biayaLayananTetap = 2000;

// Urutan status pesanan dari awal sampai selesai.
const List<String> urutanStatus = [
  'Pesanan Diterima',
  'Sedang Belanja di Pasar',
  'Sedang Dikemas',
  'Dalam Pengiriman',
  'Selesai',
];

const List<String> _bulanPanjang = [
  'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni',
  'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember',
];

// Contoh: 28 November
String labelTanggal(DateTime d) => '${d.day} ${_bulanPanjang[d.month - 1]}';

// Ongkos kirim: Rp 5.000 sampai 2 km, Rp 8.000 untuk 2 sampai 5 km.
int ongkirUntuk(String jarak) {
  final km = double.tryParse(jarak.replaceAll(' km', '').replaceAll(',', '.')) ?? 0;
  return km <= 2 ? 5000 : 8000;
}

class Voucher {
  final String kode;
  final String judul;
  final String syarat;
  final String tipe; // 'persen', 'nominal', atau 'ongkir'
  final int nilai;
  final int minBelanja;
  final int maksDiskon;
  final bool hanyaPertama;

  const Voucher({
    required this.kode,
    required this.judul,
    required this.syarat,
    required this.tipe,
    required this.nilai,
    required this.minBelanja,
    this.maksDiskon = 0,
    this.hanyaPertama = false,
  });

  // Besar potongan harga untuk belanja tertentu.
  int potongan(int subtotal, int ongkir) {
    if (tipe == 'persen') {
      final hitung = subtotal * nilai ~/ 100;
      return hitung > maksDiskon ? maksDiskon : hitung;
    }
    if (tipe == 'ongkir') return ongkir;
    return nilai > subtotal ? subtotal : nilai;
  }

  // Alasan voucher belum bisa dipakai. Kosong (null) berarti bisa dipakai.
  String? alasanTidakBisa(int subtotal, bool pernahPesan) {
    if (hanyaPertama && pernahPesan) return 'Hanya untuk pesanan pertama';
    if (subtotal < minBelanja) return 'Belanja minimal ${rupiah(minBelanja)}';
    return null;
  }
}

const List<Voucher> daftarVoucher = [
  Voucher(
    kode: 'HEMAT10',
    judul: 'Diskon 10%, maks. Rp 10.000',
    syarat: 'Min. belanja Rp 50.000',
    tipe: 'persen',
    nilai: 10,
    minBelanja: 50000,
    maksDiskon: 10000,
  ),
  Voucher(
    kode: 'ONGKIR0',
    judul: 'Gratis ongkos kirim',
    syarat: 'Min. belanja Rp 75.000',
    tipe: 'ongkir',
    nilai: 0,
    minBelanja: 75000,
  ),
  Voucher(
    kode: 'BARU15',
    judul: 'Potongan Rp 15.000',
    syarat: 'Pesanan pertama · min. belanja Rp 40.000',
    tipe: 'nominal',
    nilai: 15000,
    minBelanja: 40000,
    hanyaPertama: true,
  ),
];

class Slot {
  final String nama;
  final String jam;
  final String batas;
  final bool tersedia;

  const Slot(this.nama, this.jam, this.batas, {this.tersedia = true});
}

// Untuk mencoba tampilan pagi hari, isi dengan jam, mis. '07:15'.
// Biarkan null supaya memakai jam asli di laptopmu.
String? jamSimulasi;

final DateTime _awalAplikasi = DateTime.now();

// Waktu "sekarang" yang dipakai aplikasi (jam asli, atau jam simulasi yang berjalan).
DateTime waktuSekarang() {
  final nyata = DateTime.now();
  final simulasi = jamSimulasi;
  if (simulasi == null) return nyata;
  final bagian = simulasi.split(':');
  final awal = DateTime(
    nyata.year,
    nyata.month,
    nyata.day,
    int.parse(bagian[0]),
    int.parse(bagian[1]),
  );
  return awal.add(nyata.difference(_awalAplikasi));
}

// Batas akhir memesan Batch 1 dan Batch 2 di pasar yang dipilih (menit sejak 00.00).
// Dihitung dari jam tutup pasar: batch terakhir harus dipesan [durasiBelanjaMenit]
// sebelum pasar tutup, dan batch pertama 2 jam sebelum batch terakhir.
// Pemesanan hari ini dibuka pukul 06.00, jadi batas harus lebih dari itu.
class _BatasPesan {
  final int batch1;
  final int batch2;

  const _BatasPesan(this.batch1, this.batch2);
}

const int _bukaPesan = 6 * 60;

_BatasPesan _batasPesan() {
  final tutup = jamTutupPasar(appState.pasar.nama);
  final b2 = (tutup - durasiBelanjaMenit) < 10 * 60 ? (tutup - durasiBelanjaMenit) : 10 * 60;
  final b1 = (b2 - 120) < 8 * 60 ? (b2 - 120) : 8 * 60;
  return _BatasPesan(b1, b2);
}

// hari: 0 = hari ini, 1 = besok. Slot hari ini ditutup mengikuti batas pesan pasar.
List<Slot> slotUntuk(int hari) {
  final sekarang = waktuSekarang();
  final menit = sekarang.hour * 60 + sekarang.minute;
  final besok = hari == 1;
  final batas = _batasPesan();
  return [
    Slot('Pagi', '08.00 - 10.00', 'Pesan sebelum 06.00', tersedia: besok),
    Slot('Batch 1', '10.00 - 12.00', 'Pesan sebelum ${labelJam(batas.batch1)}',
        tersedia: besok || (batas.batch1 > _bukaPesan && menit < batas.batch1)),
    Slot('Batch 2', '12.00 - 14.00', 'Pesan sebelum ${labelJam(batas.batch2)}',
        tersedia: besok || (batas.batch2 > _bukaPesan && menit < batas.batch2)),
  ];
}

// Pilihan awal: slot pertama yang masih tersedia hari ini, kalau tidak ada maka besok.
PilihanSlot slotDefault() {
  final hariIni = slotUntuk(0).indexWhere((s) => s.tersedia);
  if (hariIni >= 0) return PilihanSlot(0, hariIni);
  return PilihanSlot(1, slotUntuk(1).indexWhere((s) => s.tersedia));
}

// Isi banner di Beranda: batch yang sedang dibuka dan hitung mundurnya.
class StatusBatch {
  final String keterangan;
  final String judul;
  final String labelHitung;
  final DateTime target;
  final bool buka;

  const StatusBatch({
    required this.keterangan,
    required this.judul,
    required this.labelHitung,
    required this.target,
    required this.buka,
  });
}

StatusBatch statusBatchSekarang() {
  final sekarang = waktuSekarang();
  final batas = _batasPesan();
  final tutup = jamTutupPasar(appState.pasar.nama);
  DateTime pukul(int menit, {int tambahHari = 0}) =>
      DateTime(sekarang.year, sekarang.month, sekarang.day + tambahHari, menit ~/ 60, menit % 60);

  if (sekarang.isBefore(pukul(_bukaPesan))) {
    return StatusBatch(
      keterangan: 'Pemesanan hari ini belum dibuka',
      judul: 'Pemesanan dibuka pukul 06.00',
      labelHitung: 'Dibuka dalam',
      target: pukul(_bukaPesan),
      buka: false,
    );
  }
  if (batas.batch1 > _bukaPesan && sekarang.isBefore(pukul(batas.batch1))) {
    return StatusBatch(
      keterangan: 'Batch 1 · Kirim 10.00 - 12.00',
      judul: 'Pesan sebelum ${labelJam(batas.batch1)} untuk dikirim siang ini',
      labelHitung: 'Sisa waktu',
      target: pukul(batas.batch1),
      buka: true,
    );
  }
  if (batas.batch2 > _bukaPesan && sekarang.isBefore(pukul(batas.batch2))) {
    return StatusBatch(
      keterangan: 'Batch 2 · Kirim 12.00 - 14.00',
      judul: 'Pesan sebelum ${labelJam(batas.batch2)} untuk dikirim sore ini',
      labelHitung: 'Sisa waktu',
      target: pukul(batas.batch2),
      buka: true,
    );
  }
  return StatusBatch(
    keterangan: 'Pemesanan hari ini sudah ditutup · pasar tutup ${labelJam(tutup)}',
    judul: 'Pesan sekarang, dikirim besok pagi',
    labelHitung: 'Dibuka lagi dalam',
    target: pukul(_bukaPesan, tambahHari: 1),
    buka: false,
  );
}

class KelompokBayar {
  final String judul;
  final List<String> metode;

  const KelompokBayar(this.judul, this.metode);
}

const List<KelompokBayar> kelompokBayar = [
  KelompokBayar('E-wallet', ['OVO', 'DANA', 'ShopeePay', 'GoPay']),
  KelompokBayar('Transfer bank (m-banking)', [
    'BCA Virtual Account',
    'Mandiri Virtual Account',
    'BRI Virtual Account',
    'BNI Virtual Account',
  ]),
  KelompokBayar('Bayar di tempat', ['COD (bayar tunai ke kurir)']),
];

bool metodeCOD(String metode) => metode.startsWith('COD');
bool metodeVA(String metode) => metode.contains('Virtual Account');

// Hasil dari layar pilihan, dikirim kembali ke Checkout.
class PilihanSlot {
  final int hari;
  final int slot;

  const PilihanSlot(this.hari, this.slot);
}

class HasilVoucher {
  final Voucher? voucher; // null = voucher dilepas

  const HasilVoucher(this.voucher);
}
