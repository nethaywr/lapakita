import 'package:flutter/material.dart';

import '../state/akun_dummy.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';
import 'verifikasi_screen.dart';

// Ganti nomor telepon: isi nomor baru, pilih metode kode, lalu verifikasi.
class UbahNomorScreen extends StatefulWidget {
  const UbahNomorScreen({super.key});

  @override
  State<UbahNomorScreen> createState() => _UbahNomorScreenState();
}

class _UbahNomorScreenState extends State<UbahNomorScreen> {
  final _baru = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _baru.dispose();
    super.dispose();
  }

  String _lokal(String teks) {
    var d = teks.replaceAll(RegExp(r'[^0-9]'), '');
    if (d.startsWith('62')) d = d.substring(2);
    if (d.startsWith('0')) d = d.substring(1);
    return d;
  }

  Future<String?> _pilihMetode() {
    return showModalBottomSheet<String>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Padding(
              padding: EdgeInsets.all(16),
              child: Text('Kirim kode verifikasi lewat', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
            ),
            ListTile(
              leading: const Icon(Icons.chat),
              title: const Text('WhatsApp'),
              onTap: () => Navigator.of(ctx).pop('WhatsApp'),
            ),
            ListTile(
              leading: const Icon(Icons.sms),
              title: const Text('Pesan SMS'),
              onTap: () => Navigator.of(ctx).pop('Pesan SMS'),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  Future<void> _kirim() async {
    final lokal = _lokal(_baru.text);
    String? err;
    if (lokal.length < 8 || lokal.length > 13) {
      err = 'Nomor telepon belum benar';
    } else if (lokal == appState.telepon) {
      err = 'Nomor ini sama dengan nomor kamu sekarang';
    } else if (AkunDummy.sudahTerdaftar('0$lokal')) {
      err = 'Nomor ini sudah dipakai akun lain';
    }
    setState(() => _error = err);
    if (err != null) return;

    final metode = await _pilihMetode();
    if (metode == null || !mounted) return;
    final pesan = ScaffoldMessenger.of(context);
    final lama = appState.kontak.contains('@') ? '0${appState.telepon}' : appState.kontak;
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => VerifikasiScreen(
          nomor: '+62 $lokal',
          metode: metode,
          onTerverifikasi: (ctx) {
            if (lama.replaceAll(RegExp(r'[^0-9]'), '').length > 1) AkunDummy.pindah(lama, '0$lokal');
            appState.ubahNomor(lokal);
            final nav = Navigator.of(ctx);
            nav.pop(); // layar verifikasi
            nav.pop(); // layar ubah nomor
            pesan.showSnackBar(const SnackBar(content: Text('Nomor telepon berhasil diubah')));
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final sekarang = appState.telepon;
    return Scaffold(
      appBar: AppBar(title: const Text('Ubah Nomor Telepon')),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                AppCard(
                  color: AppColors.greenTint,
                  child: Text(
                    sekarang.isEmpty ? 'Belum ada nomor telepon.' : 'Nomor sekarang: +62 $sekarang',
                    style: const TextStyle(fontSize: 13),
                  ),
                ),
                const SizedBox(height: 20),
                const Text('Nomor telepon baru', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
                const SizedBox(height: 6),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      height: 52,
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: const Color(0xFFE3E6DD)),
                      ),
                      child: const Text('+62', style: TextStyle(fontSize: 14)),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextField(
                        controller: _baru,
                        keyboardType: TextInputType.phone,
                        decoration: InputDecoration(hintText: '8123456789', errorText: _error),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                const Text(
                  'Kami akan mengirim kode verifikasi ke nomor baru. Nomor lama tidak bisa dipakai untuk masuk lagi setelah diganti.',
                  style: TextStyle(fontSize: 12, color: AppColors.grey, height: 1.5),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
            child: PrimaryButton(label: 'Kirim kode verifikasi', onPressed: _kirim),
          ),
        ],
      ),
    );
  }
}
