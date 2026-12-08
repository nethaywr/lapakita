import 'package:flutter/material.dart';

import '../state/app_state.dart';
import '../theme/app_theme.dart';
import 'alamat_saya_screen.dart';
import 'atur_akun_screen.dart';
import 'atur_pembayaran_screen.dart';
import 'komplain_pesanan_screen.dart';
import 'saldo_screen.dart';
import 'edit_akun_screen.dart';
import 'pusat_bantuan_screen.dart';
import 'teks_hukum_screen.dart';

String formatTelepon(String lokal) => lokal.isEmpty ? 'Belum diisi' : '+62 $lokal';

// Layar tab "Akun".
class AkunScreen extends StatelessWidget {
  const AkunScreen({super.key});

  void _buka(BuildContext context, Widget layar) {
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => layar));
  }

  Widget _baris(IconData ikon, String judul, VoidCallback onTap, {bool garis = true}) {
    return Column(
      children: [
        InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Row(
              children: [
                Icon(ikon, size: 20, color: AppColors.grey),
                const SizedBox(width: 14),
                Expanded(child: Text(judul, style: const TextStyle(fontSize: 14))),
                const Icon(Icons.chevron_right, color: AppColors.grey),
              ],
            ),
          ),
        ),
        if (garis) const Divider(height: 1, indent: 16, endIndent: 16),
      ],
    );
  }

  Widget _seksi(String judul, List<Widget> isi) {
    return Container(
      margin: const EdgeInsets.only(top: 8),
      color: Colors.white,
      width: double.infinity,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 2),
            child: Text(judul, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
          ),
          ...isi,
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: appState,
      builder: (context, _) {
        return ListView(
          padding: EdgeInsets.zero,
          children: [
            Container(
              width: double.infinity,
              color: AppColors.red,
              padding: EdgeInsets.fromLTRB(20, MediaQuery.of(context).padding.top + 20, 20, 16),
              child: const Text(
                'Akun Saya',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w700),
              ),
            ),
            Container(
              color: Colors.white,
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 26,
                        backgroundColor: AppColors.green,
                        child: Text(
                          appState.inisial,
                          style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: AppColors.ink),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              appState.nama.isEmpty ? 'Pengguna Lapakita' : appState.nama,
                              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                            ),
                            Text(
                              formatTelepon(appState.telepon),
                              style: const TextStyle(fontSize: 12, color: AppColors.grey),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: () => _buka(context, const EditAkunScreen()),
                        icon: const Icon(Icons.edit_outlined, size: 18),
                        style: IconButton.styleFrom(backgroundColor: const Color(0xFFEFF1EA)),
                      ),
                    ],
                  ),
                  if (appState.email.isEmpty) ...[
                    const SizedBox(height: 12),
                    InkWell(
                      borderRadius: BorderRadius.circular(10),
                      onTap: () => _buka(context, const EditAkunScreen()),
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(color: AppColors.greenTint, borderRadius: BorderRadius.circular(10)),
                        child: const Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('Dapatkan struk pesanan', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
                                  Text('Lengkapi email kamu sekarang', style: TextStyle(fontSize: 11)),
                                ],
                              ),
                            ),
                            Icon(Icons.chevron_right, color: AppColors.grey),
                          ],
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            _seksi('Akun', [
              _baris(Icons.location_on_outlined, 'Alamat Saya', () => _buka(context, const AlamatSayaScreen())),
              _baris(Icons.settings_outlined, 'Atur Akun', () => _buka(context, const AturAkunScreen()), garis: false),
            ]),
            _seksi('Pembayaran', [
              _baris(Icons.account_balance_wallet_outlined, 'Saldo Pengembalian Dana',
                  () => _buka(context, const SaldoScreen())),
              _baris(Icons.credit_card, 'Atur Pembayaran', () => _buka(context, const AturPembayaranScreen()), garis: false),
            ]),
            _seksi('Bantuan', [
              _baris(Icons.help_outline, 'Pusat Bantuan', () => _buka(context, const PusatBantuanScreen())),
              _baris(Icons.chat_bubble_outline, 'Komplain Pesanan', () => _buka(context, const KomplainPesananScreen())),
              _baris(Icons.shield_outlined, 'Kebijakan Privasi', () => _buka(context, const KebijakanPrivasiScreen())),
              _baris(Icons.description_outlined, 'Syarat dan Ketentuan', () => _buka(context, const SyaratKetentuanScreen()),
                  garis: false),
            ]),
            const SizedBox(height: 24),
          ],
        );
      },
    );
  }
}
