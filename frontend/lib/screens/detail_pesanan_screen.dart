import 'package:flutter/material.dart';

import '../data/dummy_data.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';
import '../widgets/pesanan_widgets.dart';
import '../widgets/chat_widgets.dart';
import 'chat_screen.dart';
import 'lacak_pesanan_screen.dart';

// Rincian lengkap satu pesanan.
class DetailPesananScreen extends StatelessWidget {
  final Pesanan pesanan;

  const DetailPesananScreen({super.key, required this.pesanan});

  Widget _baris(String kiri, String kanan, {bool tebal = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(kiri, style: TextStyle(fontSize: tebal ? 16 : 14, fontWeight: tebal ? FontWeight.w700 : FontWeight.w400)),
          Text(kanan, style: TextStyle(fontSize: tebal ? 16 : 14, fontWeight: tebal ? FontWeight.w700 : FontWeight.w600)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: appState,
      builder: (context, _) {
        final p = pesanan;
        return Scaffold(
          appBar: AppBar(title: const Text('Detail Pesanan')),
          body: Column(
            children: [
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(20),
                  children: [
                    AppCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(p.kode, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
                              ),
                              LabelStatus(status: p.status),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${p.tanggal} · ${p.hariKirim}, ${p.slotJam} (${p.slotNama})',
                            style: const TextStyle(fontSize: 12, color: AppColors.grey),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                    AppCard(
                      child: Row(
                        children: [
                          const Icon(Icons.location_on_outlined, color: AppColors.grey),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(p.penerima, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
                                Text(p.alamat, style: const TextStyle(fontSize: 13)),
                                Text(p.hp, style: const TextStyle(fontSize: 12, color: AppColors.grey)),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                    AppCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(p.pasar, style: const TextStyle(fontSize: 12, color: AppColors.grey)),
                          const SizedBox(height: 6),
                          for (final i in p.item)
                            Padding(
                              padding: const EdgeInsets.symmetric(vertical: 4),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text('${i.produk.nama} x${i.jumlah}', style: const TextStyle(fontSize: 14)),
                                        Text(
                                          i.catatan.isEmpty ? i.produk.satuan : '${i.produk.satuan} · ${i.catatan}',
                                          style: const TextStyle(fontSize: 11, color: AppColors.grey),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Text(rupiah(i.subtotal), style: const TextStyle(fontSize: 14)),
                                ],
                              ),
                            ),
                          const Divider(height: 20),
                          _baris('Total belanja', rupiah(p.subtotal)),
                          _baris('Ongkos kirim', rupiah(p.ongkir)),
                          _baris('Biaya layanan', rupiah(p.biayaLayanan)),
                          if (p.diskon > 0) _baris('Diskon ${p.voucher ?? ''}', '- ${rupiah(p.diskon)}'),
                          const Divider(height: 20),
                          _baris('Total bayar', rupiah(p.total), tebal: true),
                          const SizedBox(height: 4),
                          Text('Dibayar dengan ${p.metode}', style: const TextStyle(fontSize: 12, color: AppColors.grey)),
                        ],
                      ),
                    ),
                    if (p.indeksStatus >= 3 || p.status == 'Selesai') ...[
                      const SizedBox(height: 10),
                      AppCard(
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: const [
                                  Text('Kurir', style: TextStyle(fontSize: 11, color: AppColors.grey)),
                                  Text('Budi Santoso', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
                                  Text('0812-3456-7890', style: TextStyle(fontSize: 11, color: AppColors.grey)),
                                ],
                              ),
                            ),
                            TombolChat(
                              label: 'Chat',
                              belumDibaca: appState.belumDibaca(p, 'kurir'),
                              onPressed: () {
                                Navigator.of(context).push(
                                  MaterialPageRoute(builder: (_) => ChatScreen(pesanan: p, peran: 'kurir')),
                                );
                              },
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (p.aktif)
                      PrimaryButton(
                        label: 'Lacak pesanan',
                        onPressed: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(builder: (_) => LacakPesananScreen(pesanan: p)),
                          );
                        },
                      )
                    else
                      PrimaryButton(label: 'Beli lagi', onPressed: () => beliLagi(context, p)),
                    const SizedBox(height: 8),
                    OutlineAppButton(
                      label: 'Bantuan',
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(builder: (_) => ChatScreen(pesanan: p, peran: 'bantuan')),
                        );
                      },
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
