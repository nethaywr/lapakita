import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/checkout_data.dart';
import '../data/dummy_data.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';

// Petunjuk pembayaran (m-banking atau e-wallet).
// Untuk dummy, menekan "Cek status pembayaran" dianggap pembayaran berhasil.
class InstruksiBayarScreen extends StatefulWidget {
  final String metode;
  final int total;

  const InstruksiBayarScreen({super.key, required this.metode, required this.total});

  @override
  State<InstruksiBayarScreen> createState() => _InstruksiBayarScreenState();
}

class _InstruksiBayarScreenState extends State<InstruksiBayarScreen> {
  static const String _nomorVA = '8077 0858 5518 0349';
  late int _sisa; // detik (VA 24 jam, e-wallet 15 menit)
  bool _memeriksa = false;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _sisa = metodeVA(widget.metode) ? 24 * 3600 : 15 * 60;
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted || _sisa <= 0) {
        t.cancel();
        return;
      }
      setState(() => _sisa--);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  bool get _habis => _sisa <= 0;

  String get _waktu {
    final jam = _sisa ~/ 3600;
    final menit = ((_sisa % 3600) ~/ 60).toString().padLeft(2, '0');
    final detik = (_sisa % 60).toString().padLeft(2, '0');
    if (jam > 0) return '${jam.toString().padLeft(2, '0')}:$menit:$detik';
    return '$menit:$detik';
  }

  Future<void> _salin() async {
    await Clipboard.setData(const ClipboardData(text: _nomorVA));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Nomor Virtual Account disalin')),
    );
  }

  Future<void> _periksa() async {
    setState(() => _memeriksa = true);
    await Future.delayed(const Duration(seconds: 2));
    if (!mounted) return;
    Navigator.of(context).pop(true);
  }

  Widget _langkah(int no, String teks) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 12,
            backgroundColor: AppColors.green,
            child: Text('$no', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.ink)),
          ),
          const SizedBox(width: 12),
          Expanded(child: Text(teks, style: const TextStyle(fontSize: 14, height: 1.45))),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final va = metodeVA(widget.metode);
    final bank = widget.metode.split(' ').first; // contoh: BCA
    return Scaffold(
      appBar: AppBar(title: const Text('Instruksi pembayaran')),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                AppCard(
                  color: AppColors.redTint,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(_habis ? 'Waktu pembayaran habis' : 'Selesaikan pembayaran dalam', style: const TextStyle(fontSize: 12)),
                      Text(
                        _habis ? 'Kedaluwarsa' : _waktu,
                        style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w700, color: AppColors.red),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Total pembayaran', style: TextStyle(fontSize: 12, color: AppColors.grey)),
                      Text(rupiah(widget.total), style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700)),
                      const Divider(height: 24),
                      Text(
                        va ? 'Nomor Virtual Account ${widget.metode.replaceAll(' Virtual Account', '')}' : 'Metode',
                        style: const TextStyle(fontSize: 12, color: AppColors.grey),
                      ),
                      const SizedBox(height: 2),
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              va ? _nomorVA : widget.metode,
                              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
                            ),
                          ),
                          if (va)
                            TextButton.icon(
                              onPressed: _salin,
                              icon: const Icon(Icons.copy, size: 18, color: AppColors.red),
                              label: const Text('Salin', style: TextStyle(color: AppColors.red)),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        va ? 'Cara bayar lewat m-banking $bank' : 'Cara bayar lewat ${widget.metode}',
                        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 10),
                      if (va) ...[
                        _langkah(1, 'Buka aplikasi m-banking $bank, lalu login'),
                        _langkah(2, 'Pilih menu m-Transfer, lalu Virtual Account'),
                        _langkah(3, 'Masukkan nomor Virtual Account di atas'),
                        _langkah(4, 'Periksa nominal ${rupiah(widget.total)}, lalu konfirmasi dengan PIN'),
                        _langkah(5, 'Selesai. Status pesanan berubah otomatis'),
                      ] else ...[
                        _langkah(1, 'Buka aplikasi ${widget.metode}'),
                        _langkah(2, 'Setujui permintaan pembayaran dari Lapakita'),
                        _langkah(3, 'Periksa nominal ${rupiah(widget.total)}, lalu konfirmasi dengan PIN'),
                        _langkah(4, 'Selesai. Status pesanan berubah otomatis'),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Contoh (dummy): menekan "Cek status pembayaran" dianggap pembayaran sudah berhasil.',
                  style: TextStyle(fontSize: 12, color: AppColors.grey, height: 1.5),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                PrimaryButton(
                  label: _habis ? 'Waktu pembayaran habis' : (_memeriksa ? 'Memeriksa pembayaran...' : 'Cek status pembayaran'),
                  onPressed: (_memeriksa || _habis) ? null : _periksa,
                ),
                const SizedBox(height: 8),
                OutlineAppButton(
                  label: 'Ganti metode pembayaran',
                  onPressed: _memeriksa ? null : () => Navigator.of(context).pop(false),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
