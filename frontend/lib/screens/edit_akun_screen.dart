import 'package:flutter/material.dart';

import 'ubah_nomor_screen.dart';

import '../state/app_state.dart';
import '../widgets/common.dart';

// Ubah nama, e-mail, dan nomor telepon.
class EditAkunScreen extends StatefulWidget {
  const EditAkunScreen({super.key});

  @override
  State<EditAkunScreen> createState() => _EditAkunScreenState();
}

class _EditAkunScreenState extends State<EditAkunScreen> {
  late final TextEditingController _nama = TextEditingController(text: appState.nama);
  late final TextEditingController _email = TextEditingController(text: appState.email);
  late final TextEditingController _telepon = TextEditingController(text: appState.telepon);
  String? _errNama;
  String? _errEmail;
  String? _errTelepon;

  @override
  void dispose() {
    _nama.dispose();
    _email.dispose();
    _telepon.dispose();
    super.dispose();
  }

  void _simpan() {
    final nama = _nama.text.trim();
    final email = _email.text.trim();
    final telepon = appState.telepon;
    setState(() {
      _errNama = nama.isEmpty ? 'Nama tidak boleh kosong' : null;
      _errEmail = (email.isNotEmpty && !RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email))
          ? 'Format e-mail belum benar'
          : null;
      _errTelepon = null;
    });
    if (_errNama != null || _errEmail != null || _errTelepon != null) return;
    appState.simpanAkun(nama: nama, email: email, telepon: telepon);
    Navigator.of(context).pop();
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Akun diperbarui')));
  }

  Widget _label(String t) => Padding(
        padding: const EdgeInsets.only(top: 16, bottom: 6),
        child: Text(t, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
      );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Edit Akun')),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
              children: [
                _label('Nama'),
                TextField(
                  controller: _nama,
                  decoration: InputDecoration(hintText: 'Nama kamu', errorText: _errNama),
                ),
                _label('E-mail'),
                TextField(
                  controller: _email,
                  keyboardType: TextInputType.emailAddress,
                  decoration: InputDecoration(hintText: 'Masukkan email kamu', errorText: _errEmail),
                ),
                _label('Nomor Telepon'),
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
                        controller: _telepon,
                        readOnly: true,
                        onTap: () async {
                          await Navigator.of(context).push(
                            MaterialPageRoute(builder: (_) => const UbahNomorScreen()),
                          );
                          if (mounted) _telepon.text = appState.telepon;
                        },
                        decoration: InputDecoration(
                          hintText: '8123456789',
                          errorText: _errTelepon,
                          suffixText: 'Ubah',
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
            child: PrimaryButton(label: 'Perbarui akun', onPressed: _simpan),
          ),
        ],
      ),
    );
  }
}
