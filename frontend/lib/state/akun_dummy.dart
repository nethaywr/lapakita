// Daftar akun contoh, sementara sebelum ada backend.
// Isinya hilang setiap aplikasi ditutup.
// Akun untuk uji coba "Masuk": nomor 0858 5518 0349.
class AkunDummy {
  AkunDummy._();

  // kunci = nomor/email yang sudah dirapikan, isi = nama
  static final Map<String, String> _akun = {
    _kunci('085855180349'): 'Netha',
  };

  // Samakan penulisan: +62 858-5518-0349, 62858..., 858... semuanya jadi 0858...
  static String _kunci(String kontak) {
    final teks = kontak.trim().toLowerCase();
    if (teks.contains('@')) return teks;
    var angka = teks.replaceAll(RegExp(r'[^0-9]'), '');
    if (angka.startsWith('62')) {
      angka = '0${angka.substring(2)}';
    } else if (angka.startsWith('8')) {
      angka = '0$angka';
    }
    return angka;
  }

  static bool sudahTerdaftar(String kontak) => _akun.containsKey(_kunci(kontak));

  static String? namaDari(String kontak) => _akun[_kunci(kontak)];

  static void daftar(String kontak, String nama) {
    _akun[_kunci(kontak)] = nama;
  }

  // Pindahkan akun ke nomor baru (nama tetap).
  static void pindah(String lama, String baru) {
    final nama = _akun.remove(_kunci(lama)) ?? '';
    _akun[_kunci(baru)] = nama;
  }

  // Hapus akun, sehingga nomornya bisa mendaftar lagi dari awal.
  static void hapus(String kontak) {
    _akun.remove(_kunci(kontak));
  }
}
