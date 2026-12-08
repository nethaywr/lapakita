import 'dart:async';

import 'package:flutter/material.dart';

import '../data/checkout_data.dart';
import '../screens/pilih_pengantaran_screen.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';

// Banner di Beranda: batch yang sedang dibuka + hitung mundur yang berjalan.
// Diketuk untuk memilih jadwal pengantaran.
class BannerBatch extends StatefulWidget {
  const BannerBatch({super.key});

  @override
  State<BannerBatch> createState() => _BannerBatchState();
}

class _BannerBatchState extends State<BannerBatch> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    // Setiap detik layar ini digambar ulang supaya angka hitung mundur berjalan.
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  String _format(Duration d) {
    final total = d.isNegative ? Duration.zero : d;
    String dua(int n) => n.toString().padLeft(2, '0');
    return '${dua(total.inHours)}:${dua(total.inMinutes % 60)}:${dua(total.inSeconds % 60)}';
  }

  Future<void> _pilihJadwal() async {
    final awal = appState.slotPilihan; // bisa null: belum memilih
    final hasil = await Navigator.of(context).push<PilihanSlot>(
      MaterialPageRoute(
        builder: (_) => PilihPengantaranScreen(hari: awal?.hari, slot: awal?.slot),
      ),
    );
    if (hasil != null) appState.setSlotPilihan(hasil);
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: appState,
      builder: (context, _) {
        final status = statusBatchSekarang();
        final sisa = status.target.difference(waktuSekarang());
        final pilihan = appState.slotPilihan;
        String? jadwal;
        if (pilihan != null) {
          final s = slotUntuk(pilihan.hari)[pilihan.slot];
          jadwal = '${pilihan.hari == 0 ? 'Hari ini' : 'Besok'} · ${s.nama} ${s.jam}';
        }
        return Material(
          color: AppColors.red,
          borderRadius: BorderRadius.circular(16),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: _pilihJadwal,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    status.keterangan,
                    style: const TextStyle(color: Colors.white, fontSize: 12),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    status.judul,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          '${status.labelHitung} ${_format(sisa)}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.fromLTRB(12, 6, 6, 6),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'Pilih jadwal',
                              style: TextStyle(
                                color: AppColors.red,
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Icon(Icons.chevron_right, size: 16, color: AppColors.red),
                          ],
                        ),
                      ),
                    ],
                  ),
                  if (jadwal != null) ...[
                    const SizedBox(height: 6),
                    Text(
                      'Jadwalmu: $jadwal',
                      style: const TextStyle(color: Colors.white, fontSize: 12),
                    ),
                  ],
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
