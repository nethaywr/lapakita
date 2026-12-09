import 'package:flutter/foundation.dart';

import '../data/checkout_data.dart';
import '../data/dummy_data.dart';

// Satu baris di keranjang.
class ItemKeranjang {
  final Produk produk;
  int jumlah;
  String catatan;

  ItemKeranjang({required this.produk, this.jumlah = 1, this.catatan = ''});
}

// Satu alamat pengantaran.
class Alamat {
  final int id;
  String label; // Rumah, Kantor, Lainnya
  String penerima;
  String hp;
  String alamat;
  String catatan;
  bool bawaan; // alamat contoh bawaan, ikut berubah mengikuti profil

  Alamat({
    required this.id,
    required this.label,
    required this.penerima,
    required this.hp,
    required this.alamat,
    this.catatan = '',
    this.bawaan = false,
  });
}

Alamat _alamatBawaan() => Alamat(
      id: 1,
      label: 'Rumah',
      penerima: 'Netha',
      hp: '0812 3456 7890',
      alamat: 'Jl. Wonokromo Raya No. 12, Surabaya',
      catatan: 'rumah cat putih, pagar hitam',
      bawaan: true,
    );

// Satu catatan keluar-masuk saldo pengembalian dana.
class MutasiSaldo {
  final String keterangan;
  final int jumlah; // positif = masuk, negatif = keluar
  final DateTime waktu;
  final String? status; // mis. 'Diproses' untuk penarikan

  const MutasiSaldo({
    required this.keterangan,
    required this.jumlah,
    required this.waktu,
    this.status,
  });
}

// Aturan penarikan saldo (dummy).
const int minimumTarik = 10000;
const int biayaTarik = 2500;

// Tawaran dari picker saat ada barang habis. Hanya muncul lewat tombol simulasi.
class TawaranStok {
  final ItemPesanan item;
  final Produk? pengganti; // null = tidak ada pengganti yang cocok
  String? hasil; // null = menunggu jawaban, atau 'ganti' / 'hapus' / 'batal'

  TawaranStok({required this.item, this.pengganti});
}

// Satu pesan di chat (dengan picker atau kurir).
class PesanChat {
  final String teks;
  final bool dariSaya;
  final DateTime waktu;
  final TawaranStok? tawaran;

  PesanChat({
    required this.teks,
    required this.dariSaya,
    required this.waktu,
    this.tawaran,
  });
}

// Satu produk di dalam pesanan.
class ItemPesanan {
  final Produk produk;
  final int jumlah;
  final String catatan;

  const ItemPesanan({
    required this.produk,
    required this.jumlah,
    required this.catatan,
  });

  int get subtotal => produk.harga * jumlah;
}

const List<String> _bulanSingkat = [
  'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
  'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des',
];

String _dua(int n) => n.toString().padLeft(2, '0');

// Contoh: 14.05
String formatJam(DateTime t) => '${_dua(t.hour)}.${_dua(t.minute)}';

// Satu pesanan di riwayat.
class Pesanan {
  final String kode;
  final DateTime waktu;
  String status;
  final String pasar;
  final List<ItemPesanan> item;
  final String alamat;
  final String penerima;
  final String hp;
  final String hariKirim;
  final String slotNama;
  final String slotJam;
  final String metode;
  final String? voucher;
  int subtotal;
  final int ongkir;
  final int biayaLayanan;
  final int diskon;
  int total;

  // Jam setiap status tercapai, mis. {'Pesanan Diterima': 08.02}
  final Map<String, DateTime> jam = {};

  // Ulasan dan komplain (dummy, hanya tersimpan di aplikasi).
  int? bintang;
  String ulasan = '';
  String? komplain;

  // Sisa waktu untuk mengajukan komplain (2 jam setelah pesanan selesai).
  Duration? get sisaKomplain {
    final t = jam['Selesai'];
    if (status != 'Selesai' || t == null) return null;
    final sisa = const Duration(hours: 2) - DateTime.now().difference(t);
    return sisa.isNegative ? Duration.zero : sisa;
  }

  Pesanan({
    required this.kode,
    required this.waktu,
    required this.status,
    required this.pasar,
    required this.item,
    required this.alamat,
    required this.penerima,
    required this.hp,
    required this.hariKirim,
    required this.slotNama,
    required this.slotJam,
    required this.metode,
    required this.voucher,
    required this.subtotal,
    required this.ongkir,
    required this.biayaLayanan,
    required this.diskon,
    required this.total,
  });

  bool get aktif => status != 'Selesai' && status != 'Dibatalkan';

  int get indeksStatus => urutanStatus.indexOf(status);

  String get tanggal =>
      '${waktu.day} ${_bulanSingkat[waktu.month - 1]} ${waktu.year}, ${formatJam(waktu)}';

  String get ringkasan {
    final nama = item.map((i) => '${i.produk.nama} x${i.jumlah}').toList();
    if (nama.length <= 2) return nama.join(', ');
    return '${nama.take(2).join(', ')}, +${nama.length - 2} produk';
  }
}

// "Otak" aplikasi: menyimpan data yang dipakai banyak layar.
// Saat datanya berubah, layar yang memantau akan otomatis ikut berubah.
class AppState extends ChangeNotifier {
  Pasar pasar = daftarPasar.first;
  String nama = '';
  String kontak = ''; // nomor HP atau email
  int tab = 0; // menu bawah yang sedang aktif

  // Jadwal pengantaran yang dipilih dari banner di Beranda (kosong = belum memilih).
  PilihanSlot? slotPilihan;

  // Keranjang belanja dan riwayat pencarian.
  final List<ItemKeranjang> keranjang = [];
  final List<String> riwayatCari = [];

  // Awalnya kosong. Baru terisi setelah pengguna checkout.
  final List<Pesanan> pesanan = [];

  int get jumlahProdukKeranjang => keranjang.length;

  int get totalKeranjang => keranjang.fold(
        0,
        (total, item) => total + item.produk.harga * item.jumlah,
      );

  ItemKeranjang? itemDi(Produk p) {
    for (final item in keranjang) {
      if (item.produk.kode == p.kode) return item;
    }
    return null;
  }

  int jumlahDi(Produk p) => itemDi(p)?.jumlah ?? 0;

  void tambah(Produk p, {int jumlah = 1, String catatan = ''}) {
    final ada = itemDi(p);
    if (ada != null) {
      ada.jumlah = jumlah;
      ada.catatan = catatan;
    } else {
      keranjang.add(ItemKeranjang(produk: p, jumlah: jumlah, catatan: catatan));
    }
    notifyListeners();
  }

  // Jumlah 0 atau kurang berarti produk dihapus dari keranjang.
  void ubahJumlah(Produk p, int jumlah) {
    if (jumlah <= 0) {
      keranjang.removeWhere((i) => i.produk.kode == p.kode);
    } else {
      final ada = itemDi(p);
      if (ada != null) ada.jumlah = jumlah;
    }
    notifyListeners();
  }

  // Catatan disimpan diam-diam (tanpa menggambar ulang layar).
  void ubahCatatan(Produk p, String catatan) {
    final ada = itemDi(p);
    if (ada != null) ada.catatan = catatan;
  }

  void kosongkanKeranjang() {
    keranjang.clear();
    notifyListeners();
  }

  void catatCari(String kata) {
    final k = kata.trim();
    if (k.isEmpty) return;
    riwayatCari.remove(k);
    riwayatCari.insert(0, k);
    if (riwayatCari.length > 6) riwayatCari.removeLast();
    notifyListeners();
  }

  void hapusRiwayatCari() {
    riwayatCari.clear();
    notifyListeners();
  }

  bool get adaPesananAktif => pesanan.any((p) => p.aktif);

  Pesanan? get pesananAktif {
    for (final p in pesanan) {
      if (p.aktif) return p;
    }
    return null;
  }

  // Produk dari pesanan-pesanan sebelumnya, untuk bagian "Beli lagi".
  List<Produk> get produkBeliLagi {
    final hasil = <Produk>[];
    for (final p in pesanan) {
      for (final i in p.item) {
        if (!hasil.any((x) => x.kode == i.produk.kode)) hasil.add(i.produk);
      }
    }
    return hasil.take(6).toList();
  }

  void setPasar(Pasar p) {
    pasar = p;
    notifyListeners();
  }

  void setProfil({required String nama, required String kontak}) {
    this.nama = nama;
    this.kontak = kontak;
    _selaraskanAlamatBawaan();
    notifyListeners();
  }

  // ===== Alamat, saldo, dan pembayaran utama (dummy) =====
  final List<Alamat> daftarAlamat = [_alamatBawaan()];
  int idUtama = 1;
  int _idBerikut = 2;

  Alamat get alamatUtama {
    for (final a in daftarAlamat) {
      if (a.id == idUtama) return a;
    }
    return daftarAlamat.first;
  }

  Alamat tambahAlamat({
    required String label,
    required String penerima,
    required String hp,
    required String alamat,
    String catatan = '',
    bool utama = false,
  }) {
    final baru = Alamat(id: _idBerikut++, label: label, penerima: penerima, hp: hp, alamat: alamat, catatan: catatan);
    daftarAlamat.add(baru);
    if (utama) idUtama = baru.id;
    notifyListeners();
    return baru;
  }

  void ubahAlamat(
    Alamat a, {
    required String label,
    required String penerima,
    required String hp,
    required String alamat,
    String catatan = '',
    bool utama = false,
  }) {
    a.label = label;
    a.penerima = penerima;
    a.hp = hp;
    a.alamat = alamat;
    a.catatan = catatan;
    a.bawaan = false;
    if (utama) idUtama = a.id;
    notifyListeners();
  }

  // Alamat terakhir tidak boleh dihapus. Mengembalikan false kalau gagal.
  bool hapusAlamat(Alamat a) {
    if (daftarAlamat.length <= 1) return false;
    daftarAlamat.removeWhere((x) => x.id == a.id);
    if (idUtama == a.id) idUtama = daftarAlamat.first.id;
    notifyListeners();
    return true;
  }

  void jadikanUtama(Alamat a) {
    idUtama = a.id;
    notifyListeners();
  }

  // Alamat contoh mengikuti nama dan nomor di profil selama belum diubah.
  void _selaraskanAlamatBawaan() {
    for (final a in daftarAlamat) {
      if (!a.bawaan) continue;
      if (nama.isNotEmpty) a.penerima = nama;
      if (telepon.isNotEmpty) a.hp = '0$telepon';
    }
  }

  int saldo = 0;
  final List<MutasiSaldo> mutasi = [];

  void tambahSaldo(int jumlah, String keterangan) {
    saldo += jumlah;
    mutasi.insert(0, MutasiSaldo(keterangan: keterangan, jumlah: jumlah, waktu: DateTime.now()));
    notifyListeners();
  }

  // Tarik saldo ke e-wallet atau rekening (dummy: tidak ada uang yang benar-benar dikirim).
  void tarikSaldo({required int jumlah, required String tujuan, required String nomor}) {
    if (jumlah <= 0 || jumlah > saldo) return;
    saldo -= jumlah;
    mutasi.insert(
      0,
      MutasiSaldo(
        keterangan: 'Tarik saldo ke $tujuan ($nomor)',
        jumlah: -jumlah,
        waktu: DateTime.now(),
        status: 'Diproses',
      ),
    );
    notifyListeners();
  }

  String? metodeUtama; // null = belum memilih

  void setMetodeUtama(String? metode) {
    metodeUtama = metode;
    notifyListeners();
  }

  // ===== Akun (dummy) =====
  String? _email;
  String? _telepon;
  bool notifikasi = true;
  String bahasa = 'Indonesia';

  String get email => _email ?? (kontak.contains('@') ? kontak : '');

  // Nomor telepon tanpa awalan 0 / 62, mis. 85855180349
  String get telepon {
    final mentah = _telepon ?? (kontak.contains('@') ? '' : kontak);
    var d = mentah.replaceAll(RegExp(r'[^0-9]'), '');
    if (d.startsWith('62')) d = d.substring(2);
    if (d.startsWith('0')) d = d.substring(1);
    return d;
  }

  String get inisial => nama.trim().isEmpty ? '?' : nama.trim().substring(0, 1).toUpperCase();

  void simpanAkun({required String nama, required String email, required String telepon}) {
    this.nama = nama.trim();
    _email = email.trim();
    _telepon = telepon.trim();
    _selaraskanAlamatBawaan();
    notifyListeners();
  }

  void setBahasa(String nilai) {
    bahasa = nilai;
    notifyListeners();
  }

  // Dipakai setelah nomor baru terverifikasi. [lokal] tanpa awalan 0 / 62.
  void ubahNomor(String lokal) {
    _telepon = lokal;
    if (!kontak.contains('@')) kontak = '0$lokal';
    _selaraskanAlamatBawaan();
    notifyListeners();
  }

  void setNotifikasi(bool nilai) {
    notifikasi = nilai;
    notifyListeners();
  }

  // Keluar: semua data sesi dikosongkan.
  void keluar() {
    nama = '';
    kontak = '';
    _email = null;
    _telepon = null;
    tab = 0;
    slotPilihan = null;
    keranjang.clear();
    pesanan.clear();
    riwayatCari.clear();
    daftarAlamat
      ..clear()
      ..add(_alamatBawaan());
    idUtama = 1;
    _idBerikut = 2;
    saldo = 0;
    mutasi.clear();
    metodeUtama = null;
    notifyListeners();
  }

  void setSlotPilihan(PilihanSlot pilihan) {
    slotPilihan = pilihan;
    notifyListeners();
  }

  void pindahTab(int i) {
    tab = i;
    notifyListeners();
  }

  String _buatKode(DateTime t) {
    final urut = (pesanan.length + 1).toString().padLeft(3, '0');
    return 'LPK-${_dua(t.year % 100)}${_dua(t.month)}${_dua(t.day)}-$urut';
  }

  // Membuat pesanan dari isi keranjang, lalu mengosongkan keranjang.
  Pesanan buatPesanan({
    required String alamat,
    required String penerima,
    required String hp,
    required String hariKirim,
    required String slotNama,
    required String slotJam,
    required String metode,
    String? voucher,
    required int ongkir,
    required int diskon,
  }) {
    final daftarItem = [
      for (final i in keranjang)
        ItemPesanan(produk: i.produk, jumlah: i.jumlah, catatan: i.catatan),
    ];
    final subtotal = daftarItem.fold<int>(0, (t, i) => t + i.subtotal);
    final sekarang = DateTime.now();
    final p = Pesanan(
      kode: _buatKode(sekarang),
      waktu: sekarang,
      status: urutanStatus.first,
      pasar: pasar.nama,
      item: daftarItem,
      alamat: alamat,
      penerima: penerima,
      hp: hp,
      hariKirim: hariKirim,
      slotNama: slotNama,
      slotJam: slotJam,
      metode: metode,
      voucher: voucher,
      subtotal: subtotal,
      ongkir: ongkir,
      biayaLayanan: biayaLayananTetap,
      diskon: diskon,
      total: subtotal + ongkir + biayaLayananTetap - diskon,
    );
    p.jam[p.status] = sekarang;
    pesanan.insert(0, p);
    slotPilihan = null;
    keranjang.clear();
    notifyListeners();
    return p;
  }

  // Contoh (dummy): memajukan status pesanan ke tahap berikutnya.
  void majukanStatus(Pesanan p) {
    final i = p.indeksStatus;
    if (i >= 0 && i < urutanStatus.length - 1) {
      p.status = urutanStatus[i + 1];
      p.jam[p.status] = DateTime.now();
      notifyListeners();
    }
  }

  // ===== Chat & barang habis (dummy) =====
  // Isi chat disimpan di sini: kunci = kode pesanan + peran.
  // Chat dimulai kosong. Pesan baru muncul setelah pelanggan mengirim pesan.
  List<PesanChat> chatUntuk(Pesanan p, String peran) {
    return _chatStore.putIfAbsent('${p.kode}|$peran', () => <PesanChat>[]);
  }

  final Map<String, int> _dibaca = {};

  int belumDibaca(Pesanan p, String peran) {
    final c = chatUntuk(p, peran);
    final d = _dibaca['${p.kode}|$peran'] ?? 0;
    var n = 0;
    for (var i = d; i < c.length; i++) {
      if (!c[i].dariSaya) n++;
    }
    return n;
  }

  // Tandai sudah dibaca tanpa menggambar ulang (aman dipanggil saat build).
  void tandaiDibacaDiam(Pesanan p, String peran) {
    _dibaca['${p.kode}|$peran'] = chatUntuk(p, peran).length;
  }

  void tandaiDibaca(Pesanan p, String peran) {
    tandaiDibacaDiam(p, peran);
    notifyListeners();
  }

  void kirimChat(Pesanan p, String peran, String teks) {
    final isi = teks.trim();
    if (isi.isEmpty) return;
    chatUntuk(p, peran).add(PesanChat(teks: isi, dariSaya: true, waktu: DateTime.now()));
    notifyListeners();
    Future.delayed(const Duration(milliseconds: 1500), () {
      chatUntuk(p, peran).add(PesanChat(
        teks: _jawabOtomatis(peran, isi),
        dariSaya: false,
        waktu: DateTime.now(),
      ));
      notifyListeners();
    });
  }

  // ===== Simulasi barang habis (khusus demo) =====
  // Tidak berjalan otomatis. Dipicu tombol "Simulasi" di layar Lacak Pesanan.
  bool adaTawaranMenunggu(Pesanan p) =>
      chatUntuk(p, 'picker').any((m) => m.tawaran != null && m.tawaran!.hasil == null);

  // Produk serupa (kategori dan pasar sama) yang harganya tidak lebih mahal.
  Produk? _cariPengganti(Produk asal) {
    Produk? terbaik;
    for (final x in daftarProduk) {
      if (x.kode == asal.kode || x.kategori != asal.kategori || x.pasar != asal.pasar) continue;
      if (x.harga > asal.harga) continue;
      if (terbaik == null || x.harga > terbaik.harga) terbaik = x;
    }
    return terbaik;
  }

  String _rp(int n) {
    final s = n.toString();
    final b = StringBuffer();
    for (var i = 0; i < s.length; i++) {
      if (i > 0 && (s.length - i) % 3 == 0) b.write('.');
      b.write(s[i]);
    }
    return 'Rp $b';
  }

  // Picker mengabarkan ada barang habis. Mengembalikan false kalau tidak bisa.
  bool simulasiBarangHabis(Pesanan p) {
    if (!p.aktif || p.item.isEmpty || adaTawaranMenunggu(p)) return false;
    var pilihan = p.item.first;
    Produk? pengganti = _cariPengganti(pilihan.produk);
    if (pengganti == null) {
      for (final i in p.item) {
        final c = _cariPengganti(i.produk);
        if (c != null) {
          pilihan = i;
          pengganti = c;
          break;
        }
      }
    }
    final nama = '${pilihan.produk.nama} (${pilihan.produk.satuan})';
    final teks = pengganti != null
        ? 'Maaf kak, $nama di ${pilihan.produk.lapak} sudah habis. '
            'Mau diganti ${pengganti.nama} (${pengganti.satuan}, ${_rp(pengganti.harga)}) atau dihapus saja?'
        : 'Maaf kak, $nama di ${pilihan.produk.lapak} sudah habis. Mau dihapus dari pesanan?';
    chatUntuk(p, 'picker').add(PesanChat(
      teks: teks,
      dariSaya: false,
      waktu: DateTime.now(),
      tawaran: TawaranStok(item: pilihan, pengganti: pengganti),
    ));
    notifyListeners();
    return true;
  }

  // Jawaban pelanggan: 'ganti', 'hapus', atau 'batal'.
  void jawabTawaran(Pesanan p, PesanChat pesan, String pilihan) {
    final t = pesan.tawaran;
    if (t == null || t.hasil != null || !p.aktif) return;
    var jawab = pilihan;
    if (jawab == 'ganti' && t.pengganti == null) jawab = 'hapus';
    if (jawab == 'hapus' && p.item.length <= 1) jawab = 'batal'; // tidak ada barang tersisa
    t.hasil = jawab;

    final bayarDimuka = !metodeCOD(p.metode);
    final chat = chatUntuk(p, 'picker');
    String saya;
    String balasan;

    if (jawab == 'ganti') {
      final baru = t.pengganti!;
      final selisih = (t.item.produk.harga - baru.harga) * t.item.jumlah;
      final i = p.item.indexOf(t.item);
      if (i >= 0) {
        p.item[i] = ItemPesanan(produk: baru, jumlah: t.item.jumlah, catatan: t.item.catatan);
      }
      p.subtotal -= selisih;
      p.total -= selisih;
      saya = 'Ganti dengan ${baru.nama}';
      balasan = 'Siap kak, kuganti dengan ${baru.nama}.';
      if (selisih > 0 && bayarDimuka) {
        tambahSaldo(selisih, 'Selisih harga ${p.kode}');
        balasan += ' Selisih ${_rp(selisih)} masuk ke Saldo Lapakita.';
      } else if (selisih > 0) {
        balasan += ' Total yang dibayar ke kurir ikut berkurang ${_rp(selisih)}.';
      }
    } else if (jawab == 'hapus') {
      final potong = t.item.subtotal;
      p.item.remove(t.item);
      p.subtotal -= potong;
      p.total -= potong;
      saya = 'Hapus saja';
      balasan = 'Oke kak, ${t.item.produk.nama} dihapus dari pesanan.';
      if (bayarDimuka) {
        tambahSaldo(potong, 'Barang habis: ${t.item.produk.nama} (${p.kode})');
        balasan += ' ${_rp(potong)} masuk ke Saldo Lapakita.';
      } else {
        balasan += ' Total yang dibayar ke kurir ikut berkurang ${_rp(potong)}.';
      }
    } else {
      final kembali = p.total;
      p.status = 'Dibatalkan';
      p.jam['Dibatalkan'] = DateTime.now();
      saya = 'Batalkan pesanan';
      balasan = 'Baik kak, pesanan dibatalkan.';
      if (bayarDimuka) {
        tambahSaldo(kembali, 'Pesanan ${p.kode} dibatalkan');
        balasan += ' ${_rp(kembali)} dikembalikan ke Saldo Lapakita.';
      } else {
        balasan += ' Karena bayar tunai, tidak ada dana yang perlu dikembalikan.';
      }
    }

    chat.add(PesanChat(teks: saya, dariSaya: true, waktu: DateTime.now()));
    notifyListeners();
    Future.delayed(const Duration(milliseconds: 1000), () {
      chat.add(PesanChat(teks: balasan, dariSaya: false, waktu: DateTime.now()));
      notifyListeners();
    });
  }

  String _jawabOtomatis(String peran, String teks) {
    final t = teks.toLowerCase();
    if (peran == 'kurir') {
      if (t.contains('sampai mana') || t.contains('dimana') || t.contains('di mana')) {
        return 'Sekitar 10 menit lagi sampai ya.';
      }
      if (t.contains('satpam') || t.contains('titip')) return 'Siap, nanti kutitipkan ke satpam.';
      if (t.contains('terima kasih') || t.contains('makasih')) return 'Sama-sama!';
      return 'Siap, noted ya.';
    }
    if (peran == 'bantuan') {
      if (t.contains('terima kasih') || t.contains('makasih')) return 'Sama-sama kak, semoga harimu menyenangkan!';
      return 'Terima kasih sudah menghubungi Lapakita. Tim kami akan segera membantu ya kak.';
    }
    if (t.contains('stok') || t.contains('ada')) return 'Aku cek ke lapaknya dulu ya, nanti kukabari.';
    if (t.contains('segar') || t.contains('pilih')) return 'Siap, kupilihkan yang paling segar.';
    if (t.contains('terima kasih') || t.contains('makasih')) return 'Sama-sama! Selamat berbelanja.';
    return 'Oke, noted ya.';
  }
}

final Map<String, List<PesanChat>> _chatStore = {};

// Satu objek yang dipakai bersama oleh semua layar.
final AppState appState = AppState();
