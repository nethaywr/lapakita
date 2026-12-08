import 'package:flutter/material.dart';

import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';
import '../widgets/pesanan_widgets.dart';
import 'komplain_screen.dart';

// Daftar pesanan selesai beserta status komplainnya.
class KomplainPesananScreen extends StatelessWidget {
  const KomplainPesananScreen({super.key});

  Widget _kartu(BuildContext context, Pesanan p) {
    final sisa = p.sisaKomplain;
    final bisa = p.komplain == null && sisa != null && sisa > Duration.zero;
    String info;
    if (p.komplain != null) {
      info = 'Komplain diajukan: ${p.komplain}';
    } else if (bisa) {
      info = 'Sisa waktu komplain ${sisa.inHours} jam ${sisa.inMinutes % 60} menit';
    } else {
      info = 'Batas waktu komplain sudah lewat';
    }
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(child: Text(p.kode, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700))),
                LabelStatus(status: p.status),
              ],
            ),
            Text(p.ringkasan, style: const TextStyle(fontSize: 12, color: AppColors.grey)),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(child: Text(info, style: const TextStyle(fontSize: 12))),
                if (bisa)
                  TombolKecil(
                    label: 'Ajukan',
                    onPressed: () {
                      Navigator.of(context).push(MaterialPageRoute(builder: (_) => KomplainScreen(pesanan: p)));
                    },
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: appState,
      builder: (context, _) {
        final daftar = appState.pesanan.where((p) => p.status == 'Selesai').toList();
        return Scaffold(
          appBar: AppBar(title: const Text('Komplain Pesanan')),
          body: daftar.isEmpty
              ? const Center(
                  child: Padding(
                    padding: EdgeInsets.all(32),
                    child: Text(
                      'Belum ada pesanan selesai.\nKomplain bisa diajukan maksimal 2 jam setelah pesanan diterima.',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 13, color: AppColors.grey, height: 1.5),
                    ),
                  ),
                )
              : ListView(
                  padding: const EdgeInsets.all(20),
                  children: [for (final p in daftar) _kartu(context, p)],
                ),
        );
      },
    );
  }
}
