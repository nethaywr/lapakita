import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

// Header merah di tab Kategori, Pesanan, dan Akun: ringkas, judul di tengah, dengan bayangan.
// Pasang di dalam Stack dan beri jarak atas isi halaman sebesar HeaderMerah.tinggi(context),
// supaya bayangannya tampak di atas isi halaman.
class HeaderMerah extends StatelessWidget {
  final String judul;
  final Widget? aksi; // opsional, di kanan (mis. keranjang)

  const HeaderMerah({super.key, required this.judul, this.aksi});

  static const double _isi = 44;
  static const double _jarak = 6;

  // Tinggi total header (termasuk area status bar).
  static double tinggi(BuildContext context) =>
      MediaQuery.of(context).padding.top + _isi + _jarak * 2;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(16, MediaQuery.of(context).padding.top + _jarak, 16, _jarak),
      decoration: const BoxDecoration(
        color: AppColors.red,      
      ),
      child: SizedBox(
        height: _isi,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Text(
              judul,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w700),
            ),
            if (aksi != null) Align(alignment: Alignment.centerRight, child: aksi),
          ],
        ),
      ),
    );
  }
}
