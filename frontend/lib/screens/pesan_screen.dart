import 'package:flutter/material.dart';

import '../state/app_state.dart';
import '../theme/app_theme.dart';
import 'chat_screen.dart';

// Daftar percakapan: picker, kurir, dan tim bantuan Lapakita.
class PesanScreen extends StatefulWidget {
  const PesanScreen({super.key});

  @override
  State<PesanScreen> createState() => _PesanScreenState();
}

class _PesanScreenState extends State<PesanScreen> {
  static const _filter = ['Semua', 'Picker', 'Kurir', 'Bantuan'];
  int _pilih = 0;

  Widget _chip(int i) {
    final aktif = _pilih == i;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(_filter[i], style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
        selected: aktif,
        showCheckmark: false,
        selectedColor: AppColors.green,
        backgroundColor: Colors.white,
        shape: const StadiumBorder(),
        onSelected: (_) => setState(() => _pilih = i),
      ),
    );
  }

  Widget _baris(Pesanan p, String peran, String nama, String huruf, String label) {
    final chat = appState.chatUntuk(p, peran);
    final terakhir = chat.isEmpty ? null : chat.last;
    final baru = appState.belumDibaca(p, peran);
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () {
          Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => ChatScreen(pesanan: p, peran: peran)),
          );
        },
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0xFFE3E6DD)),
          ),
          child: Row(
            children: [
              CircleAvatar(
                radius: 22,
                backgroundColor: AppColors.green,
                child: Text(huruf, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: AppColors.ink)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text.rich(
                      TextSpan(
                        children: [
                          TextSpan(text: nama, style: const TextStyle(fontWeight: FontWeight.w700)),
                          TextSpan(text: '  $label', style: const TextStyle(fontSize: 11, color: AppColors.grey)),
                        ],
                      ),
                      style: const TextStyle(fontSize: 14),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      terakhir == null ? 'Belum ada pesan' : terakhir.teks,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 12, color: AppColors.grey),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(terakhir == null ? '' : formatJam(terakhir.waktu), style: const TextStyle(fontSize: 11, color: AppColors.grey)),
                  const SizedBox(height: 4),
                  if (baru > 0)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(color: AppColors.red, borderRadius: BorderRadius.circular(10)),
                      child: Text('$baru', style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w700)),
                    )
                  else
                    const SizedBox(height: 16),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: appState,
      builder: (context, _) {
        final aktif = appState.pesananAktif;
        final target = aktif ?? (appState.pesanan.isNotEmpty ? appState.pesanan.first : null);
        final baris = <Widget>[];
        if (target != null) {
          if (aktif != null && (_pilih == 0 || _pilih == 1)) baris.add(_baris(target, 'picker', 'Rina', 'R', 'Picker'));
          if (aktif != null && (_pilih == 0 || _pilih == 2)) baris.add(_baris(target, 'kurir', 'Budi Santoso', 'B', 'Kurir'));
          if (_pilih == 0 || _pilih == 3) baris.add(_baris(target, 'bantuan', 'Lapakita', 'L', 'Bantuan'));
        }
        return Scaffold(
          appBar: AppBar(title: const Text('Pesan')),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(children: [for (var i = 0; i < _filter.length; i++) _chip(i)]),
              ),
              const SizedBox(height: 12),
              if (baris.isEmpty)
                const Padding(
                  padding: EdgeInsets.only(top: 60),
                  child: Center(
                    child: Text(
                      'Belum ada percakapan.\nBuat pesanan dulu untuk mulai chat.',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 13, color: AppColors.grey, height: 1.5),
                    ),
                  ),
                )
              else
                ...baris,
              const SizedBox(height: 8),
              const Center(
                child: Text(
                  'Chat dengan picker dan kurir tersedia selama pesanan aktif.',
                  style: TextStyle(fontSize: 11, color: AppColors.grey),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
