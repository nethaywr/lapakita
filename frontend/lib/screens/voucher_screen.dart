import 'package:flutter/material.dart';

import '../data/checkout_data.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';

// Memilih atau memasukkan kode voucher.
class VoucherScreen extends StatefulWidget {
  final int subtotal;
  final Voucher? terpilih;

  const VoucherScreen({super.key, required this.subtotal, required this.terpilih});

  @override
  State<VoucherScreen> createState() => _VoucherScreenState();
}

class _VoucherScreenState extends State<VoucherScreen> {
  final TextEditingController _kode = TextEditingController();
  late Voucher? _dipilih = widget.terpilih;
  String? _pesanError;

  bool get _pernahPesan => appState.pesanan.isNotEmpty;

  @override
  void dispose() {
    _kode.dispose();
    super.dispose();
  }

  void _pakaiKode() {
    final teks = _kode.text.trim().toUpperCase();
    Voucher? ketemu;
    for (final v in daftarVoucher) {
      if (v.kode == teks) ketemu = v;
    }
    if (ketemu == null) {
      setState(() => _pesanError = 'Kode voucher tidak ditemukan');
      return;
    }
    final alasan = ketemu.alasanTidakBisa(widget.subtotal, _pernahPesan);
    if (alasan != null) {
      setState(() => _pesanError = alasan);
      return;
    }
    Navigator.of(context).pop(HasilVoucher(ketemu));
  }

  Widget _kartu(Voucher v) {
    final alasan = v.alasanTidakBisa(widget.subtotal, _pernahPesan);
    final bisa = alasan == null;
    final aktif = _dipilih?.kode == v.kode;
    return Opacity(
      opacity: bisa ? 1 : 0.55,
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: bisa ? () => setState(() => _dipilih = aktif ? null : v) : null,
        child: Container(
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: aktif ? AppColors.red : Colors.transparent, width: 2),
          ),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: AppColors.green,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.local_offer_outlined, color: AppColors.ink),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(v.kode, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
                    Text(v.judul, style: const TextStyle(fontSize: 13)),
                    Text(
                      alasan ?? v.syarat,
                      style: TextStyle(
                        fontSize: 12,
                        color: bisa ? AppColors.grey : AppColors.red,
                      ),
                    ),
                  ],
                ),
              ),
              RadioDot(selected: aktif),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Voucher & promo')),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _kode,
                        textCapitalization: TextCapitalization.characters,
                        onChanged: (_) => setState(() => _pesanError = null),
                        decoration: InputDecoration(
                          hintText: 'Masukkan kode voucher',
                          errorText: _pesanError,
                          filled: true,
                          fillColor: Colors.white,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(color: AppColors.border),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    SizedBox(
                      height: 48,
                      child: ElevatedButton(
                        onPressed: _kode.text.trim().isEmpty ? null : _pakaiKode,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.red,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        child: const Text('Pakai'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                const Text(
                  'Voucher untuk kamu',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 10),
                for (final v in daftarVoucher) _kartu(v),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
            child: PrimaryButton(
              label: _dipilih == null ? 'Tanpa voucher' : 'Pakai voucher ${_dipilih!.kode}',
              onPressed: () => Navigator.of(context).pop(HasilVoucher(_dipilih)),
            ),
          ),
        ],
      ),
    );
  }
}
