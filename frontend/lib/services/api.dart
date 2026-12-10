import 'dart:convert';
import 'package:http/http.dart' as http;

typedef JsonMap = Map<String, dynamic>;

// Galat dari server. Teksnya langsung bisa ditampilkan ke pengguna.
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

  // Token login. Tersimpan di memori saja: kalau halaman di-refresh, harus masuk lagi.
  static String? token;

  // Untuk demo jam lain, mis. '07:15' (butuh SIMULASI=true di backend). null = jam asli.
  static String? jamSimulasi;

  static bool get sudahMasuk => token != null;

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
    if (res.statusCode == 401) token = null;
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

  static Future<void> mintaOtp(String telepon) async {
    await _kirim('POST', '/auth/otp', body: {'telepon': telepon});
  }

  // Mengembalikan data pengguna. Token otomatis disimpan.
  static Future<JsonMap> masuk(String telepon, String kode) async {
    final data = await _kirim('POST', '/auth/masuk', body: {'telepon': telepon, 'kode': kode}) as JsonMap;
    token = data['token'] as String;
    return data['pengguna'] as JsonMap;
  }

  static void keluar() => token = null;

  static Future<JsonMap> profil() async => await _kirim('GET', '/saya') as JsonMap;

  // Kirim hanya yang berubah: nama, email, bahasa, notifikasi, metode_utama.
  static Future<JsonMap> ubahProfil(JsonMap perubahan) async =>
      await _kirim('PUT', '/saya', body: perubahan) as JsonMap;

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
  // Semua fungsi keranjang mengembalikan {item: [...], subtotal: n}.

  static Future<JsonMap> keranjang() async => await _kirim('GET', '/keranjang') as JsonMap;

  // jumlah 0 = hapus dari keranjang.
  static Future<JsonMap> setKeranjang(int produkId, int jumlah, {String? catatan}) async =>
      await _kirim('PUT', '/keranjang/$produkId', body: {
        'jumlah': jumlah,
        'catatan': ?catatan,
      }) as JsonMap;

  static Future<void> kosongkanKeranjang() async {
    await _kirim('DELETE', '/keranjang');
  }

  // ---------- Checkout dan pesanan ----------

  // {sekarang, hari_ini: {tanggal, slot: [...]}, besok: {...}}
  static Future<JsonMap> jadwal(int pasarId) async =>
      await _kirim('GET', '/jadwal', query: {'pasar_id': '$pasarId'}) as JsonMap;

  static Future<List<JsonMap>> daftarVoucher() async => _daftar(await _kirim('GET', '/voucher'));

  // Hitung harga dari keranjang. Cek field 'masalah' (null = bisa dipesan).
  static Future<JsonMap> ringkasan({String? voucher}) async =>
      await _kirim('POST', '/pesanan/ringkasan', body: {'voucher': ?voucher}) as JsonMap;

  // hari: 0 = hari ini, 1 = besok. batch: 1, 2, atau 3.
  static Future<JsonMap> buatPesanan({
    int? alamatId,
    JsonMap? alamat, // {penerima, hp, alamat}: dipakai kalau alamat belum tersimpan di server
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

  // Pembayaran dummy: menandai pesanan sudah dibayar.
  static Future<JsonMap> bayarPesanan(int id) async => await _kirim('POST', '/pesanan/$id/bayar') as JsonMap;
}
