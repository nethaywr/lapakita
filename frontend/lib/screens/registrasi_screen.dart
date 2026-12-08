import 'package:flutter/material.dart';

import '../state/akun_dummy.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';
import 'lokasi_screen.dart';

// Layar "Lengkapi Profil" setelah nomor atau email terverifikasi.
class RegistrasiScreen extends StatefulWidget {
  final String kontak;
  final bool lewatEmail; // true kalau mendaftar dengan email atau Google

  const RegistrasiScreen({
    super.key,
    required this.kontak,
    required this.lewatEmail,
  });

  @override
  State<RegistrasiScreen> createState() => _RegistrasiScreenState();
}

class _RegistrasiScreenState extends State<RegistrasiScreen> {
  final TextEditingController _nama = TextEditingController();
  final TextEditingController _kontakLain = TextEditingController();
  final TextEditingController _referral = TextEditingController();
  bool _setuju = true;

  bool get _siap => _nama.text.trim().isNotEmpty && _setuju;

  @override
  void dispose() {
    _nama.dispose();
    _kontakLain.dispose();
    _referral.dispose();
    super.dispose();
  }

  OutlineInputBorder _garis(Color warna) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide(color: warna, width: 1.5),
    );
  }

  Widget _kolom({
    required String label,
    required TextEditingController controller,
    required String hint,
    String? catatan,
    TextInputType tipe = TextInputType.text,
    bool wajib = false,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(label, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
            if (catatan != null) ...[
              const SizedBox(width: 6),
              Text(catatan, style: const TextStyle(fontSize: 12, color: AppColors.grey)),
            ],
          ],
        ),
        const SizedBox(height: 6),
        TextField(
          controller: controller,
          keyboardType: tipe,
          onChanged: (_) => setState(() {}),
          decoration: InputDecoration(
            hintText: hint,
            filled: true,
            fillColor: Colors.white,
            contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
            border: _garis(AppColors.border),
            enabledBorder: _garis(wajib ? AppColors.green : AppColors.border),
            focusedBorder: _garis(AppColors.red),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Lengkapi Profil')),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Center(child: LogoMaskot(tinggi: 96)),
                  const SizedBox(height: 12),
                  Text(
                    widget.lewatEmail
                        ? 'Email kamu sudah terverifikasi. Tinggal isi data singkat supaya pesanan bisa diantar dengan tepat.'
                        : 'Nomor kamu sudah terverifikasi. Tinggal isi data singkat supaya pesanan bisa diantar dengan tepat.',
                    style: const TextStyle(fontSize: 14, color: AppColors.grey, height: 1.5),
                  ),
                  const SizedBox(height: 16),
                  AppCard(
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                widget.lewatEmail ? 'Email' : 'Nomor HP',
                                style: const TextStyle(fontSize: 12, color: AppColors.grey),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                widget.kontak,
                                style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: AppColors.green,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Text(
                            'Terverifikasi',
                            style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  _kolom(
                    label: 'Nama lengkap',
                    controller: _nama,
                    hint: 'Contoh: Dinda Pratama',
                    wajib: true,
                  ),
                  const SizedBox(height: 14),
                  widget.lewatEmail
                      ? _kolom(
                          label: 'Nomor HP',
                          catatan: '(opsional)',
                          controller: _kontakLain,
                          hint: '0812 3456 7890',
                          tipe: TextInputType.phone,
                        )
                      : _kolom(
                          label: 'Email',
                          catatan: '(opsional)',
                          controller: _kontakLain,
                          hint: 'nama@email.com',
                          tipe: TextInputType.emailAddress,
                        ),
                  const SizedBox(height: 14),
                  _kolom(
                    label: 'Kode referral',
                    catatan: '(opsional)',
                    controller: _referral,
                    hint: 'Masukkan kode dari temanmu',
                  ),
                  const SizedBox(height: 14),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Checkbox(
                        value: _setuju,
                        activeColor: AppColors.red,
                        onChanged: (nilai) => setState(() => _setuju = nilai ?? false),
                      ),
                      const Expanded(
                        child: Padding(
                          padding: EdgeInsets.only(top: 12),
                          child: Text.rich(
                            TextSpan(
                              style: TextStyle(fontSize: 13, height: 1.5),
                              children: [
                                TextSpan(text: 'Saya setuju dengan '),
                                TextSpan(
                                  text: 'Syarat & Ketentuan',
                                  style: TextStyle(
                                    color: AppColors.red,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                TextSpan(text: ' dan '),
                                TextSpan(
                                  text: 'Kebijakan Privasi',
                                  style: TextStyle(
                                    color: AppColors.red,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                TextSpan(text: ' Lapakita.'),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
            child: PrimaryButton(
              label: 'Daftar & mulai belanja',
              onPressed: _siap
                  ? () {
                      AkunDummy.daftar(widget.kontak, _nama.text.trim());
                      appState.setProfil(
                        nama: _nama.text.trim(),
                        kontak: widget.kontak,
                      );
                      Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => const LokasiScreen()),
                      );
                    }
                  : null,
            ),
          ),
        ],
      ),
    );
  }
}
