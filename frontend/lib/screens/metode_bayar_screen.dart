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

  // Kotak logo sederhana (singkatan + warna), bukan logo asli.
  static const _logo = <String, (String, Color)>{
    'OVO': ('OVO', Color(0xFF4C2A86)),
    'DANA': ('DANA', Color(0xFF118EEA)),
    'ShopeePay / SPayLater': ('SPay', Color(0xFFEE4D2D)),
    'GoPay / GoPay Tabungan by Jago': ('GoPay', Color(0xFF00AED6)),
    'Jenius Pay': ('Pay', Color(0xFF00A9E0)),
    'QRIS': ('QRIS', Color(0xFFE61E2A)),
    'BCA Virtual Account': ('BCA', Color(0xFF0060AF)),
    'Mandiri Virtual Account': ('mandiri', Color(0xFF003D79)),
    'BRI Virtual Account': ('BRI', Color(0xFF00529C)),
    'BNI Virtual Account': ('BNI', Color(0xFFF15A23)),
    'COD (bayar tunai ke kurir)': ('Rp', Color(0xFF3F8F4B)),
  };

  Widget _kotakLogo(String nama) {
    final data = _logo[nama] ?? (nama.substring(0, 1), AppColors.grey);
    return Container(
      width: 54,
      height: 40,
      alignment: Alignment.center,
      decoration: BoxDecoration(color: data.$2, borderRadius: BorderRadius.circular(10)),
      child: Text(
        data.$1,
        maxLines: 1,
        style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w800),
      ),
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
            SizedBox(width: 54, child: Icon(Icons.add, color: AppColors.red, size: 30)),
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
