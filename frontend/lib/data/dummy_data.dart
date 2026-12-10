// Data contoh (dummy) sebagai cadangan awal sebelum data server masuk.

class Pasar {
  final String? id;
  final String nama;
  final String jarak;
  final String jam;
  final bool dalamJangkauan;

  const Pasar({
    this.id,
    required this.nama,
    required this.jarak,
    required this.jam,
    required this.dalamJangkauan,
  });

  factory Pasar.fromJson(Map<String, dynamic> json) {
    final jarakKm = json['jarak_km'].toString().replaceAll('.', ',');
    return Pasar(
      id: json['id']?.toString(),
      nama: json['nama'] ?? '',
      jarak: '$jarakKm km',
      jam: 'Buka ${json['jam_buka']} - ${json['jam_tutup']}',
      dalamJangkauan: json['dalam_jangkauan'] ?? true,
    );
  }
}

class Produk {
  final String? id;
  final String? pasarId;
  final String nama;
  final String satuan;
  final String lapak;
  final int harga;
  final String kategori;
  final String pasar;
  final String deskripsi;
  final bool habis;
  final String? berkas;

  const Produk({
    this.id,
    this.pasarId,
    required this.nama,
    required this.satuan,
    required this.lapak,
    required this.harga,
    required this.kategori,
    required this.pasar,
    this.deskripsi = 'Segar, dipilih langsung dari lapak di pasar. Harga tetap, sudah termasuk biaya belanja.',
    this.habis = false,
    this.berkas,
  });

  factory Produk.fromJson(Map<String, dynamic> json) {
    return Produk(
      id: json['id']?.toString(),
      pasarId: json['pasar_id']?.toString(),
      nama: json['nama'] ?? '',
      satuan: json['satuan'] ?? '',
      lapak: json['lapak'] ?? '',
      harga: (json['harga'] as num).toInt(),
      kategori: json['kategori'] ?? '',
      pasar: json['pasar'] ?? '',
      deskripsi: json['deskripsi'] ?? 'Segar, dipilih langsung dari lapak di pasar. Harga tetap, sudah termasuk biaya belanja.',
      habis: !(json['tersedia'] ?? true),
      berkas: json['berkas_gambar'],
    );
  }

  // Pengenal unik produk (nama + pasar).
  String get kode => '$pasar|$nama';

 // Alamat file gambar (tanpa akhiran .jpg atau .png).
  String get gambarDasar {
    const alias = {'Cumi-Cumi': 'cumi'};
    final slug = berkas ??
        alias[nama] ??
        nama.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]+'), '_');
    return 'assets/images/produk/$slug';
  }
}

const String pWono = 'Pasar Wonokromo';
const String pKarah = 'Pasar Karah';

List<Pasar> daftarPasar = [
  Pasar(
    nama: pWono,
    jarak: '1,2 km',
    jam: 'Buka 05.00 - 12.00',
    dalamJangkauan: true,
  ),
  Pasar(
    nama: pKarah,
    jarak: '3,4 km',
    jam: 'Buka 04.00 - 13.00',
    dalamJangkauan: true,
  ),
  Pasar(
    nama: 'Pasar Keputran',
    jarak: '7,8 km',
    jam: 'Buka 04.00 - 12.00',
    dalamJangkauan: false,
  ),
];

// Lima kategori produk.
const List<String> kategoriProduk = [
  'Sayur',
  'Buah',
  'Bumbu Dapur',
  'Ikan & Daging',
  'Telur, Tahu & Tempe',
];

// Untuk kotak kategori di Beranda (ditambah satu tombol "Semua Kategori").
const List<String> namaKategori = [
  'Sayur',
  'Buah',
  'Bumbu Dapur',
  'Ikan & Daging',
  'Telur, Tahu & Tempe',
  'Semua Kategori',
];

List<Produk> daftarProduk = [
  // ---------- Pasar Wonokromo: Sayur (16 produk) ----------
  Produk(nama: 'Bayam', satuan: '1 ikat', lapak: 'Lapak Bu Sari, Los B', harga: 4000, kategori: 'Sayur', pasar: pWono),
  Produk(nama: 'Kangkung', satuan: '1 ikat', lapak: 'Lapak Bu Sari, Los B', harga: 4000, kategori: 'Sayur', pasar: pWono),
  Produk(nama: 'Tomat', satuan: '500 gr', lapak: 'Lapak Bu Sari, Los B', harga: 9000, kategori: 'Sayur', pasar: pWono),
  Produk(nama: 'Wortel', satuan: '500 gr', lapak: 'Lapak Bu Tini, Los A', harga: 7000, kategori: 'Sayur', pasar: pWono),
  Produk(nama: 'Sawi Hijau', satuan: '1 ikat', lapak: 'Lapak Bu Sari, Los B', harga: 4000, kategori: 'Sayur', pasar: pWono),
  Produk(nama: 'Kentang', satuan: '500 gr', lapak: 'Lapak Bu Sari, Los B', harga: 11000, kategori: 'Sayur', pasar: pWono),
  Produk(nama: 'Pakcoy', satuan: '1 ikat', lapak: 'Lapak Bu Sari, Los B', harga: 5000, kategori: 'Sayur', pasar: pWono),
  Produk(nama: 'Kubis', satuan: '1 kg', lapak: 'Lapak Bu Sari, Los B', harga: 9000, kategori: 'Sayur', pasar: pWono),
  Produk(nama: 'Brokoli', satuan: '1 pcs', lapak: 'Lapak Bu Sari, Los B', harga: 12000, kategori: 'Sayur', pasar: pWono),
  Produk(nama: 'Buncis', satuan: '250 gr', lapak: 'Lapak Bu Sari, Los B', harga: 6000, kategori: 'Sayur', pasar: pWono),
  Produk(nama: 'Kacang Panjang', satuan: '1 ikat', lapak: 'Lapak Bu Sari, Los B', harga: 4000, kategori: 'Sayur', pasar: pWono),
  Produk(nama: 'Terong Ungu', satuan: '500 gr', lapak: 'Lapak Bu Sari, Los B', harga: 8000, kategori: 'Sayur', pasar: pWono),
  Produk(nama: 'Timun', satuan: '500 gr', lapak: 'Lapak Bu Sari, Los B', harga: 6000, kategori: 'Sayur', pasar: pWono),
  Produk(nama: 'Labu Siam', satuan: '500 gr', lapak: 'Lapak Bu Sari, Los B', harga: 5000, kategori: 'Sayur', pasar: pWono),
  Produk(nama: 'Jagung Manis', satuan: '2 buah', lapak: 'Lapak Bu Sari, Los B', harga: 9000, kategori: 'Sayur', pasar: pWono),
  Produk(nama: 'Kembang Kol', satuan: '1 pcs', lapak: 'Lapak Bu Sari, Los B', harga: 11000, kategori: 'Sayur', pasar: pWono),
  // ---------- Pasar Wonokromo: Buah (16 produk) ----------
  Produk(nama: 'Pepaya', satuan: '1 buah', lapak: 'Lapak Pak Joko, Los E', harga: 12000, kategori: 'Buah', pasar: pWono),
  Produk(nama: 'Pisang Mas', satuan: '1 sisir', lapak: 'Lapak Pak Joko, Los E', harga: 18000, kategori: 'Buah', pasar: pWono),
  Produk(nama: 'Semangka', satuan: '1 kg', lapak: 'Lapak Pak Joko, Los E', harga: 9000, kategori: 'Buah', pasar: pWono),
  Produk(nama: 'Jeruk Medan', satuan: '500 gr', lapak: 'Lapak Bu Sari, Los B', harga: 14000, kategori: 'Buah', pasar: pWono),
  Produk(nama: 'Jeruk Nipis', satuan: '250 gr', lapak: 'Lapak Bu Sari, Los B', harga: 6000, kategori: 'Buah', pasar: pWono),
  Produk(nama: 'Jeruk Mandarin', satuan: '500 gr', lapak: 'Lapak Pak Joko, Los E', harga: 15000, kategori: 'Buah', pasar: pWono),
  Produk(nama: 'Apel Fuji', satuan: '3 buah', lapak: 'Lapak Pak Joko, Los E', harga: 22000, kategori: 'Buah', pasar: pWono),
  Produk(nama: 'Melon', satuan: '1 kg', lapak: 'Lapak Pak Joko, Los E', harga: 12000, kategori: 'Buah', pasar: pWono),
  Produk(nama: 'Mangga Harum Manis', satuan: '1 kg', lapak: 'Lapak Pak Joko, Los E', harga: 20000, kategori: 'Buah', pasar: pWono),
  Produk(nama: 'Salak Pondoh', satuan: '500 gr', lapak: 'Lapak Pak Joko, Los E', harga: 12000, kategori: 'Buah', pasar: pWono),
  Produk(nama: 'Nanas', satuan: '1 buah', lapak: 'Lapak Pak Joko, Los E', harga: 10000, kategori: 'Buah', pasar: pWono),
  Produk(nama: 'Jambu Kristal', satuan: '500 gr', lapak: 'Lapak Pak Joko, Los E', harga: 14000, kategori: 'Buah', pasar: pWono),
  Produk(nama: 'Alpukat', satuan: '500 gr', lapak: 'Lapak Pak Joko, Los E', harga: 18000, kategori: 'Buah', pasar: pWono),
  Produk(nama: 'Pir', satuan: '500 gr', lapak: 'Lapak Pak Joko, Los E', harga: 19000, kategori: 'Buah', pasar: pWono),
  Produk(nama: 'Belimbing', satuan: '500 gr', lapak: 'Lapak Pak Joko, Los E', harga: 10000, kategori: 'Buah', pasar: pWono),
  Produk(nama: 'Anggur Hijau', satuan: '500 gr', lapak: 'Lapak Pak Joko, Los E', harga: 35000, kategori: 'Buah', pasar: pWono),
  // ---------- Pasar Wonokromo: Bumbu Dapur (16 produk) ----------
  Produk(nama: 'Bawang Merah', satuan: '250 gr', lapak: 'Lapak Bu Tini, Los A', harga: 12000, kategori: 'Bumbu Dapur', pasar: pWono),
  Produk(nama: 'Bawang Putih', satuan: '250 gr', lapak: 'Lapak Bu Tini, Los A', harga: 10000, kategori: 'Bumbu Dapur', pasar: pWono),
  Produk(nama: 'Cabai Rawit', satuan: '100 gr', lapak: 'Lapak Bu Tini, Los A', harga: 10000, kategori: 'Bumbu Dapur', pasar: pWono),
  Produk(nama: 'Jahe', satuan: '250 gr', lapak: 'Lapak Bu Tini, Los A', harga: 7000, kategori: 'Bumbu Dapur', pasar: pWono),
  Produk(nama: 'Kunyit', satuan: '250 gr', lapak: 'Lapak Bu Tini, Los A', harga: 6000, kategori: 'Bumbu Dapur', pasar: pWono),
  Produk(nama: 'Serai', satuan: '1 ikat', lapak: 'Lapak Bu Tini, Los A', harga: 3000, kategori: 'Bumbu Dapur', pasar: pWono),
  Produk(nama: 'Cabai Merah Keriting', satuan: '250 gr', lapak: 'Lapak Bu Tini, Los A', harga: 15000, kategori: 'Bumbu Dapur', pasar: pWono),
  Produk(nama: 'Cabai Hijau', satuan: '250 gr', lapak: 'Lapak Bu Tini, Los A', harga: 9000, kategori: 'Bumbu Dapur', pasar: pWono),
  Produk(nama: 'Bawang Bombay', satuan: '500 gr', lapak: 'Lapak Bu Tini, Los A', harga: 14000, kategori: 'Bumbu Dapur', pasar: pWono),
  Produk(nama: 'Lengkuas', satuan: '250 gr', lapak: 'Lapak Bu Tini, Los A', harga: 6000, kategori: 'Bumbu Dapur', pasar: pWono),
  Produk(nama: 'Kencur', satuan: '100 gr', lapak: 'Lapak Bu Tini, Los A', harga: 5000, kategori: 'Bumbu Dapur', pasar: pWono),
  Produk(nama: 'Daun Salam', satuan: '1 ikat', lapak: 'Lapak Bu Tini, Los A', harga: 2000, kategori: 'Bumbu Dapur', pasar: pWono),
  Produk(nama: 'Daun Jeruk', satuan: '1 ikat', lapak: 'Lapak Bu Tini, Los A', harga: 2000, kategori: 'Bumbu Dapur', pasar: pWono),
  Produk(nama: 'Kemiri', satuan: '100 gr', lapak: 'Lapak Bu Tini, Los A', harga: 8000, kategori: 'Bumbu Dapur', pasar: pWono),
  Produk(nama: 'Ketumbar', satuan: '100 gr', lapak: 'Lapak Bu Tini, Los A', harga: 7000, kategori: 'Bumbu Dapur', pasar: pWono),
  Produk(nama: 'Daun Bawang', satuan: '1 ikat', lapak: 'Lapak Bu Tini, Los A', harga: 3000, kategori: 'Bumbu Dapur', pasar: pWono),
  // ---------- Pasar Wonokromo: Ikan & Daging (14 produk) ----------
  Produk(nama: 'Ayam Broiler', satuan: '1 kg', lapak: 'Lapak Pak Budi, Los D', harga: 42000, kategori: 'Ikan & Daging', pasar: pWono),
  Produk(nama: 'Dada Ayam Fillet', satuan: '500 gr', lapak: 'Lapak Pak Budi, Los D', harga: 28000, kategori: 'Ikan & Daging', pasar: pWono),
  Produk(nama: 'Daging Sapi', satuan: '500 gr', lapak: 'Lapak Pak Budi, Los D', harga: 70000, kategori: 'Ikan & Daging', pasar: pWono),
  Produk(nama: 'Ikan Lele', satuan: '500 gr', lapak: 'Lapak Bu Ida, Los F', harga: 17000, kategori: 'Ikan & Daging', pasar: pWono),
  Produk(nama: 'Ikan Nila', satuan: '500 gr', lapak: 'Lapak Bu Ida, Los F', harga: 24000, kategori: 'Ikan & Daging', pasar: pWono),
  Produk(nama: 'Ayam Kampung', satuan: '1 kg', lapak: 'Lapak Pak Budi, Los D', harga: 65000, kategori: 'Ikan & Daging', pasar: pWono),
  Produk(nama: 'Paha Ayam', satuan: '500 gr', lapak: 'Lapak Pak Budi, Los D', harga: 22000, kategori: 'Ikan & Daging', pasar: pWono),
  Produk(nama: 'Sayap Ayam', satuan: '500 gr', lapak: 'Lapak Pak Budi, Los D', harga: 20000, kategori: 'Ikan & Daging', pasar: pWono),
  Produk(nama: 'Ceker Ayam', satuan: '500 gr', lapak: 'Lapak Pak Budi, Los D', harga: 15000, kategori: 'Ikan & Daging', pasar: pWono),
  Produk(nama: 'Iga Sapi', satuan: '500 gr', lapak: 'Lapak Pak Budi, Los D', harga: 65000, kategori: 'Ikan & Daging', pasar: pWono),
  Produk(nama: 'Ikan Bandeng', satuan: '500 gr', lapak: 'Lapak Bu Ida, Los F', harga: 22000, kategori: 'Ikan & Daging', pasar: pWono),
  Produk(nama: 'Ikan Tongkol', satuan: '500 gr', lapak: 'Lapak Bu Ida, Los F', harga: 20000, kategori: 'Ikan & Daging', pasar: pWono),
  Produk(nama: 'Udang Segar', satuan: '250 gr', lapak: 'Lapak Bu Ida, Los F', harga: 30000, kategori: 'Ikan & Daging', pasar: pWono),
  Produk(nama: 'Cumi-Cumi', satuan: '250 gr', lapak: 'Lapak Bu Ida, Los F', harga: 28000, kategori: 'Ikan & Daging', pasar: pWono, berkas: 'cumi'),
  // ---------- Pasar Wonokromo: Telur, Tahu & Tempe (9 produk) ----------
  Produk(nama: 'Telur Ayam', satuan: '1 kg', lapak: 'Lapak Mbak Ani, Los C', harga: 29000, kategori: 'Telur, Tahu & Tempe', pasar: pWono),
  Produk(nama: 'Tahu Putih', satuan: '10 pcs', lapak: 'Lapak Mbak Ani, Los C', harga: 8000, kategori: 'Telur, Tahu & Tempe', pasar: pWono),
  Produk(nama: 'Tempe', satuan: '1 papan', lapak: 'Lapak Mbak Ani, Los C', harga: 6000, kategori: 'Telur, Tahu & Tempe', pasar: pWono),
  Produk(nama: 'Telur Puyuh', satuan: '250 gr', lapak: 'Lapak Mbak Ani, Los C', harga: 9000, kategori: 'Telur, Tahu & Tempe', pasar: pWono),
  Produk(nama: 'Tahu Kuning', satuan: '10 pcs', lapak: 'Lapak Mbak Ani, Los C', harga: 9000, kategori: 'Telur, Tahu & Tempe', pasar: pWono),
  Produk(nama: 'Telur Bebek', satuan: '500 gr', lapak: 'Lapak Mbak Ani, Los C', harga: 18000, kategori: 'Telur, Tahu & Tempe', pasar: pWono),
  Produk(nama: 'Telur Ayam Kampung', satuan: '10 butir', lapak: 'Lapak Mbak Ani, Los C', harga: 32000, kategori: 'Telur, Tahu & Tempe', pasar: pWono),
  Produk(nama: 'Telur Asin', satuan: '4 butir', lapak: 'Lapak Mbak Ani, Los C', harga: 14000, kategori: 'Telur, Tahu & Tempe', pasar: pWono),
  Produk(nama: 'Tempe Gembus', satuan: '1 pcs', lapak: 'Lapak Mbak Ani, Los C', harga: 4000, kategori: 'Telur, Tahu & Tempe', pasar: pWono),
  // ---------- Pasar Karah (sedikit, memakai gambar yang sama) ----------
  Produk(nama: 'Bayam', satuan: '1 ikat', lapak: 'Lapak Bu Rini, Los A', harga: 4500, kategori: 'Sayur', pasar: pKarah),
  Produk(nama: 'Ayam Broiler', satuan: '1 kg', lapak: 'Lapak Pak Hadi, Los C', harga: 43000, kategori: 'Ikan & Daging', pasar: pKarah),
  Produk(nama: 'Jeruk Mandarin', satuan: '500 gr', lapak: 'Lapak Bu Rini, Los B', harga: 15000, kategori: 'Buah', pasar: pKarah),
];

// Mencari data pasar berdasarkan namanya (kosong kalau tidak ada).
Pasar? daftarPasarCari(String nama) {
  for (final p in daftarPasar) {
    if (p.nama == nama) return p;
  }
  return null;
}

List<Produk> produkDiPasar(String pasar) {
  return daftarProduk.where((p) => p.pasar == pasar).toList();
}

// Beberapa produk yang ditampilkan di Beranda.
List<Produk> produkPopuler(String pasar) {
  const nama = ['Bayam', 'Ayam Broiler', 'Bawang Merah'];
  return daftarProduk
      .where((p) => p.pasar == pasar && nama.contains(p.nama))
      .toList();
}

// Alamat file gambar kategori (tanpa akhiran .jpg atau .png).
// Contoh: "Ikan & Daging" -> assets/images/kategori/ikan_daging
String gambarKategori(String nama) {
  final slug = nama.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]+'), '_');
  return 'assets/images/kategori/$slug';
}

// Mengubah 42000 menjadi "Rp 42.000"
String rupiah(int nilai) {
  final angka = nilai.toString();
  final hasil = StringBuffer();
  for (var i = 0; i < angka.length; i++) {
    if (i > 0 && (angka.length - i) % 3 == 0) {
      hasil.write('.');
    }
    hasil.write(angka[i]);
  }
  return 'Rp ${hasil.toString()}';
}
