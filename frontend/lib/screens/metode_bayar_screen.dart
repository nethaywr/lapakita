import 'package:flutter/material.dart';

import '../data/checkout_data.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';

// Pilih metode pembayaran: satu halaman berisi semua kelompok metode.
// Ketuk salah satu baris, pilihan langsung dipakai dan layar menutup.
class MetodeBayarScreen extends StatelessWidget {
  final String? terpilih; // null = belum memilih apa pun

  const MetodeBayarScreen({super.key, this.terpilih});

  // Gambar logo ada di assets/logo/ (latar putih, ukuran 2:1).
  static const _gambar = <String, String>{
    'OVO': 'assets/logo/ovo.png',
    'DANA': 'assets/logo/dana.png',
    'ShopeePay / SPayLater': 'assets/logo/shopeepay.png',
    'GoPay / GoPay Tabungan by Jago': 'assets/logo/gopay.png',
    'QRIS': 'assets/logo/qris.png',
    'BCA Virtual Account': 'assets/logo/bca.png',
    'Mandiri Virtual Account': 'assets/logo/mandiri.png',
    'BRI Virtual Account': 'assets/logo/bri.png',
    'BNI Virtual Account': 'assets/logo/bni.png',
  };

  static const double _lebarLogo = 72;
  static const double _tinggiLogo = 36;

  // Cadangan kalau gambar tidak ada: kotak berisi huruf pertama.
  Widget _kotakTeks(String nama) {
    return Container(
      width: _lebarLogo,
      height: _tinggiLogo,
      alignment: Alignment.center,
      decoration: BoxDecoration(color: AppColors.grey, borderRadius: BorderRadius.circular(8)),
      child: Text(
        nama.substring(0, 1),
        style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w800),
      ),
    );
  }

  Widget _kotakLogo(String nama) {
    final path = _gambar[nama];
    if (path == null) {
      // COD tidak punya logo: pakai ikon uang.
      return Container(
        width: _lebarLogo,
        height: _tinggiLogo,
        alignment: Alignment.center,
        child: const Icon(Icons.payments_outlined, color: AppColors.green, size: 28),
      );
    }
    return Image.asset(
      path,
      width: _lebarLogo,
      height: _tinggiLogo,
      fit: BoxFit.contain,
      errorBuilder: (_, _, _) => _kotakTeks(nama),
    );
  }

  Widget _judul(String teks, {bool bantuan = false}) {
    return Padding(
      padding: const EdgeInsets.only(top: 18, bottom: 10),
      child: Row(
        children: [
          Text(teks, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
          if (bantuan) ...[
            const SizedBox(width: 8),
            const Icon(Icons.help_outline, size: 18, color: AppColors.grey),
          ],
        ],
      ),
    );
  }

  Widget _baris(BuildContext context, String nama) {
    final aktif = terpilih == nama;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: () => Navigator.of(context).pop(nama),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: aktif ? AppColors.red : AppColors.border, width: aktif ? 2 : 1),
          ),
          child: Row(
            children: [
              _kotakLogo(nama),
              const SizedBox(width: 16),
              Expanded(child: Text(nama, style: const TextStyle(fontSize: 14))),
              if (aktif) const Icon(Icons.check_circle, color: AppColors.red, size: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _tambahKartu(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(10),
      onTap: () => tampilkanSegera(context, 'Tambah kartu'),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppColors.border),
        ),
        child: const Row(
          children: [
            SizedBox(width: 72, child: Icon(Icons.add, color: AppColors.red, size: 30)),
            SizedBox(width: 16),
            Expanded(child: Text('Tambah kartu baru', style: TextStyle(fontSize: 14))),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Pembayaran'),
            Text(
              appState.pasar.nama,
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w400, color: AppColors.grey),
            ),
          ],
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
        children: [
          for (final k in kelompokBayar) ...[
            _judul(k.judul, bantuan: k.judul == 'Transfer bank'),
            for (final m in k.metode) _baris(context, m),
            // Kartu kredit & debit ada di antara pembayaran instan dan transfer bank.
            if (k.judul == 'Pembayaran instan') ...[
              _judul('Kartu kredit & debit'),
              _tambahKartu(context),
            ],
          ],
        ],
      ),
    );
  }
}
