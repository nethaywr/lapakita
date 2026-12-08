import 'package:flutter/material.dart';

import '../data/dummy_data.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';
import '../widgets/pesanan_widgets.dart';
import '../widgets/chat_widgets.dart';
import 'chat_screen.dart';
import 'pesan_screen.dart';
import 'ulasan_screen.dart';
import 'detail_pesanan_screen.dart';
import 'lacak_pesanan_screen.dart';

// Layar Riwayat Pesanan. Awalnya kosong, terisi setelah pengguna checkout.
class PesananScreen extends StatefulWidget {
  const PesananScreen({super.key});

  @override
  State<PesananScreen> createState() => _PesananScreenState();
}

class _PesananScreenState extends State<PesananScreen> {
  int _filter = 0; // 0 = Semua, 1 = Berlangsung, 2 = Selesai
  final List<String> _namaFilter = ['Semua', 'Berlangsung', 'Selesai'];

  List<Pesanan> get _tampil {
    final semua = appState.pesanan;
    if (_filter == 1) return semua.where((p) => p.aktif).toList();
    if (_filter == 2) return semua.where((p) => p.status == 'Selesai').toList();
    return semua;
  }

  Widget _tab(int i) {
    final aktif = _filter == i;
    return Expanded(
      child: InkWell(
        onTap: () => setState(() => _filter = i),
        child: Container(
          height: 48,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(
                color: aktif ? AppColors.red : Colors.transparent,
                width: 3,
              ),
            ),
          ),
          child: Text(
            _namaFilter[i],
            style: TextStyle(
              fontSize: 14,
              fontWeight: aktif ? FontWeight.w700 : FontWeight.w600,
              color: aktif ? AppColors.red : AppColors.grey,
            ),
          ),
        ),
      ),
    );
  }

  Widget _kosong() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const LogoMaskot(tinggi: 110),
            const SizedBox(height: 16),
            Text(
              _filter == 0 ? 'Belum ada pesanan' : 'Tidak ada pesanan di sini',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            const Text(
              'Pesananmu akan muncul di sini setelah kamu berbelanja.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 14, color: AppColors.grey, height: 1.5),
            ),
            const SizedBox(height: 20),
            PrimaryButton(
              label: 'Mulai belanja',
              onPressed: () => appState.pindahTab(0),
            ),
          ],
        ),
      ),
    );
  }

  Widget _kartu(BuildContext context, Pesanan p) {
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => DetailPesananScreen(pesanan: p)),
        );
      },
      child: AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('${p.tanggal} · Dikirim ke alamat', style: const TextStyle(fontSize: 12, color: AppColors.grey)),
            const SizedBox(height: 6),
            Row(
              children: [
                Expanded(
                  child: Text(p.kode, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
                ),
                LabelStatus(status: p.status),
              ],
            ),
            const SizedBox(height: 6),
            Text(p.ringkasan, style: const TextStyle(fontSize: 13)),
            const SizedBox(height: 6),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('${p.item.length} produk', style: const TextStyle(fontSize: 12, color: AppColors.grey)),
                Text(rupiah(p.total), style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: p.aktif
                  ? [
                      TombolChat(
                        belumDibaca: appState.belumDibaca(p, p.indeksStatus >= 3 ? 'kurir' : 'picker'),
                        onPressed: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => ChatScreen(
                                pesanan: p,
                                peran: p.indeksStatus >= 3 ? 'kurir' : 'picker',
                              ),
                            ),
                          );
                        },
                      ),
                      const SizedBox(width: 8),
                      TombolKecil(
                        label: 'Lacak Pesanan',
                        onPressed: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(builder: (_) => LacakPesananScreen(pesanan: p)),
                          );
                        },
                      ),
                    ]
                  : [
                      if (p.status == 'Selesai') ...[
                        TombolKecil(
                          label: p.bintang != null ? 'Ulasan terkirim' : 'Beri Ulasan',
                          utama: false,
                          onPressed: () {
                            if (p.bintang != null) return;
                            Navigator.of(context).push(
                              MaterialPageRoute(builder: (_) => UlasanScreen(pesanan: p)),
                            );
                          },
                        ),
                        const SizedBox(width: 8),
                      ],
                      TombolKecil(label: 'Beli Lagi', onPressed: () => beliLagi(context, p)),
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
        final daftar = _tampil;
        return Column(
          children: [
            Container(
              width: double.infinity,
              color: AppColors.red,
              padding: EdgeInsets.fromLTRB(
                20,
                MediaQuery.of(context).padding.top + 20,
                20,
                16,
              ),
              child: Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Riwayat Pesanan',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w700),
                    ),
                  ),
                  InkWell(
                    onTap: () {
                      Navigator.of(context).push(MaterialPageRoute(builder: (_) => const PesanScreen()));
                    },
                    child: const Icon(Icons.chat_bubble_outline, color: Colors.white),
                  ),
                ],
              ),
            ),
            Container(
              color: Colors.white,
              child: Row(children: [for (var i = 0; i < 3; i++) _tab(i)]),
            ),
            Expanded(
              child: daftar.isEmpty
                  ? _kosong()
                  : ListView.separated(
                      padding: const EdgeInsets.all(20),
                      itemCount: daftar.length,
                      separatorBuilder: (context, index) => const SizedBox(height: 12),
                      itemBuilder: (context, i) => _kartu(context, daftar[i]),
                    ),
            ),
          ],
        );
      },
    );
  }
}
