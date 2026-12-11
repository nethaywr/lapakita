import '../services/api.dart';
import 'package:flutter/foundation.dart';

import '../data/checkout_data.dart';
import '../data/dummy_data.dart';

class ItemKeranjang {
  final Produk produk;
  int jumlah;
  String catatan;

  ItemKeranjang({required this.produk, this.jumlah = 1, this.catatan = ''});
}

class Alamat {
  final int id;
  String label;
  String penerima;
  String hp;
  String alamat;
  String catatan;
  bool bawaan;
  int? idServer;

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
      catatan: '',
      bawaan: true,
    );

class MutasiSaldo {
  final String keterangan;
  final int jumlah;
  final DateTime waktu;
  final String? status;

  const MutasiSaldo({
    required this.keterangan,
    required this.jumlah,
    required this.waktu,
    this.status,
  });
}

const int minimumTarik = 10000;
const int biayaTarik = 2500;

class TawaranStok {
  final ItemPesanan item;
  final Produk? pengganti;
  String? hasil;

  TawaranStok({required this.item, this.pengganti});
}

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

String formatJam(DateTime t) => '${_dua(t.hour)}.${_dua(t.minute)}';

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

  final Map<String, DateTime> jam = {};

  int? bintang;
  String _ulasan = '';
  String? _komplain;
  String? alasanBatal;

  String get ulasan => _ulasan;
  set ulasan(String nilai) {
    _ulasan = nilai;
    appState._kirimUlasan(this);
  }

  String? get komplain => _komplain;
  set komplain(String? nilai) {
    _komplain = nilai;
    appState._kirimKomplain(this);
  }

  int? idServer;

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

class AppState extends ChangeNotifier {
  Pasar pasar = daftarPasar.first;
  String nama = '';
  String kontak = '';
  int tab = 0;

  PilihanSlot? slotPilihan;
  bool sedangMemuatKatalog = false;

  Future<void>? _katalogSiap;

  AppState() {
    _katalogSiap = muatKatalogDariServer();
  }

  Future<void> muatKatalogDariServer() async {
    sedangMemuatKatalog = true;
    notifyListeners();
    try {
      final rawPasar = await ApiService.ambilPasar();
      if (rawPasar.isNotEmpty) {
        daftarPasar
          ..clear()
          ..addAll(rawPasar.map(Pasar.fromJson));
        pasar = daftarPasar.firstWhere(
          (p) => p.nama == pasar.nama,
          orElse: () => daftarPasar.first,
        );
      }

      final rawProduk = await ApiService.ambilProduk();
      if (rawProduk.isNotEmpty) {
        daftarProduk
          ..clear()
          ..addAll(rawProduk.map(Produk.fromJson));
      }
    } catch (e) {
      debugPrint('Gagal memuat katalog dari server: $e');
    } finally {
      sedangMemuatKatalog = false;
      notifyListeners();
    }
  }

  final List<ItemKeranjang> keranjang = [];
  final List<String> riwayatCari = [];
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
    _sinkKeranjang(p, jumlah, catatan);
    notifyListeners();
  }

  void ubahJumlah(Produk p, int jumlah) {
    if (jumlah <= 0) {
      keranjang.removeWhere((i) => i.produk.kode == p.kode);
      _sinkKeranjang(p, 0, '');
    } else {
      final ada = itemDi(p);
      if (ada != null) {
        ada.jumlah = jumlah;
        _sinkKeranjang(p, jumlah, ada.catatan);
      }
    }
    notifyListeners();
  }

  void ubahCatatan(Produk p, String catatan) {
    final ada = itemDi(p);
    if (ada != null) ada.catatan = catatan;
  }

  void kosongkanKeranjang() {
    keranjang.clear();
    if (ApiService.sudahMasuk) _antre(() => ApiService.kosongkanKeranjang());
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
    masukKeServer();
  }

  // ===== Alamat, saldo, dan pembayaran utama =====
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
    _kirimAlamatBaru(baru, utama);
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
    _antre(() async {
      final id = a.idServer;
      if (!ApiService.sudahMasuk || id == null) return;
      await ApiService.ubahAlamat(id, {'label': label, 'penerima': penerima, 'hp': hp, 'alamat': alamat, 'catatan': catatan});
      if (utama) await ApiService.jadikanAlamatUtama(id);
    });
    notifyListeners();
  }

  bool hapusAlamat(Alamat a) {
    if (daftarAlamat.length <= 1) return false;
    daftarAlamat.removeWhere((x) => x.id == a.id);
    final utamaBaru = idUtama == a.id;
    if (utamaBaru) idUtama = daftarAlamat.first.id;
    _antre(() async {
      final id = a.idServer;
      if (!ApiService.sudahMasuk || id == null) return;
      await ApiService.hapusAlamat(id);
    });
    notifyListeners();
    return true;
  }

  void jadikanUtama(Alamat a) {
    idUtama = a.id;
    _antre(() async {
      final id = a.idServer;
      if (!ApiService.sudahMasuk || id == null) return;
      await ApiService.jadikanAlamatUtama(id);
    });
    notifyListeners();
  }

  void _selaraskanAlamatBawaan() {
    for (final a in daftarAlamat) {
      if (!a.bawaan) continue;
      if (nama.isNotEmpty) a.penerima = nama;
      if (telepon.isNotEmpty) a.hp = '0$telepon';
    }
  }

  int saldo = 0;
  final List<MutasiSaldo> mutasi = [];

  Future<void> muatSaldoDariServer() async {
    if (!ApiService.sudahMasuk) return;
    try {
      final data = await ApiService.infoSaldo();
      saldo = (data['saldo'] as num?)?.toInt() ?? 0;
      mutasi
        ..clear()
        ..addAll(
          (data['mutasi'] as List).cast<JsonMap>().map(
                (m) => MutasiSaldo(
                  keterangan: '${m['keterangan']}',
                  jumlah: (m['jumlah'] as num).toInt(),
                  waktu: DateTime.parse('${m['waktu']}').toLocal(),
                  status: m['status'] as String?,
                ),
              ),
        );
      notifyListeners();
    } catch (e) {
      debugPrint('Gagal memuat saldo: $e');
    }
  }

  void tambahSaldo(int jumlah, String keterangan) {
    saldo += jumlah;
    mutasi.insert(0, MutasiSaldo(keterangan: keterangan, jumlah: jumlah, waktu: DateTime.now()));
    notifyListeners();
  }

  Future<void> tarikSaldoServer({
    required int jumlah,
    required String tujuan,
    required String nomor,
  }) async {
    if (ApiService.sudahMasuk) {
      final res = await ApiService.tarikSaldo(jumlah: jumlah, tujuan: tujuan, nomor: nomor);
      saldo = (res['saldo'] as num).toInt();
      final m = res['mutasi'] as JsonMap;
      mutasi.insert(
        0,
        MutasiSaldo(
          keterangan: '${m['keterangan']}',
          jumlah: (m['jumlah'] as num).toInt(),
          waktu: DateTime.parse('${m['waktu']}').toLocal(),
          status: m['status'] as String?,
        ),
      );
      notifyListeners();
      return;
    }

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

  String? metodeUtama;

  void setMetodeUtama(String? metode) {
    metodeUtama = metode;
    if (ApiService.sudahMasuk) {
      _antre(() => ApiService.ubahProfil({'metode_utama': metode}));
    }
    notifyListeners();
  }

  // ===== Akun =====
  String? _email;
  String? _telepon;
  bool notifikasi = true;
  String bahasa = 'Indonesia';

  String get email => _email ?? (kontak.contains('@') ? kontak : '');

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
    if (!kontak.contains('@') && this.telepon.isNotEmpty) {
      kontak = '0${this.telepon}';
    }
    _selaraskanAlamatBawaan();
    if (ApiService.sudahMasuk) {
      _antre(() => ApiService.ubahProfil({
            'nama': this.nama,
            'email': _email,
            if (this.telepon.isNotEmpty) 'telepon': this.telepon,
          }));
    }
    notifyListeners();
  }

  void setBahasa(String nilai) {
    bahasa = nilai;
    if (ApiService.sudahMasuk) {
      _antre(() => ApiService.ubahProfil({'bahasa': nilai == 'English' ? 'en' : 'id'}));
    }
    notifyListeners();
  }

  void ubahNomor(String lokal) {
    _telepon = lokal;
    if (!kontak.contains('@')) kontak = '0$lokal';
    _selaraskanAlamatBawaan();
    if (ApiService.sudahMasuk && telepon.isNotEmpty) {
      _antre(() => ApiService.ubahProfil({'telepon': telepon}));
    }
    notifyListeners();
  }

  void setNotifikasi(bool nilai) {
    notifikasi = nilai;
    if (ApiService.sudahMasuk) {
      _antre(() => ApiService.ubahProfil({'notifikasi': nilai}));
    }
    notifyListeners();
  }

  Future<void> hapusAkun() async {
    if (ApiService.sudahMasuk) {
      await ApiService.hapusAkun();
    }
    keluar();
  }

  void keluar() {
    ApiService.keluar();
    nama = '';
    kontak = '';
    _email = null;
    _telepon = null;
    tab = 0;
    slotPilihan = null;
    keranjang.clear();
    pesanan.clear();
    riwayatCari.clear();
    _chatStore.clear();
    _dibaca.clear();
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
  // ===== Terhubung ke server =====
  Future<void> _antrean = Future<void>.value();

  void _antre(Future<void> Function() kerja) {
    _antrean = _antrean.then((_) => kerja()).catchError((Object e) {
      debugPrint('Gagal menyimpan ke server: $e');
    });
  }

  void _sinkKeranjang(Produk p, int jumlah, String catatan) {
    final id = int.tryParse(p.id ?? '');
    if (!ApiService.sudahMasuk || id == null) return;
    _antre(() async {
      await ApiService.setKeranjang(id, jumlah, catatan: catatan);
    });
  }

  Future<void> masukKeServer() async {
    try {
      final nomor = telepon.length >= 8 ? telepon : '81200000000';
      final pengguna = await ApiService.masuk(nomor, '123456');
      final namaServer = '${pengguna['nama'] ?? ''}';
      if (namaServer.isEmpty && nama.isNotEmpty) {
        await ApiService.ubahProfil({'nama': nama});
      } else if (namaServer.isNotEmpty) {
        nama = namaServer;
      }
      final emailServer = '${pengguna['email'] ?? ''}';
      if (emailServer.isNotEmpty) {
        _email = emailServer;
      }
      final telpServer = '${pengguna['telepon'] ?? ''}';
      if (telpServer.isNotEmpty) {
        _telepon = telpServer;
      }
      notifikasi = pengguna['notifikasi'] != false;
      bahasa = pengguna['bahasa'] == 'en' ? 'English' : 'Indonesia';
      metodeUtama = pengguna['metode_utama'] as String?;
      await muatDataPengguna();
      notifyListeners();
    } catch (e) {
      debugPrint('Gagal masuk ke server: $e');
    }
  }

  Future<bool> pulihkanSesi() async {
    await ApiService.muatTokenTersimpan();
    if (!ApiService.sudahMasuk) return false;
    try {
      final p = await ApiService.profil();
      nama = '${p['nama'] ?? ''}';
      final telp = '${p['telepon'] ?? ''}';
      _telepon = telp;
      _email = '${p['email'] ?? ''}'.isEmpty ? null : '${p['email']}';
      kontak = telp.isNotEmpty ? '0$telp' : (_email ?? '');
      notifikasi = p['notifikasi'] != false;
      bahasa = p['bahasa'] == 'en' ? 'English' : 'Indonesia';
      metodeUtama = p['metode_utama'] as String?;
      saldo = (p['saldo'] as num?)?.toInt() ?? 0;
      await muatDataPengguna();
      notifyListeners();
      return true;
    } catch (_) {
      await ApiService.keluar();
      return false;
    }
  }

  void _kirimUlasan(Pesanan p) {
    final id = p.idServer;
    final nilaiBintang = p.bintang;
    if (!ApiService.sudahMasuk || id == null || nilaiBintang == null) return;
    _antre(() async {
      await ApiService.beriUlasan(id, nilaiBintang, p._ulasan);
    });
  }

  void _kirimKomplain(Pesanan p) {
    final id = p.idServer;
    final teks = p._komplain;
    if (!ApiService.sudahMasuk || id == null || teks == null) return;
    _antre(() async {
      await ApiService.ajukanKomplain(id, teks);
    });
  }

  void _kirimAlamatBaru(Alamat a, bool utama) {
    if (!ApiService.sudahMasuk) return;
    _antre(() async {
      final r = await ApiService.tambahAlamat({
        'label': a.label,
        'penerima': a.penerima,
        'hp': a.hp,
        'alamat': a.alamat,
        'catatan': a.catatan,
        'bawaan': utama,
      });
      a.idServer = (r['id'] as num).toInt();
    });
  }

  Future<void> _muatAlamat() async {
    final daftar = await ApiService.daftarAlamat();
    if (daftar.isEmpty) {
      for (final a in List<Alamat>.of(daftarAlamat)) {
        final r = await ApiService.tambahAlamat({
          'label': a.label,
          'penerima': a.penerima,
          'hp': a.hp,
          'alamat': a.alamat,
          'catatan': a.catatan,
          'bawaan': a.id == idUtama,
        });
        a.idServer = (r['id'] as num).toInt();
      }
      return;
    }
    daftarAlamat.clear();
    var terbesar = 0;
    for (final r in daftar) {
      final id = (r['id'] as num).toInt();
      if (id > terbesar) terbesar = id;
      final a = Alamat(
        id: id,
        label: '${r['label']}',
        penerima: '${r['penerima']}',
        hp: '${r['hp']}',
        alamat: '${r['alamat']}',
        catatan: '${r['catatan'] ?? ''}',
      );
      a.idServer = id;
      daftarAlamat.add(a);
      if (r['bawaan'] == true) idUtama = id;
    }
    if (!daftarAlamat.any((a) => a.id == idUtama)) idUtama = daftarAlamat.first.id;
    _idBerikut = terbesar + 1;
  }

  Future<void> _muatChat() async {
    final daftar = await ApiService.daftarChat();
    _chatStore.clear();
    for (final r in daftar) {
      final kunci = '${r['pesanan_kode']}|${r['peran']}';
      _chatStore.putIfAbsent(kunci, () => <PesanChat>[]).add(
            PesanChat(
              teks: '${r['teks']}',
              dariSaya: r['dari_saya'] == true,
              waktu: DateTime.parse('${r['waktu']}').toLocal(),
            ),
          );
    }
    for (final e in _chatStore.entries) {
      _dibaca[e.key] = e.value.length;
    }
  }

  Future<void> muatDataPengguna() async {
    await _katalogSiap;
    await muatSaldoDariServer();
    try {
      await _muatAlamat();
    } catch (e) {
      debugPrint('Gagal memuat alamat: $e');
    }
    try {
      final k = await ApiService.keranjang();
      final baru = <ItemKeranjang>[];
      for (final r in (k['item'] as List).cast<JsonMap>()) {
        final id = r['produk_id'].toString();
        for (final p in daftarProduk) {
          if (p.id == id) {
            baru.add(ItemKeranjang(produk: p, jumlah: (r['jumlah'] as num).toInt(), catatan: '${r['catatan'] ?? ''}'));
            break;
          }
        }
      }
      keranjang
        ..clear()
        ..addAll(baru);
    } catch (e) {
      debugPrint('Gagal memuat keranjang: $e');
    }
    try {
      final daftar = await ApiService.daftarPesanan();
      final hasil = <Pesanan>[];
      for (final r in daftar) {
        final detail = await ApiService.detailPesanan((r['id'] as num).toInt());
        hasil.add(_pesananDariServer(detail));
      }
      pesanan
        ..clear()
        ..addAll(hasil);
    } catch (e) {
      debugPrint('Gagal memuat pesanan: $e');
    }
    try {
      await _muatChat();
    } catch (e) {
      debugPrint('Gagal memuat riwayat chat: $e');
    }
    notifyListeners();
  }

  Future<void> _selaraskanKeranjang() async {
    await _antrean;
    if (keranjang.any((i) => i.produk.id == null)) {
      await muatKatalogDariServer();
      final lama = List<ItemKeranjang>.of(keranjang);
      keranjang.clear();
      for (final i in lama) {
        Produk? baru;
        for (final x in daftarProduk) {
          if (x.id != null && x.kode == i.produk.kode) {
            baru = x;
            break;
          }
        }
        keranjang.add(ItemKeranjang(produk: baru ?? i.produk, jumlah: i.jumlah, catatan: i.catatan));
      }
    }
    await ApiService.kosongkanKeranjang();
    for (final i in keranjang) {
      final id = int.tryParse(i.produk.id ?? '');
      if (id == null) {
        throw ApiGalat(0, 'PRODUK_LOKAL', 'Data produk belum bisa dimuat dari server. Pastikan backend jalan, lalu coba lagi.');
      }
      await ApiService.setKeranjang(id, i.jumlah, catatan: i.catatan);
    }
  }

  Future<String?> periksaKeServer({String? voucher}) async {
    if (!ApiService.sudahMasuk) return 'Sesi masuk berakhir. Silakan masuk lagi.';
    try {
      await _selaraskanKeranjang();
      final h = await ApiService.ringkasan(voucher: voucher);
      final masalah = h['masalah'];
      return masalah == null ? null : '${(masalah as JsonMap)['pesan']}';
    } catch (e) {
      return '$e';
    }
  }

  static const List<String> _jamBatch = ['08.00 - 10.00', '10.00 - 12.00', '12.00 - 14.00'];

  Pesanan _pesananDariServer(JsonMap j) {
    final namaPasar = '${j['pasar']}';
    ItemPesanan itemDari(JsonMap i) {
      final id = i['produk_id']?.toString();
      Produk? asal;
      for (final x in daftarProduk) {
        if (x.id == id) {
          asal = x;
          break;
        }
      }
      return ItemPesanan(
        produk: Produk(
          id: id,
          pasarId: j['pasar_id']?.toString(),
          nama: '${i['nama']}',
          satuan: '${i['satuan']}',
          lapak: '${i['lapak']}',
          harga: (i['harga_satuan'] as num).toInt(),
          kategori: asal?.kategori ?? '',
          pasar: namaPasar,
          berkas: asal?.berkas,
        ),
        jumlah: (i['jumlah'] as num).toInt(),
        catatan: '${i['catatan'] ?? ''}',
      );
    }

    final kirim = DateTime.parse('${j['tanggal_kirim']}');
    final sekarang = DateTime.now();
    final selisihHari = DateTime(kirim.year, kirim.month, kirim.day)
        .difference(DateTime(sekarang.year, sekarang.month, sekarang.day))
        .inDays;
    final batch = (j['batch'] as num).toInt();
    final p = Pesanan(
      kode: '${j['kode']}',
      waktu: DateTime.parse('${j['dibuat_pada']}').toLocal(),
      status: '${j['status']}',
      pasar: namaPasar,
      item: [for (final i in (j['item'] as List).cast<JsonMap>()) itemDari(i)],
      alamat: '${j['alamat']}',
      penerima: '${j['penerima']}',
      hp: '${j['hp']}',
      hariKirim: selisihHari == 0 ? 'Hari ini' : (selisihHari == 1 ? 'Besok' : labelTanggal(kirim)),
      slotNama: 'Batch $batch',
      slotJam: _jamBatch[batch - 1],
      metode: '${j['metode_bayar']}',
      voucher: j['voucher_kode'] as String?,
      subtotal: (j['subtotal'] as num).toInt(),
      ongkir: (j['ongkir'] as num).toInt(),
      biayaLayanan: (j['biaya_layanan'] as num).toInt(),
      diskon: (j['diskon'] as num).toInt(),
      total: (j['total'] as num).toInt(),
    );
    p.idServer = (j['id'] as num).toInt();
    p.bintang = j['bintang'] == null ? null : (j['bintang'] as num).toInt();
    p._ulasan = '${j['ulasan'] ?? ''}';
    p._komplain = j['komplain'] as String?;
    for (final r in (j['riwayat'] as List).cast<JsonMap>()) {
      p.jam['${r['status']}'] = DateTime.parse('${r['waktu']}').toLocal();
    }
    return p;
  }

  Future<Pesanan> buatPesananServer({
    required String alamat,
    required String penerima,
    required String hp,
    required int hari,
    required int batch,
    required String metode,
    String? voucher,
    String catatanKurir = '',
  }) async {
    if (!ApiService.sudahMasuk) {
      throw ApiGalat(401, 'BELUM_MASUK', 'Sesi masuk berakhir. Silakan masuk lagi.');
    }
    await _selaraskanKeranjang();
    final hasil = await ApiService.buatPesanan(
      alamat: {'penerima': penerima, 'hp': hp, 'alamat': alamat},
      hari: hari,
      batch: batch,
      metodeBayar: metode,
      voucher: voucher,
      catatanKurir: catatanKurir,
    );
    final id = (hasil['id'] as num).toInt();
    if (!metodeCOD(metode)) {
      try {
        await ApiService.bayarPesanan(id);
      } catch (e) {
        debugPrint('Gagal menandai lunas: $e');
      }
    }
    final p = _pesananDariServer(await ApiService.detailPesanan(id));
    pesanan.insert(0, p);
    slotPilihan = null;
    keranjang.clear();
    notifyListeners();
    return p;
  }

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

  Future<void> batalkanPesanan(Pesanan p, {String? alasan}) async {
    if (p.status != 'Pesanan Diterima') return;
    final id = p.idServer;
    if (ApiService.sudahMasuk && id != null) {
      await ApiService.batalkanPesanan(id);
      await muatSaldoDariServer();
    } else if (!metodeCOD(p.metode)) {
      tambahSaldo(p.total, 'Pesanan ${p.kode} dibatalkan');
    }
    p.alasanBatal = alasan;
    p.status = 'Dibatalkan';
    p.jam['Dibatalkan'] = DateTime.now();
    notifyListeners();
  }

  void majukanStatus(Pesanan p) {
    final i = p.indeksStatus;
    if (i >= 0 && i < urutanStatus.length - 1) {
      p.status = urutanStatus[i + 1];
      p.jam[p.status] = DateTime.now();
      final id = p.idServer;
      if (ApiService.sudahMasuk && id != null) {
        _antre(() async {
          await ApiService.majukanStatus(id);
        });
      }
      notifyListeners();
    }
  }

  // ===== Chat & barang habis =====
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

  void tandaiDibacaDiam(Pesanan p, String peran) {
    _dibaca['${p.kode}|$peran'] = chatUntuk(p, peran).length;
  }

  void tandaiDibaca(Pesanan p, String peran) {
    tandaiDibacaDiam(p, peran);
    notifyListeners();
  }

  void _simpanPesanChatKeServer(String kode, String peran, String teks, bool dariSaya) {
    if (!ApiService.sudahMasuk) return;
    _antre(() async {
      await ApiService.kirimPesanChat(
        pesananKode: kode,
        peran: peran,
        teks: teks,
        dariSaya: dariSaya,
      );
    });
  }

  void kirimChat(Pesanan p, String peran, String teks) {
    final isi = teks.trim();
    if (isi.isEmpty) return;
    chatUntuk(p, peran).add(PesanChat(teks: isi, dariSaya: true, waktu: DateTime.now()));
    _simpanPesanChatKeServer(p.kode, peran, isi, true);
    notifyListeners();
    Future.delayed(const Duration(milliseconds: 1500), () {
      final balasan = _jawabOtomatis(peran, isi);
      chatUntuk(p, peran).add(PesanChat(
        teks: balasan,
        dariSaya: false,
        waktu: DateTime.now(),
      ));
      _simpanPesanChatKeServer(p.kode, peran, balasan, false);
      notifyListeners();
    });
  }

  bool adaTawaranMenunggu(Pesanan p) =>
      chatUntuk(p, 'picker').any((m) => m.tawaran != null && m.tawaran!.hasil == null);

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
    _simpanPesanChatKeServer(p.kode, 'picker', teks, false);
    notifyListeners();
    return true;
  }

  void jawabTawaran(Pesanan p, PesanChat pesan, String pilihan) {
    final t = pesan.tawaran;
    if (t == null || t.hasil != null || !p.aktif) return;
    var jawab = pilihan;
    if (jawab == 'ganti' && t.pengganti == null) jawab = 'hapus';
    if (jawab == 'hapus' && p.item.length <= 1) jawab = 'batal';
    t.hasil = jawab;

    final bayarDimuka = !metodeCOD(p.metode);
    final chat = chatUntuk(p, 'picker');
    final idServer = p.idServer;
    final produkAsalId = int.tryParse(t.item.produk.id ?? '');
    final penggantiId = int.tryParse(t.pengganti?.id ?? '');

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
        if (!ApiService.sudahMasuk || idServer == null) {
          tambahSaldo(selisih, 'Selisih harga ${p.kode}');
        }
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
        if (!ApiService.sudahMasuk || idServer == null) {
          tambahSaldo(potong, 'Barang habis: ${t.item.produk.nama} (${p.kode})');
        }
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
        if (!ApiService.sudahMasuk || idServer == null) {
          tambahSaldo(kembali, 'Pesanan ${p.kode} dibatalkan');
        }
        balasan += ' ${_rp(kembali)} dikembalikan ke Saldo Lapakita.';
      } else {
        balasan += ' Karena bayar tunai, tidak ada dana yang perlu dikembalikan.';
      }
    }

    if (ApiService.sudahMasuk && idServer != null) {
      _antre(() async {
        await ApiService.selesaikanBarangHabis(
          idServer,
          aksi: jawab,
          produkId: produkAsalId,
          penggantiId: penggantiId,
        );
        await muatSaldoDariServer();
      });
    }

    chat.add(PesanChat(teks: saya, dariSaya: true, waktu: DateTime.now()));
    _simpanPesanChatKeServer(p.kode, 'picker', saya, true);
    notifyListeners();
    Future.delayed(const Duration(milliseconds: 1000), () {
      chat.add(PesanChat(teks: balasan, dariSaya: false, waktu: DateTime.now()));
      _simpanPesanChatKeServer(p.kode, 'picker', balasan, false);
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

final AppState appState = AppState();