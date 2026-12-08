// Jam tutup tiap pasar. Batas memesan setiap batch dihitung dari sini,
// supaya picker punya waktu cukup untuk belanja sebelum pasar tutup.
//
// Cara mengubah: tulis jam tutup pasar di daftar di bawah (jam * 60 + menit).
// Pasar yang belum ditulis memakai [jamTutupBawaan].

// Lama picker belanja sampai selesai, dalam menit.
const int durasiBelanjaMenit = 120;

// Kebanyakan pasar tradisional tutup sekitar siang setelah Dhuhur.
const int jamTutupBawaan = 12 * 60;

const Map<String, int> _jamTutupPasar = {
  'Pasar Wonokromo': 12 * 60 + 30, // 12.30
  // 'Nama Pasar': 11 * 60 + 30, // contoh: tutup 11.30
};

int jamTutupPasar(String namaPasar) => _jamTutupPasar[namaPasar] ?? jamTutupBawaan;

// Contoh: 750 menit menjadi "12.30"
String labelJam(int menit) {
  String dua(int n) => n.toString().padLeft(2, '0');
  return '${dua(menit ~/ 60)}.${dua(menit % 60)}';
}
