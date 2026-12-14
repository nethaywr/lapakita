import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

typedef JsonMap = Map<String, dynamic>;

class ApiGalat implements Exception {
  final int status;
  final String kode;
  final String pesan;

  ApiGalat(this.status, this.kode, this.pesan);

  @override
  String toString() => pesan;
}

class ApiService {
  static const String baseUrl = 'http://localhost:3000/api';
  static const String _kunciToken = 'lapakita_jwt_token';

  static String? token;
  static String? jamSimulasi;

  static bool get sudahMasuk => token != null;

  static Future<void> simpanToken(String? nilai) async {
    token = nilai;
    final prefs = await SharedPreferences.getInstance();
    if (nilai == null) {
      await prefs.remove(_kunciToken);
    } else {
      await prefs.setString(_kunciToken, nilai);
    }
  }

  static Future<void> muatTokenTersimpan() async {
    final prefs = await SharedPreferences.getInstance();
    token = prefs.getString(_kunciToken);
  }

  static Map<String, String> _header() => {
        'Content-Type': 'application/json',
        if (token != null) 'Authorization': 'Bearer $token',
        'X-Jam-Simulasi': ?jamSimulasi,
      };

  static Future<dynamic> _kirim(
    String metode,
    String path, {
    Map<String, String>? query,
    Object? body,
  }) async {
    final uri = Uri.parse('$baseUrl$path').replace(queryParameters: query);
    final isi = body == null ? null : jsonEncode(body);
    late http.Response res;
    try {
      switch (metode) {
        case 'POST':
          res = await http.post(uri, headers: _header(), body: isi);
        case 'PUT':
          res = await http.put(uri, headers: _header(), body: isi);
        case 'DELETE':
          res = await http.delete(uri, headers: _header());
        default:
          res = await http.get(uri, headers: _header());
      }
    } catch (_) {
      throw ApiGalat(0, 'TIDAK_TERHUBUNG', 'Tidak bisa terhubung ke server. Pastikan backend sedang jalan.');
    }

    dynamic hasil;
    try {
      hasil = jsonDecode(res.body);
    } catch (_) {
      throw ApiGalat(res.statusCode, 'RESPON_SALAH', 'Jawaban server tidak dikenali');
    }
    if (res.statusCode >= 200 && res.statusCode < 300) return hasil['data'];
    if (res.statusCode == 401) await simpanToken(null);
    throw ApiGalat(
      res.statusCode,
      '${hasil['kode'] ?? 'GALAT'}',
      '${hasil['pesan'] ?? 'Gagal memuat data dari server'}',
    );
  }

  static Future<dynamic> get(String path, {Map<String, String>? query}) =>
      _kirim('GET', path, query: query);

  static List<JsonMap> _daftar(dynamic data) => (data as List).cast<JsonMap>();

  // ---------- Pasar dan produk ----------

  static Future<List<JsonMap>> ambilPasar() async => _daftar(await get('/pasar'));

  static Future<List<JsonMap>> ambilProduk({
    String? pasarId,
    String? kategori,
    String? q,
  }) async {
    final query = <String, String>{};
    if (pasarId != null && pasarId.isNotEmpty) query['pasar_id'] = pasarId;
    if (kategori != null && kategori.isNotEmpty) query['kategori'] = kategori;
    if (q != null && q.isNotEmpty) query['q'] = q;
    return _daftar(await get('/produk', query: query.isEmpty ? null : query));
  }

  // ---------- Masuk dan profil ----------

  static Future<JsonMap> cekKontak(String kontak) async =>
      await _kirim('GET', '/auth/cek', query: {'kontak': kontak}) as JsonMap;

  static Future<void> mintaOtp(String telepon) async {
    await _kirim('POST', '/auth/otp', body: {'telepon': telepon});
  }

  static Future<JsonMap> masuk(String telepon, String kode) async {
    final data = await _kirim('POST', '/auth/masuk', body: {'telepon': telepon, 'kode': kode}) as JsonMap;
    await simpanToken(data['token'] as String);
    return data['pengguna'] as JsonMap;
  }

  static Future<JsonMap> masukDenganGoogle({
    String? idToken,
    String? accessToken,
    required String email,
    required String nama,
  }) async {
    final data = await _kirim('POST', '/auth/google', body: {
      'idToken': idToken,
      'accessToken': accessToken,
      'email': email,
      'nama': nama,
    }) as JsonMap;
    await simpanToken(data['token'] as String);
    return data;
  }

  static Future<void> keluar() async => simpanToken(null);

  static Future<JsonMap> profil() async => await _kirim('GET', '/saya') as JsonMap;

  static Future<JsonMap> ubahProfil(JsonMap perubahan) async =>
      await _kirim('PUT', '/saya', body: perubahan) as JsonMap;

  static Future<void> hapusAkun() async {
    await _kirim('DELETE', '/saya');
    await simpanToken(null);
  }

  // ---------- Saldo dan penarikan ----------

  static Future<JsonMap> infoSaldo() async => await _kirim('GET', '/saya/saldo') as JsonMap;

  static Future<JsonMap> tarikSaldo({
    required int jumlah,
    required String tujuan,
    required String nomor,
  }) async =>
      await _kirim('POST', '/saya/saldo/tarik', body: {
        'jumlah': jumlah,
        'tujuan': tujuan,
        'nomor': nomor,
      }) as JsonMap;

  // ---------- Alamat ----------

  static Future<List<JsonMap>> daftarAlamat() async => _daftar(await _kirim('GET', '/alamat'));

  static Future<JsonMap> tambahAlamat(JsonMap isi) async =>
      await _kirim('POST', '/alamat', body: isi) as JsonMap;

  static Future<JsonMap> ubahAlamat(int id, JsonMap isi) async =>
      await _kirim('PUT', '/alamat/$id', body: isi) as JsonMap;

  static Future<JsonMap> jadikanAlamatUtama(int id) async =>
      await _kirim('POST', '/alamat/$id/bawaan') as JsonMap;

  static Future<void> hapusAlamat(int id) async {
    await _kirim('DELETE', '/alamat/$id');
  }

  // ---------- Keranjang ----------

  static Future<JsonMap> keranjang() async => await _kirim('GET', '/keranjang') as JsonMap;

  static Future<JsonMap> setKeranjang(int produkId, int jumlah, {String? catatan}) async =>
      await _kirim('PUT', '/keranjang/$produkId', body: {
        'jumlah': jumlah,
        'catatan': ?catatan,
      }) as JsonMap;

  static Future<void> kosongkanKeranjang() async {
    await _kirim('DELETE', '/keranjang');
  }

  // ---------- Checkout dan pesanan ----------

  static Future<JsonMap> jadwal(int pasarId) async =>
      await _kirim('GET', '/jadwal', query: {'pasar_id': '$pasarId'}) as JsonMap;

  static Future<List<JsonMap>> daftarVoucher() async => _daftar(await _kirim('GET', '/voucher'));

  static Future<JsonMap> ringkasan({String? voucher}) async =>
      await _kirim('POST', '/pesanan/ringkasan', body: {'voucher': ?voucher}) as JsonMap;

  static Future<JsonMap> buatPesanan({
    int? alamatId,
    JsonMap? alamat,
    required int hari,
    required int batch,
    required String metodeBayar,
    String? voucher,
    String? catatanKurir,
  }) async =>
      await _kirim('POST', '/pesanan', body: {
        'alamat': ?alamat,
        'alamat_id': ?alamatId,
        'hari': hari,
        'batch': batch,
        'metode_bayar': metodeBayar,
        'voucher': ?voucher,
        'catatan_kurir': ?catatanKurir,
      }) as JsonMap;

  static Future<List<JsonMap>> daftarPesanan() async => _daftar(await _kirim('GET', '/pesanan'));

  static Future<JsonMap> detailPesanan(int id) async => await _kirim('GET', '/pesanan/$id') as JsonMap;

  static Future<JsonMap> batalkanPesanan(int id) async =>
      await _kirim('POST', '/pesanan/$id/batal') as JsonMap;

  static Future<void> beriUlasan(int id, int bintang, String ulasan) async {
    await _kirim('POST', '/pesanan/$id/ulasan', body: {'bintang': bintang, 'ulasan': ulasan});
  }

  static Future<void> ajukanKomplain(int id, String teks) async {
    await _kirim('POST', '/pesanan/$id/komplain', body: {'teks': teks});
  }

  // ---------- Chat ----------

  static Future<List<JsonMap>> daftarChat() async => _daftar(await _kirim('GET', '/chat'));

  static Future<JsonMap> kirimPesanChat({
    required String pesananKode,
    required String peran,
    required String teks,
    required bool dariSaya,
  }) async =>
      await _kirim('POST', '/chat', body: {
        'pesanan_kode': pesananKode,
        'peran': peran,
        'teks': teks,
        'dari_saya': dariSaya,
      }) as JsonMap;

  // Khusus demo (butuh SIMULASI=true)
  static Future<void> majukanStatus(int id) async {
    await _kirim('POST', '/simulasi/pesanan/$id/maju');
  }

  static Future<JsonMap> selesaikanBarangHabis(
    int id, {
    required String aksi,
    int? produkId,
    int? penggantiId,
  }) async =>
      await _kirim('POST', '/simulasi/pesanan/$id/barang-habis', body: {
        'aksi': aksi,
        'produk_id': ?produkId,
        'pengganti_id': ?penggantiId,
      }) as JsonMap;

  static Future<JsonMap> bayarPesanan(int id) async => await _kirim('POST', '/pesanan/$id/bayar') as JsonMap;
}