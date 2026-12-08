import 'package:flutter/material.dart';

import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';

// Tambah alamat baru, atau ubah alamat yang sudah ada.
class FormAlamatScreen extends StatefulWidget {
  final Alamat? alamat;

  const FormAlamatScreen({super.key, this.alamat});

  @override
  State<FormAlamatScreen> createState() => _FormAlamatScreenState();
}

class _FormAlamatScreenState extends State<FormAlamatScreen> {
  static const _label = ['Rumah', 'Kantor', 'Lainnya'];
  late String _pilihLabel = widget.alamat?.label ?? 'Rumah';
  late final TextEditingController _penerima =
      TextEditingController(text: widget.alamat?.penerima ?? appState.nama);
  late final TextEditingController _hp = TextEditingController(
      text: widget.alamat?.hp ?? (appState.telepon.isEmpty ? '' : '0${appState.telepon}'));
  late final TextEditingController _alamat = TextEditingController(text: widget.alamat?.alamat ?? '');
  late final TextEditingController _catatan = TextEditingController(text: widget.alamat?.catatan ?? '');
  late bool _utama = widget.alamat == null ? appState.daftarAlamat.isEmpty : widget.alamat!.id == appState.idUtama;
  String? _errPenerima;
  String? _errHp;
  String? _errAlamat;

  bool get _ubah => widget.alamat != null;

  @override
  void dispose() {
    _penerima.dispose();
    _hp.dispose();
    _alamat.dispose();
    _catatan.dispose();
    super.dispose();
  }

  void _simpan() {
    final hpAngka = _hp.text.replaceAll(RegExp(r'[^0-9]'), '');
    setState(() {
      _errPenerima = _penerima.text.trim().isEmpty ? 'Nama penerima tidak boleh kosong' : null;
      _errHp = (hpAngka.length < 9 || hpAngka.length > 14) ? 'Nomor HP belum benar' : null;
      _errAlamat = _alamat.text.trim().length < 8 ? 'Tulis alamat selengkapnya' : null;
    });
    if (_errPenerima != null || _errHp != null || _errAlamat != null) return;
    if (_ubah) {
      appState.ubahAlamat(
        widget.alamat!,
        label: _pilihLabel,
        penerima: _penerima.text.trim(),
        hp: _hp.text.trim(),
        alamat: _alamat.text.trim(),
        catatan: _catatan.text.trim(),
        utama: _utama,
      );
    } else {
      appState.tambahAlamat(
        label: _pilihLabel,
        penerima: _penerima.text.trim(),
        hp: _hp.text.trim(),
        alamat: _alamat.text.trim(),
        catatan: _catatan.text.trim(),
        utama: _utama,
      );
    }
    Navigator.of(context).pop();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(_ubah ? 'Alamat diperbarui' : 'Alamat ditambahkan')),
    );
  }

  Widget _judul(String t) => Padding(
        padding: const EdgeInsets.only(top: 16, bottom: 6),
        child: Text(t, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
      );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_ubah ? 'Ubah Alamat' : 'Tambah Alamat')),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
              children: [
                _judul('Label alamat'),
                Wrap(
                  spacing: 8,
                  children: [
                    for (final l in _label)
                      ChoiceChip(
                        label: Text(l, style: const TextStyle(fontSize: 12)),
                        selected: _pilihLabel == l,
                        showCheckmark: false,
                        selectedColor: AppColors.green,
                        backgroundColor: Colors.white,
                        shape: const StadiumBorder(),
                        onSelected: (_) => setState(() => _pilihLabel = l),
                      ),
                  ],
                ),
                _judul('Nama penerima'),
                TextField(controller: _penerima, decoration: InputDecoration(hintText: 'Nama penerima', errorText: _errPenerima)),
                _judul('Nomor HP'),
                TextField(
                  controller: _hp,
                  keyboardType: TextInputType.phone,
                  decoration: InputDecoration(hintText: '0812 3456 7890', errorText: _errHp),
                ),
                _judul('Alamat lengkap'),
                TextField(
                  controller: _alamat,
                  maxLines: 3,
                  decoration: InputDecoration(hintText: 'Jalan, nomor, RT/RW, kelurahan, kota', errorText: _errAlamat),
                ),
                _judul('Catatan untuk kurir (opsional)'),
                TextField(controller: _catatan, decoration: const InputDecoration(hintText: 'Contoh: rumah cat putih, pagar hitam')),
                const SizedBox(height: 12),
                Row(
                  children: [
                    const Expanded(child: Text('Jadikan alamat utama', style: TextStyle(fontSize: 14))),
                    Switch(
                      value: _utama,
                      activeThumbColor: Colors.white,
                      activeTrackColor: AppColors.red,
                      onChanged: (_ubah && widget.alamat!.id == appState.idUtama) ? null : (v) => setState(() => _utama = v),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
            child: PrimaryButton(label: 'Simpan alamat', onPressed: _simpan),
          ),
        ],
      ),
    );
  }
}
