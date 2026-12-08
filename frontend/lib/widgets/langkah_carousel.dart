import 'dart:async';

import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

// ===== PENGATURAN CAROUSEL (edit bagian ini saja) =====

// Daftar gambar tutorial, urut dari slide pertama sampai terakhir.
// File-nya ditaruh di folder assets/images/langkah/ .
// Jumlah slide mengikuti jumlah baris di daftar ini.
const List<String> _gambarLangkah = [
  'assets/images/langkah/langkah_1.jpg',
  'assets/images/langkah/langkah_2.jpg',
  'assets/images/langkah/langkah_3.jpg',
  'assets/images/langkah/langkah_4.jpg',
  'assets/images/langkah/langkah_5.jpg',
];

// Perbandingan lebar : tinggi gambarmu.
// Contoh: gambar 1200x600 -> 2 / 1, gambar 1600x900 -> 16 / 9, kotak -> 1 / 1.
const double _rasioGambar = 16 / 9;

// Jeda geser otomatis (detik).
const int _jedaDetik = 5;

// ======================================================

// Carousel tutorial di Beranda, isinya gambar buatan sendiri.
// Geser otomatis dan bisa digeser manual.
class LangkahCarousel extends StatefulWidget {
  const LangkahCarousel({super.key});

  @override
  State<LangkahCarousel> createState() => _LangkahCarouselState();
}

class _LangkahCarouselState extends State<LangkahCarousel> {
  final PageController _pageController = PageController();
  Timer? _timer;
  int _halaman = 0;

  @override
  void initState() {
    super.initState();
    _mulaiOtomatis();
  }

  // Muat semua gambar di awal supaya tidak berkedip saat berganti slide.
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    for (final path in _gambarLangkah) {
      precacheImage(AssetImage(path), context, onError: (e, s) {});
    }
  }

  // Dimulai ulang setiap halaman berganti, jadi kalau pengguna menggeser
  // sendiri, hitungan mulai dari awal lagi.
  void _mulaiOtomatis() {
    _timer?.cancel();
    if (_gambarLangkah.length < 2) return;
    _timer = Timer.periodic(const Duration(seconds: _jedaDetik), (_) {
      if (!_pageController.hasClients) return;
      final berikut = (_halaman + 1) % _gambarLangkah.length;
      _pageController.animateToPage(
        berikut,
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeOut,
      );
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _pageController.dispose();
    super.dispose();
  }

  // Kalau file gambar tidak ketemu, tampil kotak ini supaya mudah dicari salahnya.
  Widget _gambarHilang(String path) {
    return Container(
      color: AppColors.greenTint,
      alignment: Alignment.center,
      padding: const EdgeInsets.all(12),
      child: Text(
        'Gambar belum ditemukan:\n$path',
        textAlign: TextAlign.center,
        style: const TextStyle(fontSize: 11, color: AppColors.grey),
      ),
    );
  }

  Widget _titik(int i) {
    final aktif = i == _halaman;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      margin: const EdgeInsets.symmetric(horizontal: 3),
      width: aktif ? 16 : 6,
      height: 6,
      decoration: BoxDecoration(
        color: aktif ? Colors.white : const Color(0x99FFFFFF),
        borderRadius: BorderRadius.circular(3),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_gambarLangkah.isEmpty) return const SizedBox.shrink();
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: AspectRatio(
        aspectRatio: _rasioGambar,
        child: Stack(
          fit: StackFit.expand,
          children: [
            PageView.builder(
              controller: _pageController,
              itemCount: _gambarLangkah.length,
              onPageChanged: (i) {
                setState(() => _halaman = i);
                _mulaiOtomatis();
              },
              itemBuilder: (context, i) {
                final path = _gambarLangkah[i];
                return Image.asset(
                  path,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) =>
                      _gambarHilang(path),
                );
              },
            ),
            // Titik penanda halaman di bawah.
            if (_gambarLangkah.length > 1)
              Positioned(
                left: 0,
                right: 0,
                bottom: 8,
                child: Center(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0x55000000),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        for (var i = 0; i < _gambarLangkah.length; i++)
                          _titik(i),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
