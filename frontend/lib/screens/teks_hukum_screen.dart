import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

class _Bagian {
  final String judul;
  final String isi;
  const _Bagian(this.judul, this.isi);
}

class _TeksHukum extends StatelessWidget {
  final String judul;
  final List<_Bagian> bagian;

  const _TeksHukum({required this.judul, required this.bagian});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(judul)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text('Terakhir diperbarui 1 November 2026', style: TextStyle(fontSize: 11, color: AppColors.grey)),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final b in bagian) ...[
                  Text(b.judul, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 4),
                  Text(b.isi, style: const TextStyle(fontSize: 13, height: 1.5)),
                  const SizedBox(height: 14),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class KebijakanPrivasiScreen extends StatelessWidget {
  const KebijakanPrivasiScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const _TeksHukum(
      judul: 'Kebijakan Privasi',
      bagian: [
        _Bagian('1. Data yang kami kumpulkan',
            'Nama, nomor telepon, email, alamat, lokasi, dan riwayat pesanan yang kamu berikan saat memakai Lapakita.'),
        _Bagian('2. Penggunaan data',
            'Untuk memproses pesanan, mengatur pengiriman, mengirim notifikasi, dan meningkatkan layanan.'),
        _Bagian('3. Berbagi data',
            'Hanya dengan picker, kurir, dan penyedia pembayaran sebatas yang dibutuhkan untuk pesananmu.'),
        _Bagian('4. Lokasi', 'Dipakai untuk menentukan pasar terdekat dan alamat pengiriman.'),
        _Bagian('5. Hakmu', 'Kamu dapat mengubah atau menghapus data lewat Atur Akun atau Pusat Bantuan.'),
      ],
    );
  }
}

class SyaratKetentuanScreen extends StatelessWidget {
  const SyaratKetentuanScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const _TeksHukum(
      judul: 'Syarat dan Ketentuan',
      bagian: [
        _Bagian('1. Layanan',
            'Lapakita membelanjakan kebutuhan dapurmu di pasar tradisional terdekat dan mengantarnya ke alamatmu.'),
        _Bagian('2. Akun', 'Kamu bertanggung jawab atas data dan nomor telepon yang terdaftar di akunmu.'),
        _Bagian('3. Harga',
            'Harga di aplikasi tetap dan berlaku per periode. Harga yang kamu lihat adalah harga yang kamu bayar.'),
        _Bagian('4. Ketersediaan barang',
            'Hanya produk yang tersedia yang ditampilkan dan bisa dipesan. Produk yang stoknya habis tidak ditampilkan.'),
        _Bagian('5. Pembatalan', 'Pesanan dapat dibatalkan sebelum status Sedang Belanja di Pasar.'),
        _Bagian('6. Komplain dan refund',
            'Komplain diajukan maksimal 2 jam setelah pesanan diterima, disertai foto bukti.'),
      ],
    );
  }
}
