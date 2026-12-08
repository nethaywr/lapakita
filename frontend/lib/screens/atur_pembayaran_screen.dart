import 'package:flutter/material.dart';

import '../data/checkout_data.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';
import 'metode_bayar_screen.dart';

// Memilih metode pembayaran utama yang otomatis terpilih saat checkout.
class AturPembayaranScreen extends StatelessWidget {
  const AturPembayaranScreen({super.key});

  Future<void> _ubah(BuildContext context) async {
    final hasil = await Navigator.of(context).push<String>(
      MaterialPageRoute(builder: (_) => MetodeBayarScreen(terpilih: appState.metodeUtama)),
    );
    if (hasil != null) appState.setMetodeUtama(hasil);
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: appState,
      builder: (context, _) {
        return Scaffold(
          appBar: AppBar(title: const Text('Atur Pembayaran')),
          body: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              AppCard(
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 18,
                      backgroundColor: AppColors.green,
                      child: Text(
                        appState.metodeUtama == null ? '?' : appState.metodeUtama!.substring(0, 1),
                        style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.ink),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Metode utama', style: TextStyle(fontSize: 11, color: AppColors.grey)),
                          Text(appState.metodeUtama ?? 'Belum dipilih', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
                        ],
                      ),
                    ),
                    TextButton(
                      onPressed: () => _ubah(context),
                      child: const Text('Ubah', style: TextStyle(color: AppColors.red, fontWeight: FontWeight.w600)),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Metode ini otomatis terpilih saat checkout. Kalau belum dipilih, kamu akan diminta memilih saat checkout.',
                style: TextStyle(fontSize: 12, color: AppColors.grey, height: 1.5),
              ),
              const SizedBox(height: 20),
              const Text('Metode yang tersedia', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
              const SizedBox(height: 8),
              for (final k in kelompokBayar)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: AppCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(k.judul, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            for (final m in k.metode)
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                                decoration: BoxDecoration(
                                  color: m == appState.metodeUtama ? AppColors.greenTint : Colors.white,
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(color: m == appState.metodeUtama ? AppColors.green : const Color(0xFFE3E6DD)),
                                ),
                                child: Text(m, style: const TextStyle(fontSize: 12)),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}
