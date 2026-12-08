import 'package:flutter/material.dart';

import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';
import 'form_alamat_screen.dart';

// Daftar alamat. Dengan pilih: true, mengetuk alamat akan memilihnya (dipakai di checkout).
class AlamatSayaScreen extends StatelessWidget {
  final bool pilih;
  final int? terpilihId;

  const AlamatSayaScreen({super.key, this.pilih = false, this.terpilihId});

  void _form(BuildContext context, [Alamat? a]) {
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => FormAlamatScreen(alamat: a)));
  }

  Future<void> _hapus(BuildContext context, Alamat a) async {
    if (appState.daftarAlamat.length <= 1) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Minimal harus ada satu alamat')),
      );
      return;
    }
    final ya = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus alamat?'),
        content: Text('${a.label} · ${a.alamat}'),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: const Text('Batal')),
          TextButton(onPressed: () => Navigator.of(ctx).pop(true), child: const Text('Hapus', style: TextStyle(color: AppColors.red))),
        ],
      ),
    );
    if (ya == true) appState.hapusAlamat(a);
  }

  Widget _aksi(String label, VoidCallback onTap) => TextButton(
        onPressed: onTap,
        style: TextButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 8), minimumSize: const Size(0, 32)),
        child: Text(label, style: const TextStyle(fontSize: 12, color: AppColors.red, fontWeight: FontWeight.w600)),
      );

  Widget _kartu(BuildContext context, Alamat a) {
    final utama = a.id == appState.idUtama;
    final dipilih = pilih && a.id == terpilihId;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: pilih ? () => Navigator.of(context).pop(a) : null,
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: dipilih ? AppColors.red : const Color(0xFFE3E6DD), width: dipilih ? 2 : 1),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                    decoration: BoxDecoration(color: AppColors.greenTint, borderRadius: BorderRadius.circular(10)),
                    child: Text(a.label, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700)),
                  ),
                  if (utama) ...[
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                      decoration: BoxDecoration(color: AppColors.redTint, borderRadius: BorderRadius.circular(10)),
                      child: const Text('Utama', style: TextStyle(fontSize: 11, color: AppColors.red, fontWeight: FontWeight.w700)),
                    ),
                  ],
                  const Spacer(),
                  if (pilih) Icon(dipilih ? Icons.check_circle : Icons.circle_outlined, color: dipilih ? AppColors.red : AppColors.grey),
                ],
              ),
              const SizedBox(height: 8),
              Text('${a.penerima} · ${a.hp}', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
              const SizedBox(height: 2),
              Text(a.alamat, style: const TextStyle(fontSize: 13, height: 1.4)),
              if (a.catatan.isNotEmpty)
                Text('Catatan: ${a.catatan}', style: const TextStyle(fontSize: 12, color: AppColors.grey)),
              if (!pilih) ...[
                const SizedBox(height: 4),
                Row(
                  children: [
                    _aksi('Ubah', () => _form(context, a)),
                    _aksi('Hapus', () => _hapus(context, a)),
                    if (!utama) _aksi('Jadikan utama', () => appState.jadikanUtama(a)),
                  ],
                ),
              ],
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
        return Scaffold(
          appBar: AppBar(title: Text(pilih ? 'Pilih Alamat' : 'Alamat Saya')),
          body: Column(
            children: [
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(20),
                  children: [for (final a in appState.daftarAlamat) _kartu(context, a)],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                child: PrimaryButton(label: 'Tambah alamat baru', onPressed: () => _form(context)),
              ),
            ],
          ),
        );
      },
    );
  }
}
