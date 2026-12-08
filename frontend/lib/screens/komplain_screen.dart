import 'package:flutter/material.dart';

import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';

// Ajukan komplain (maksimal 2 jam setelah pesanan diterima). Dummy.
class KomplainScreen extends StatefulWidget {
  final Pesanan pesanan;

  const KomplainScreen({super.key, required this.pesanan});

  @override
  State<KomplainScreen> createState() => _KomplainScreenState();
}

class _KomplainScreenState extends State<KomplainScreen> {
  static const _alasan = ['Barang tidak segar', 'Barang kurang atau tidak sesuai', 'Barang rusak'];
  int _pilih = 0;
  final List<bool> _foto = [false, false, false];
  final _isi = TextEditingController();

  @override
  void dispose() {
    _isi.dispose();
    super.dispose();
  }

  void _kirim() {
    final p = widget.pesanan;
    p.komplain = _alasan[_pilih];
    appState.tandaiDibaca(p, 'bantuan'); // memicu layar lain menggambar ulang
    Navigator.of(context).pop();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Komplain terkirim. Tim Lapakita akan menghubungimu')),
    );
  }

  Widget _opsi(int i) {
    final dipilih = _pilih == i;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => setState(() => _pilih = i),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: dipilih ? AppColors.red : const Color(0xFFE3E6DD), width: 1.5),
          ),
          child: Row(
            children: [
              Expanded(child: Text(_alasan[i], style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600))),
              Icon(
                dipilih ? Icons.check_circle : Icons.circle_outlined,
                color: dipilih ? AppColors.red : AppColors.grey,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _slotFoto(int i) {
    return Expanded(
      child: Padding(
        padding: EdgeInsets.only(right: i < 2 ? 10 : 0),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () => setState(() => _foto[i] = !_foto[i]),
          child: Container(
            height: 78,
            decoration: BoxDecoration(
              color: _foto[i] ? AppColors.greenTint : Colors.transparent,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFC9CEC3)),
            ),
            child: Icon(
              _foto[i] ? Icons.image : Icons.add,
              color: _foto[i] ? AppColors.red : AppColors.grey,
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.pesanan;
    return Scaffold(
      appBar: AppBar(title: const Text('Ajukan Komplain')),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                AppCard(
                  color: AppColors.greenTint,
                  child: Text(
                    'Komplain dapat diajukan maksimal 2 jam setelah pesanan diterima.',
                    style: TextStyle(fontSize: 12, height: 1.4),
                  ),
                ),
                const SizedBox(height: 16),
                const Text('Pesanan', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
                const SizedBox(height: 6),
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(p.kode, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
                      Text('${p.tanggal} · ${p.status}', style: const TextStyle(fontSize: 12, color: AppColors.grey)),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                const Text('Alasan komplain', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
                const SizedBox(height: 6),
                for (var i = 0; i < _alasan.length; i++) _opsi(i),
                const SizedBox(height: 8),
                const Text('Deskripsi', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
                const SizedBox(height: 6),
                TextField(
                  controller: _isi,
                  maxLines: 4,
                  decoration: const InputDecoration(hintText: 'Jelaskan masalahnya'),
                ),
                const SizedBox(height: 16),
                const Text('Foto bukti', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
                const SizedBox(height: 6),
                Row(children: [for (var i = 0; i < 3; i++) _slotFoto(i)]),
                const SizedBox(height: 4),
                const Text(
                  'Contoh (dummy): ketuk kotak untuk menandai foto terlampir.',
                  style: TextStyle(fontSize: 11, color: AppColors.grey),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
            child: PrimaryButton(label: 'Kirim komplain', onPressed: _kirim),
          ),
        ],
      ),
    );
  }
}
