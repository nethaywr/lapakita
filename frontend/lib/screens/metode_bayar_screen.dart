import 'package:flutter/material.dart';

import '../data/checkout_data.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';

// Memilih metode pembayaran dalam dua langkah:
// 1) pilih jenis (e-wallet, transfer bank, bayar di tempat),
// 2) setelah jenis dipilih, baru muncul pilihan metodenya.
class MetodeBayarScreen extends StatefulWidget {
  final String? terpilih; // null = belum memilih apa pun

  const MetodeBayarScreen({super.key, this.terpilih});

  @override
  State<MetodeBayarScreen> createState() => _MetodeBayarScreenState();
}

class _MetodeBayarScreenState extends State<MetodeBayarScreen> {
  int? _kelompok; // indeks jenis yang dipilih
  String? _metode;

  static const _ikon = [Icons.account_balance_wallet_outlined, Icons.account_balance_outlined, Icons.payments_outlined];
  static const _sub = [
    'OVO, DANA, ShopeePay, GoPay',
    'BCA, Mandiri, BRI, BNI',
    'Bayar tunai ke kurir',
  ];

  @override
  void initState() {
    super.initState();
    _metode = widget.terpilih;
    if (_metode != null) {
      for (var i = 0; i < kelompokBayar.length; i++) {
        if (kelompokBayar[i].metode.contains(_metode)) _kelompok = i;
      }
    }
  }

  void _pilihJenis(int i) {
    setState(() {
      _kelompok = i;
      if (_metode != null && !kelompokBayar[i].metode.contains(_metode)) _metode = null;
    });
  }

  Widget _kartuJenis(int i) {
    final aktif = _kelompok == i;
    final k = kelompokBayar[i];
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () => _pilihJenis(i),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: aktif ? AppColors.greenTint : Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: aktif ? AppColors.red : AppColors.border, width: 2),
          ),
          child: Row(
            children: [
              Icon(i < _ikon.length ? _ikon[i] : Icons.credit_card, color: aktif ? AppColors.red : AppColors.grey),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(k.judul, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
                    if (i < _sub.length) Text(_sub[i], style: const TextStyle(fontSize: 12, color: AppColors.grey)),
                  ],
                ),
              ),
              Icon(aktif ? Icons.keyboard_arrow_down : Icons.chevron_right, color: AppColors.grey),
            ],
          ),
        ),
      ),
    );
  }

  Widget _baris(String nama) {
    final aktif = _metode == nama;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () => setState(() => _metode = nama),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: aktif ? AppColors.red : AppColors.border, width: 2),
          ),
          child: Row(
            children: [
              CircleAvatar(
                radius: 16,
                backgroundColor: AppColors.green,
                child: Text(
                  nama.substring(0, 1),
                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.ink),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(nama, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
              ),
              RadioDot(selected: aktif),
            ],
          ),
        ),
      ),
    );
  }

  void _gunakan() {
    final m = _metode;
    if (m == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(_kelompok == null ? 'Pilih jenis pembayaran dulu' : 'Pilih metode pembayaran dulu')),
      );
      return;
    }
    Navigator.of(context).pop(m);
  }

  @override
  Widget build(BuildContext context) {
    final kelompok = _kelompok == null ? null : kelompokBayar[_kelompok!];
    return Scaffold(
      appBar: AppBar(title: const Text('Pembayaran')),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                const Padding(
                  padding: EdgeInsets.only(bottom: 8),
                  child: Text('Pilih jenis pembayaran', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
                ),
                for (var i = 0; i < kelompokBayar.length; i++) _kartuJenis(i),
                if (kelompok != null) ...[
                  const SizedBox(height: 14),
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Text(
                      kelompok.metode.length == 1 ? 'Metode' : 'Mau pakai yang mana?',
                      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
                    ),
                  ),
                  for (final m in kelompok.metode) _baris(m),
                ],
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
            child: PrimaryButton(label: 'Gunakan metode ini', onPressed: _gunakan),
          ),
        ],
      ),
    );
  }
}
