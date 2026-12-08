import 'package:flutter/material.dart';

import '../data/checkout_data.dart';
import '../data/dummy_data.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';
import 'lacak_pesanan_screen.dart';

// Layar setelah pembayaran berhasil. Pesanan sudah masuk ke Riwayat.
class BayarBerhasilScreen extends StatelessWidget {
  final Pesanan pesanan;

  const BayarBerhasilScreen({super.key, required this.pesanan});

  Widget _baris(String kiri, String kanan, {bool tebal = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(kiri, style: TextStyle(fontSize: tebal ? 16 : 14)),
          Text(kanan, style: TextStyle(fontSize: tebal ? 16 : 14, fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cod = metodeCOD(pesanan.metode);
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    const SizedBox(height: 32),
                    Container(
                      width: 96,
                      height: 96,
                      decoration: const BoxDecoration(color: AppColors.green, shape: BoxShape.circle),
                      child: const Icon(Icons.check, size: 52, color: AppColors.ink),
                    ),
                    const SizedBox(height: 16),
                    Text(cod ? 'Pesanan berhasil dibuat' : 'Pembayaran berhasil', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700)),
                    const SizedBox(height: 8),
                    Text(
                      cod
                          ? 'Siapkan uang tunai ${rupiah(pesanan.total)} untuk dibayar ke kurir saat pesanan tiba. Pesananmu akan segera dibelanjakan di ${pesanan.pasar}.'
                          : 'Pesananmu diterima dan akan segera dibelanjakan di ${pesanan.pasar}.',
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 14, color: AppColors.grey, height: 1.5),
                    ),
                    const SizedBox(height: 20),
                    AppCard(
                      child: Column(
                        children: [
                          _baris('Kode pesanan', pesanan.kode),
                          _baris('Pengiriman', '${pesanan.hariKirim} · ${pesanan.slotJam}'),
                          _baris('Metode', pesanan.metode),
                          const Divider(height: 20),
                          _baris(cod ? 'Total tagihan' : 'Total', rupiah(pesanan.total), tebal: true),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
              child: Column(
                children: [
                  PrimaryButton(
                    label: 'Lacak pesanan',
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => LacakPesananScreen(pesanan: pesanan)),
                      );
                    },
                  ),
                  const SizedBox(height: 8),
                  OutlineAppButton(
                    label: 'Kembali ke beranda',
                    onPressed: () {
                      appState.pindahTab(0);
                      Navigator.of(context).popUntil((rute) => rute.isFirst);
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
