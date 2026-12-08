import 'package:flutter/material.dart';

import '../data/dummy_data.dart';
import '../screens/detail_produk_screen.dart';
import '../screens/keranjang_screen.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import 'common.dart';

// Kalau produk berasal dari pasar lain, tanyakan dulu apakah pasar boleh diganti.
// Mengembalikan true kalau produk boleh dimasukkan ke keranjang.
Future<bool> siapkanTambah(BuildContext context, Produk p) async {
  final beda = p.pasar != appState.pasar.nama;
  final bentrok = appState.keranjang.isNotEmpty &&
      appState.keranjang.first.produk.pasar != p.pasar;
  if (!beda && !bentrok) return true;

  final ya = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text('Ganti pasar?'),
      content: Text(
        bentrok
            ? 'Produk ini dari ${p.pasar}. Keranjangmu berisi produk dari pasar lain, jadi keranjang akan dikosongkan.'
            : 'Produk ini dari ${p.pasar}. Pasar belanjamu akan diganti.',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(ctx).pop(false),
          child: const Text('Batal'),
        ),
        TextButton(
          onPressed: () => Navigator.of(ctx).pop(true),
          child: const Text(
            'Ganti pasar',
            style: TextStyle(color: AppColors.red, fontWeight: FontWeight.w700),
          ),
        ),
      ],
    ),
  );
  if (ya != true) return false;
  if (bentrok) appState.kosongkanKeranjang();
  appState.setPasar(daftarPasar.firstWhere((x) => x.nama == p.pasar));
  return true;
}

// Ikon keranjang dengan angka jumlah produk. Menekannya membuka Keranjang.
class CartButton extends StatelessWidget {
  // putih = true dipakai di atas bar merah (ikon dan angka berwarna putih)
  final bool putih;

  const CartButton({super.key, this.putih = false});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: appState,
      builder: (context, _) {
        final n = appState.jumlahProdukKeranjang;
        return Stack(
          clipBehavior: Clip.none,
          children: [
            IconButton(
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const KeranjangScreen()),
                );
              },
              icon: Icon(
                Icons.shopping_cart_outlined,
                size: 26,
                color: putih ? Colors.white : AppColors.red,
              ),
            ),
            if (n > 0)
              Positioned(
                top: 4,
                right: 4,
                child: Container(
                  constraints: const BoxConstraints(minWidth: 18),
                  height: 18,
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  decoration: BoxDecoration(
                    color: putih ? Colors.white : AppColors.red,
                    borderRadius: BorderRadius.circular(9),
                    border: Border.all(
                      color: putih ? AppColors.red : AppColors.background,
                      width: 2,
                    ),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    '$n',
                    style: TextStyle(
                      color: putih ? AppColors.red : Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

// Tombol kurang / tambah jumlah.
class UbahJumlah extends StatelessWidget {
  final int jumlah;
  final ValueChanged<int> onChanged;

  const UbahJumlah({super.key, required this.jumlah, required this.onChanged});

  Widget _tombol(IconData ikon, bool isi, VoidCallback onTap) {
    return InkWell(
      borderRadius: BorderRadius.circular(10),
      onTap: onTap,
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: isi ? AppColors.red : Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppColors.red, width: 1.5),
        ),
        child: Icon(ikon, size: 20, color: isi ? Colors.white : AppColors.red),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        _tombol(Icons.remove, false, () => onChanged(jumlah - 1)),
        Text('$jumlah', style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
        _tombol(Icons.add, true, () => onChanged(jumlah + 1)),
      ],
    );
  }
}

// Kartu produk di daftar produk (bentuk kotak, dua kolom).
class KartuProduk extends StatelessWidget {
  final Produk produk;

  const KartuProduk({super.key, required this.produk});

  Widget _aksi(BuildContext context, int jumlah) {
    if (produk.habis) {
      return SizedBox(
        width: double.infinity,
        height: 40,
        child: ElevatedButton(
          onPressed: null,
          style: ElevatedButton.styleFrom(
            disabledBackgroundColor: AppColors.disabled,
            disabledForegroundColor: AppColors.grey,
            elevation: 0,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
          child: const Text('Habis'),
        ),
      );
    }
    if (jumlah > 0) {
      return UbahJumlah(
        jumlah: jumlah,
        onChanged: (n) => appState.ubahJumlah(produk, n),
      );
    }
    return SizedBox(
      width: double.infinity,
      height: 40,
      child: OutlinedButton(
        onPressed: () async {
          final boleh = await siapkanTambah(context, produk);
          if (boleh) appState.tambah(produk);
        },
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.red,
          backgroundColor: Colors.white,
          side: const BorderSide(color: AppColors.red, width: 1.5),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
        ),
        child: const Text('+ Tambah'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: appState,
      builder: (context, _) {
        final jumlah = appState.jumlahDi(produk);
        return Opacity(
          opacity: produk.habis ? 0.55 : 1,
          child: InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => DetailProdukScreen(produk: produk),
                ),
              );
            },
            child: AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ImagePlaceholder(
                    height: 92,
                    width: double.infinity,
                    redup: produk.habis,
                    gambar: produk.gambarDasar,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    produk.nama,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                  ),
                  Text(
                    produk.lapak,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 11, color: AppColors.grey),
                  ),
                  const SizedBox(height: 4),
                  Text.rich(
                    TextSpan(
                      text: rupiah(produk.harga),
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: AppColors.red,
                      ),
                      children: [
                        TextSpan(
                          text: ' / ${produk.satuan}',
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w400,
                            color: AppColors.grey,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Spacer(),
                  _aksi(context, jumlah),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

// Kisi dua kolom berisi KartuProduk.
class GridProduk extends StatelessWidget {
  final List<Produk> daftar;

  const GridProduk({super.key, required this.daftar});

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
      itemCount: daftar.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        mainAxisExtent: 252,
      ),
      itemBuilder: (_, i) => KartuProduk(produk: daftar[i]),
    );
  }
}

// Tombol lebar di bawah layar: tulisan kiri dan kanan.
class TombolBar extends StatelessWidget {
  final String kiri;
  final String kanan;
  final VoidCallback? onPressed;

  const TombolBar({
    super.key,
    required this.kiri,
    required this.kanan,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 48,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.red,
          foregroundColor: Colors.white,
          disabledBackgroundColor: AppColors.disabled,
          disabledForegroundColor: AppColors.grey,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [Text(kiri), Text(kanan)],
        ),
      ),
    );
  }
}

// Bar keranjang di bawah daftar produk. Hanya muncul kalau keranjang ada isinya.
class BarKeranjang extends StatelessWidget {
  const BarKeranjang({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: appState,
      builder: (context, _) {
        if (appState.keranjang.isEmpty) return const SizedBox.shrink();
        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
          child: TombolBar(
            kiri: '${appState.jumlahProdukKeranjang} item · ${rupiah(appState.totalKeranjang)}',
            kanan: 'Lihat keranjang',
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const KeranjangScreen()),
              );
            },
          ),
        );
      },
    );
  }
}
