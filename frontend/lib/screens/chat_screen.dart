import 'package:flutter/material.dart';

import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';

// Chat dengan picker ('picker') atau kurir ('kurir'). Balasannya otomatis (dummy).
class ChatScreen extends StatefulWidget {
  final Pesanan pesanan;
  final String peran;

  const ChatScreen({super.key, required this.pesanan, required this.peran});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final _isi = TextEditingController();

  bool get _kurir => widget.peran == 'kurir';
  bool get _bantuan => widget.peran == 'bantuan';
  String get _nama => _kurir ? 'Budi Santoso' : (_bantuan ? 'Lapakita' : 'Rina');
  String get _huruf => _nama.substring(0, 1);
  String get _peranLabel => _kurir
      ? 'Kurir Lapakita'
      : (_bantuan ? 'Tim Bantuan' : 'Picker Lapakita · ${widget.pesanan.pasar}');

  List<String> get _cepat => _kurir
      ? const ['Titip di satpam', 'Sudah sampai?', 'Terima kasih']
      : (_bantuan
          ? const ['Pesanan belum sampai', 'Barang tidak sesuai', 'Terima kasih']
          : const ['Oke, terima kasih', 'Ada kabar stok?', 'Tolong pilih yang segar']);

  @override
  void dispose() {
    final p = widget.pesanan;
    final peran = widget.peran;
    Future.microtask(() => appState.tandaiDibaca(p, peran));
    _isi.dispose();
    super.dispose();
  }

  void _kirim(String teks) {
    if (teks.trim().isEmpty) return;
    appState.kirimChat(widget.pesanan, widget.peran, teks);
    _isi.clear();
  }

  // Tombol jawaban untuk tawaran barang habis (hanya muncul saat simulasi).
  List<Widget> _tawaran(PesanChat m) {
    final t = m.tawaran!;
    if (t.hasil != null) {
      final teks = t.hasil == 'ganti'
          ? 'Kamu memilih: ganti barang'
          : (t.hasil == 'hapus' ? 'Kamu memilih: hapus barang' : 'Kamu memilih: batalkan pesanan');
      return [
        const SizedBox(height: 8),
        Text(teks, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.red)),
      ];
    }
    Widget tombol(String label, String pilihan, {bool utama = false}) {
      final VoidCallback aksi = () => appState.jawabTawaran(widget.pesanan, m, pilihan);
      return Padding(
        padding: const EdgeInsets.only(top: 6),
        child: SizedBox(
          width: double.infinity,
          child: utama
              ? FilledButton(
                  onPressed: aksi,
                  style: FilledButton.styleFrom(backgroundColor: AppColors.red),
                  child: Text(label),
                )
              : OutlinedButton(
                  onPressed: aksi,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.red,
                    side: const BorderSide(color: AppColors.red),
                  ),
                  child: Text(label),
                ),
        ),
      );
    }

    return [
      const SizedBox(height: 6),
      if (t.pengganti != null) tombol('Ganti dengan ${t.pengganti!.nama}', 'ganti', utama: true),
      tombol('Hapus saja', 'hapus', utama: t.pengganti == null),
      tombol('Batalkan pesanan', 'batal'),
    ];
  }

  Widget _gelembung(PesanChat m) {
    final saya = m.dariSaya;
    return Column(
      crossAxisAlignment: saya ? CrossAxisAlignment.end : CrossAxisAlignment.start,
      children: [
        ConstrainedBox(
          constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.75),
          child: Container(
            margin: const EdgeInsets.only(top: 6),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: saya ? AppColors.red : Colors.white,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  m.teks,
                  style: TextStyle(fontSize: 14, height: 1.4, color: saya ? Colors.white : AppColors.ink),
                ),
                if (m.tawaran != null) ..._tawaran(m),
              ],
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(top: 2, bottom: 4),
          child: Text(formatJam(m.waktu), style: const TextStyle(fontSize: 10, color: AppColors.grey)),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: appState,
      builder: (context, _) {
        final p = widget.pesanan;
        final pesan = appState.chatUntuk(p, widget.peran);
        appState.tandaiDibacaDiam(p, widget.peran);
        final bisaKirim = p.aktif;
        return Scaffold(
          appBar: AppBar(
            title: Row(
              children: [
                CircleAvatar(
                  radius: 17,
                  backgroundColor: AppColors.green,
                  child: Text(_huruf, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.ink)),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(_nama, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
                      Text(_peranLabel, style: const TextStyle(fontSize: 11, color: AppColors.grey)),
                    ],
                  ),
                ),
              ],
            ),
            actions: [
              IconButton(
                onPressed: () => tampilkanSegera(context, 'Telepon'),
                icon: const Icon(Icons.phone_outlined, color: AppColors.red),
              ),
            ],
          ),
          body: Column(
            children: [
              Container(
                width: double.infinity,
                color: AppColors.greenTint,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                child: Text('Pesanan ${p.kode} · ${p.status}', style: const TextStyle(fontSize: 11)),
              ),
              Expanded(
                child: ListView.builder(
                  reverse: true,
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                  itemCount: pesan.isEmpty ? 0 : pesan.length + 1,
                  itemBuilder: (context, index) {
                    if (index == pesan.length) {
                      return const Center(
                        child: Padding(
                          padding: EdgeInsets.only(bottom: 8),
                          child: Chip(
                            label: Text('Hari ini', style: TextStyle(fontSize: 11)),
                            visualDensity: VisualDensity.compact,
                          ),
                        ),
                      );
                    }
                    return _gelembung(pesan[pesan.length - 1 - index]);
                  },
                ),
              ),
              if (bisaKirim) ...[
                SizedBox(
                  height: 40,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    children: [
                      for (final c in _cepat)
                        Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: ActionChip(
                            backgroundColor: Colors.white,
                            side: const BorderSide(color: Color(0xFFE3E6DD)),
                            shape: const StadiumBorder(),
                            label: Text(c, style: const TextStyle(fontSize: 12)),
                            onPressed: () => _kirim(c),
                          ),
                        ),
                    ],
                  ),
                ),
                SafeArea(
                  top: false,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(8, 6, 12, 10),
                    child: Row(
                      children: [
                        IconButton(
                          onPressed: () => tampilkanSegera(context, 'Lampiran'),
                          icon: const Icon(Icons.attach_file, color: AppColors.grey),
                        ),
                        Expanded(
                          child: TextField(
                            controller: _isi,
                            onSubmitted: _kirim,
                            textInputAction: TextInputAction.send,
                            decoration: InputDecoration(
                              hintText: 'Tulis pesan...',
                              filled: true,
                              fillColor: Colors.white,
                              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(24),
                                borderSide: BorderSide.none,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        InkWell(
                          customBorder: const CircleBorder(),
                          onTap: () => _kirim(_isi.text),
                          child: Container(
                            width: 42,
                            height: 42,
                            decoration: const BoxDecoration(color: AppColors.red, shape: BoxShape.circle),
                            child: const Icon(Icons.send, size: 18, color: Colors.white),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ] else
                SafeArea(
                  top: false,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text(
                      'Pesanan sudah ${p.status.toLowerCase()}, chat hanya bisa dibaca.',
                      style: const TextStyle(fontSize: 12, color: AppColors.grey),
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
