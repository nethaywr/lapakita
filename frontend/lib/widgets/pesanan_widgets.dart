import 'package:flutter/material.dart';

import '../data/dummy_data.dart';
import '../screens/keranjang_screen.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';

// Tombol kecil untuk kartu pesanan. utama = merah penuh, selain itu garis merah.
class TombolKecil extends StatelessWidget {
  final String label;
  final VoidCallback onPressed;
  final bool utama;

  const TombolKecil({
    super.key,
    required this.label,
    required this.onPressed,
    this.utama = true,
  });

  @override
  Widget build(BuildContext context) {
    final bentuk = RoundedRectangleBorder(borderRadius: BorderRadius.circular(10));
    const teks = TextStyle(fontSize: 13, fontWeight: FontWeight.w600);
    return utama
        ? ElevatedButton(
            onPressed: onPressed,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.red,
              foregroundColor: Colors.white,
              elevation: 0,
              minimumSize: const Size(0, 40),
              padding: const EdgeInsets.symmetric(horizontal: 14),
              shape: bentuk,
              textStyle: teks,
            ),
            child: Text(label),
          )
        : OutlinedButton(
            onPressed: onPressed,
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.red,
              backgroundColor: Colors.white,
              side: const BorderSide(color: AppColors.red, width: 1.5),
              minimumSize: const Size(0, 40),
              padding: const EdgeInsets.symmetric(horizontal: 14),
              shape: bentuk,
              textStyle: teks,
            ),
            child: Text(label),
          );
  }
}

// Label status pesanan (merah muda = berjalan, hijau = selesai, abu = dibatalkan).
class LabelStatus extends StatelessWidget {
  final String status;

  const LabelStatus({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    Color latar = AppColors.redTint;
    Color teks = AppColors.red;
    if (status == 'Selesai') {
      latar = AppColors.green;
      teks = AppColors.ink;
    } else if (status == 'Dibatalkan') {
      latar = AppColors.disabled;
      teks = AppColors.grey;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      decoration: BoxDecoration(color: latar, borderRadius: BorderRadius.circular(10)),
      child: Text(
        status,
        style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: teks),
      ),
    );
  }
}

// "Beli lagi": memasukkan lagi produk pesanan lama ke keranjang.
void beliLagi(BuildContext context, Pesanan p) {
  final pasarBaru = daftarPasarCari(p.pasar);
  if (appState.keranjang.isNotEmpty &&
      appState.keranjang.first.produk.pasar != p.pasar) {
    appState.kosongkanKeranjang();
  }
  if (pasarBaru != null) appState.setPasar(pasarBaru);
  var masuk = 0;
  for (final i in p.item) {
    if (i.produk.habis) continue;
    appState.tambah(i.produk, jumlah: i.jumlah, catatan: i.catatan);
    masuk++;
  }
  if (masuk == 0) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Semua produk di pesanan ini sedang habis')),
    );
    return;
  }
  Navigator.of(context).push(
    MaterialPageRoute(builder: (_) => const KeranjangScreen()),
  );
}
