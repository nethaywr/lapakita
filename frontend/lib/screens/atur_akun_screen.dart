import 'package:flutter/material.dart';

import '../services/api.dart';
import '../state/akun_dummy.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';
import 'akun_screen.dart';
import 'bahasa_screen.dart';
import 'edit_akun_screen.dart';
import 'masuk_screen.dart';
import 'ubah_nomor_screen.dart';

// Pengaturan akun: informasi, preferensi, keamanan, dan keluar.
class AturAkunScreen extends StatelessWidget {
  const AturAkunScreen({super.key});

  void _edit(BuildContext context) {
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => const EditAkunScreen()));
  }

  Widget _kartu(String judul, List<Widget> isi) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(judul, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
          ...isi,
        ],
      ),
    );
  }

  Widget _baris(String kiri, {String? nilai, VoidCallback? onTap, Widget? akhir, bool merah = false, bool garis = true}) {
    return Column(
      children: [
        InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 13),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    kiri,
                    style: TextStyle(fontSize: 14, color: merah ? AppColors.red : AppColors.ink),
                  ),
                ),
                if (nilai != null)
                  Padding(
                    padding: const EdgeInsets.only(right: 4),
                    child: Text(nilai, style: const TextStyle(fontSize: 12, color: AppColors.grey)),
                  ),
                if (akhir != null)
                  akhir
                else if (onTap != null && !merah)
                  const Icon(Icons.chevron_right, size: 20, color: AppColors.grey),
              ],
            ),
          ),
        ),
        if (garis) const Divider(height: 1),
      ],
    );
  }

  void _ubahNomor(BuildContext context) {
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => const UbahNomorScreen()));
  }

  Future<void> _kembaliKeMasuk(BuildContext context, {bool hapus = false}) async {
    final pesan = ScaffoldMessenger.of(context);
    if (hapus) {
      try {
        if (ApiService.sudahMasuk) {
          await ApiService.hapusAkun();
        }
        AkunDummy.hapus(appState.kontak);
        if (appState.telepon.isNotEmpty) AkunDummy.hapus('0${appState.telepon}');
        appState.keluar();
      } catch (e) {
        if (context.mounted) {
          pesan.showSnackBar(
            SnackBar(
              backgroundColor: AppColors.red,
              content: Text('Gagal hapus akun: $e'),
            ),
          );
        }
        return;
      }
    } else {
      appState.keluar();
    }
    if (!context.mounted) return;
    if (hapus) pesan.showSnackBar(const SnackBar(content: Text('Akunmu sudah dihapus permanen')));
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const MasukScreen()),
      (rute) => false,
    );
  }

  Future<void> _konfirmasi(BuildContext context, String judul, String isi, String tombol, {bool hapus = false}) async {
    final ya = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(judul),
        content: Text(isi),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: const Text('Batal')),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(tombol, style: const TextStyle(color: AppColors.red)),
          ),
        ],
      ),
    );
    if (ya == true && context.mounted) await _kembaliKeMasuk(context, hapus: hapus);
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: appState,
      builder: (context, _) {
        return Scaffold(
          appBar: AppBar(title: const Text('Atur Akun')),
          body: Column(
            children: [
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    _kartu('Informasi akun', [
                      _baris('Nama', nilai: appState.nama.isEmpty ? 'Belum diisi' : appState.nama, onTap: () => _edit(context)),
                      _baris('E-mail', nilai: appState.email.isEmpty ? 'Belum diisi' : appState.email, onTap: () => _edit(context)),
                      _baris('Nomor telepon', nilai: formatTelepon(appState.telepon), onTap: () => _ubahNomor(context), garis: false),
                    ]),
                    _kartu('Preferensi', [
                      _baris(
                        'Notifikasi pesanan',
                        akhir: Switch(
                          value: appState.notifikasi,
                          activeThumbColor: Colors.white,
                          activeTrackColor: AppColors.red,
                          onChanged: appState.setNotifikasi,
                        ),
                      ),
                      _baris('Bahasa', nilai: appState.bahasa, onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const BahasaScreen())), garis: false),
                    ]),
                    _kartu('Keamanan', [
                      _baris('Ubah nomor telepon', onTap: () => _ubahNomor(context)),
                      _baris(
                        'Hapus akun',
                        merah: true,
                        onTap: () => _konfirmasi(
                          context,
                          'Hapus akun?',
                          'Akunmu, alamat, dan riwayat pesanan akan dihapus permanen dan tidak bisa dikembalikan. Kamu bisa mendaftar lagi dengan nomor yang sama.',
                          'Hapus',
                          hapus: true,
                        ),
                        garis: false,
                      ),
                    ]),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                child: PrimaryButton(
                  label: 'Keluar',
                  onPressed: () => _konfirmasi(context, 'Keluar dari akun?', 'Kamu bisa masuk lagi kapan saja.', 'Keluar'),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}