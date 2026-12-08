import 'package:flutter/material.dart';

import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';

// Beri ulasan untuk pesanan yang sudah selesai (dummy: hanya tersimpan di aplikasi).
class UlasanScreen extends StatefulWidget {
  final Pesanan pesanan;

  const UlasanScreen({super.key, required this.pesanan});

  @override
  State<UlasanScreen> createState() => _UlasanScreenState();
}

class _UlasanScreenState extends State<UlasanScreen> {
  static const _tag = ['Barang segar', 'Kurir ramah', 'Tepat waktu', 'Kemasan rapi'];
  int _bintang = 0;
  final Set<String> _dipilih = {};
  final _isi = TextEditingController();

  @override
  void initState() {
    super.initState();
    _bintang = widget.pesanan.bintang ?? 0;
    _isi.text = widget.pesanan.ulasan;
  }

  @override
  void dispose() {
    _isi.dispose();
    super.dispose();
  }

  void _kirim() {
    if (_bintang == 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pilih jumlah bintang dulu ya')),
      );
      return;
    }
    final p = widget.pesanan;
    p.bintang = _bintang;
    p.ulasan = [..._dipilih, if (_isi.text.trim().isNotEmpty) _isi.text.trim()].join(' · ');
    appState.tandaiDibaca(p, 'picker'); // sekadar memicu layar lain menggambar ulang
    Navigator.of(context).pop();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Terima kasih, ulasanmu terkirim')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.pesanan;
    return Scaffold(
      appBar: AppBar(title: const Text('Beri Ulasan')),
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
                      Text(p.kode, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
                      Text(p.ringkasan, style: const TextStyle(fontSize: 12, color: AppColors.grey)),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                const Center(
                  child: Text('Bagaimana pesananmu?', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
                ),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    for (var i = 1; i <= 5; i++)
                      IconButton(
                        onPressed: () => setState(() => _bintang = i),
                        iconSize: 36,
                        icon: Icon(
                          i <= _bintang ? Icons.star : Icons.star_border,
                          color: AppColors.red,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  alignment: WrapAlignment.center,
                  children: [
                    for (final t in _tag)
                      FilterChip(
                        label: Text(t, style: const TextStyle(fontSize: 12)),
                        selected: _dipilih.contains(t),
                        showCheckmark: false,
                        selectedColor: AppColors.green,
                        backgroundColor: Colors.white,
                        shape: const StadiumBorder(),
                        onSelected: (v) => setState(() {
                          v ? _dipilih.add(t) : _dipilih.remove(t);
                        }),
                      ),
                  ],
                ),
                const SizedBox(height: 20),
                const Text('Ulasan', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
                const SizedBox(height: 6),
                TextField(
                  controller: _isi,
                  maxLines: 4,
                  decoration: const InputDecoration(hintText: 'Ceritakan pengalaman belanjamu'),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
            child: PrimaryButton(label: 'Kirim ulasan', onPressed: _kirim),
          ),
        ],
      ),
    );
  }
}
