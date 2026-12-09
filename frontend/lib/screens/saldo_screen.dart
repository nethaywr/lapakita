import 'package:flutter/material.dart';

import '../data/dummy_data.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';
import 'tarik_saldo_screen.dart';

// Saldo pengembalian dana dan riwayatnya.
class SaldoScreen extends StatelessWidget {
  const SaldoScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: appState,
      builder: (context, _) {
        return Scaffold(
          appBar: AppBar(title: const Text('Saldo Pengembalian Dana')),
          body: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              AppCard(
                color: AppColors.greenTint,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Saldo kamu', style: TextStyle(fontSize: 12)),
                    const SizedBox(height: 2),
                    Text(rupiah(appState.saldo), style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w700)),
                    const SizedBox(height: 12),
                    OutlineAppButton(
                      label: 'Tarik saldo',
                      onPressed: appState.saldo > 0
                          ? () => Navigator.of(context).push(
                                MaterialPageRoute(builder: (_) => const TarikSaldoScreen()),
                              )
                          : null,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                'Dana dari pesanan yang dibatalkan, barang habis, atau komplain yang disetujui masuk ke sini. Saldo bisa ditarik ke e-wallet atau rekening bank.',
                style: TextStyle(fontSize: 12, color: AppColors.grey, height: 1.5),
              ),
              const SizedBox(height: 20),
              const Text('Riwayat saldo', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
              const SizedBox(height: 8),
              if (appState.mutasi.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 32),
                  child: Center(
                    child: Text('Belum ada riwayat saldo.', style: TextStyle(fontSize: 13, color: AppColors.grey)),
                  ),
                )
              else
                for (final m in appState.mutasi)
                  AppCard(
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(m.keterangan, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                              if (m.status != null)
                                Text(m.status!, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.red)),
                              Text(
                                '${m.waktu.day}/${m.waktu.month}/${m.waktu.year}, ${formatJam(m.waktu)}',
                                style: const TextStyle(fontSize: 11, color: AppColors.grey),
                              ),
                            ],
                          ),
                        ),
                        Text(
                          '${m.jumlah >= 0 ? '+' : '-'} ${rupiah(m.jumlah.abs())}',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: m.jumlah >= 0 ? AppColors.ink : AppColors.red,
                          ),
                        ),
                      ],
                    ),
                  ),
            ],
          ),
        );
      },
    );
  }
}
