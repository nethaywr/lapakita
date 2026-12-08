import 'package:flutter/material.dart';

import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';
import 'chat_screen.dart';

class _Tanya {
  final String tanya;
  final String jawab;
  const _Tanya(this.tanya, this.jawab);
}

const List<_Tanya> _daftar = [
  _Tanya('Cara memesan di Lapakita',
      'Pilih pasar, masukkan produk ke keranjang, pilih jadwal pengantaran dan metode pembayaran, lalu bayar. Picker kami akan berbelanja di pasar untukmu dan kurir mengantarnya ke alamatmu.'),
  _Tanya('Bagaimana jika barang habis?',
      'Stok diperbarui oleh lapak. Produk yang habis tidak ditampilkan dan tidak bisa dipesan. Jika barang yang kamu terima bermasalah, ajukan komplain maksimal 2 jam setelah pesanan diterima.'),
  _Tanya('Cara membatalkan pesanan',
      'Pesanan dapat dibatalkan sebelum status "Sedang Belanja di Pasar". Hubungi tim Lapakita lewat chat bantuan di halaman Detail Pesanan.'),
  _Tanya('Pengembalian dana',
      'Dana dikembalikan ke Saldo Pengembalian Dana setelah pesanan dibatalkan atau komplain disetujui. Untuk pembayaran tunai, tidak ada dana yang perlu dikembalikan.'),
  _Tanya('Jam operasional dan slot pengiriman',
      'Tim Lapakita melayani setiap hari pukul 05.00 - 14.00. Pilih slot pengantaran saat checkout atau lewat banner di Beranda.'),
];

class PusatBantuanScreen extends StatefulWidget {
  const PusatBantuanScreen({super.key});

  @override
  State<PusatBantuanScreen> createState() => _PusatBantuanScreenState();
}

class _PusatBantuanScreenState extends State<PusatBantuanScreen> {
  String _kata = '';

  void _hubungi() {
    final p = appState.pesananAktif ?? (appState.pesanan.isNotEmpty ? appState.pesanan.first : null);
    if (p == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Buat pesanan dulu untuk chat dengan tim Lapakita')),
      );
      return;
    }
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => ChatScreen(pesanan: p, peran: 'bantuan')));
  }

  @override
  Widget build(BuildContext context) {
    final hasil = _daftar
        .where((t) => t.tanya.toLowerCase().contains(_kata.toLowerCase()) || t.jawab.toLowerCase().contains(_kata.toLowerCase()))
        .toList();
    return Scaffold(
      appBar: AppBar(title: const Text('Pusat Bantuan')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(
            onChanged: (v) => setState(() => _kata = v.trim()),
            decoration: InputDecoration(
              hintText: 'Cari bantuan',
              prefixIcon: const Icon(Icons.search),
              filled: true,
              fillColor: Colors.white,
            ),
          ),
          const SizedBox(height: 16),
          const Text('Pertanyaan populer', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          if (hasil.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 24),
              child: Center(
                child: Text('Tidak ada yang cocok. Coba kata lain atau hubungi Lapakita.',
                    style: TextStyle(fontSize: 12, color: AppColors.grey)),
              ),
            )
          else
            Container(
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14)),
              child: Column(
                children: [
                  for (var i = 0; i < hasil.length; i++) ...[
                    ExpansionTile(
                      shape: const Border(),
                      collapsedShape: const Border(),
                      tilePadding: const EdgeInsets.symmetric(horizontal: 16),
                      childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
                      expandedAlignment: Alignment.centerLeft,
                      title: Text(hasil[i].tanya, style: const TextStyle(fontSize: 14)),
                      children: [Text(hasil[i].jawab, style: const TextStyle(fontSize: 13, height: 1.5, color: AppColors.grey))],
                    ),
                    if (i < hasil.length - 1) const Divider(height: 1, indent: 16, endIndent: 16),
                  ],
                ],
              ),
            ),
          const SizedBox(height: 16),
          AppCard(
            color: AppColors.greenTint,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Butuh bantuan lain?', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
                const SizedBox(height: 4),
                const Text(
                  'Tim Lapakita siap membantu setiap hari pukul 05.00 - 14.00.',
                  style: TextStyle(fontSize: 12),
                ),
                const SizedBox(height: 12),
                PrimaryButton(label: 'Hubungi Lapakita', onPressed: _hubungi),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
