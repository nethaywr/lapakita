import 'package:flutter/material.dart';

import '../data/dummy_data.dart';
import '../services/api.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';

// Tarik saldo ke e-wallet atau rekening bank.
class TarikSaldoScreen extends StatefulWidget {
  const TarikSaldoScreen({super.key});

  @override
  State<TarikSaldoScreen> createState() => _TarikSaldoScreenState();
}

class _TarikSaldoScreenState extends State<TarikSaldoScreen> {
  static const _ewallet = ['OVO', 'DANA', 'ShopeePay', 'GoPay'];
  static const _bank = ['BCA', 'Mandiri', 'BRI', 'BNI'];

  final _nomor = TextEditingController();
  final _nominal = TextEditingController();
  String? _tujuan;
  bool _sedangKirim = false;

  // Terisi setelah penarikan diajukan.
  bool _berhasil = false;
  int _jumlahTarik = 0;
  String _tujuanAkhir = '';
  String _nomorAkhir = '';

  bool get _bankDipilih => _bank.contains(_tujuan);
  String get _namaPemilik => appState.nama.trim().isEmpty ? 'Pelanggan Lapakita' : appState.nama.trim();
  int get _jumlah => int.tryParse(_nominal.text.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0;

  @override
  void dispose() {
    _nomor.dispose();
    _nominal.dispose();
    super.dispose();
  }

  void _pesan(String teks) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(teks)));
  }

  Future<void> _ajukan() async {
    if (_sedangKirim) return;
    final tujuan = _tujuan;
    final nomor = _nomor.text.replaceAll(RegExp(r'[^0-9]'), '');
    if (tujuan == null) {
      _pesan('Pilih tujuan penarikan dulu');
      return;
    }
    if (nomor.length < 8 || nomor.length > 16) {
      _pesan(_bankDipilih ? 'Nomor rekening belum benar' : 'Nomor e-wallet belum benar');
      return;
    }
    if (_jumlah < minimumTarik) {
      _pesan('Penarikan minimal ${rupiah(minimumTarik)}');
      return;
    }
    if (_jumlah > appState.saldo) {
      _pesan('Saldo tidak cukup');
      return;
    }

    setState(() => _sedangKirim = true);
    try {
      await appState.tarikSaldoServer(jumlah: _jumlah, tujuan: tujuan, nomor: nomor);
      if (!mounted) return;
      setState(() {
        _berhasil = true;
        _jumlahTarik = _jumlah;
        _tujuanAkhir = tujuan;
        _nomorAkhir = nomor;
      });
    } on ApiGalat catch (e) {
      if (mounted) _pesan(e.pesan);
    } catch (_) {
      if (mounted) _pesan('Gagal mengajukan penarikan saldo');
    } finally {
      if (mounted) setState(() => _sedangKirim = false);
    }
  }

  Widget _judul(String teks) {
    return Padding(
      padding: const EdgeInsets.only(top: 16, bottom: 8),
      child: Text(teks, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
    );
  }

  Widget _chipTujuan(String nama) {
    return ChoiceChip(
      label: Text(nama, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
      selected: _tujuan == nama,
      showCheckmark: false,
      selectedColor: AppColors.green,
      backgroundColor: Colors.white,
      shape: const StadiumBorder(),
      onSelected: (_) => setState(() => _tujuan = nama),
    );
  }

  Widget _chipNominal(String label, int nilai) {
    return ActionChip(
      label: Text(label, style: const TextStyle(fontSize: 12)),
      backgroundColor: Colors.white,
      shape: const StadiumBorder(),
      side: const BorderSide(color: Color(0xFFE3E6DD)),
      onPressed: () => setState(() => _nominal.text = '$nilai'),
    );
  }

  Widget _baris(String kiri, String kanan, {bool tebal = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(kiri, style: TextStyle(fontSize: 13, fontWeight: tebal ? FontWeight.w700 : FontWeight.w400)),
          Text(kanan, style: TextStyle(fontSize: 13, fontWeight: tebal ? FontWeight.w700 : FontWeight.w600)),
        ],
      ),
    );
  }

  Widget _formulir() {
    final saldo = appState.saldo;
    final diterima = _jumlah > biayaTarik ? _jumlah - biayaTarik : 0;
    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              AppCard(
                color: AppColors.greenTint,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Saldo tersedia', style: TextStyle(fontSize: 13)),
                    Text(rupiah(saldo), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
                  ],
                ),
              ),
              _judul('E-wallet'),
              Wrap(spacing: 8, runSpacing: 8, children: [for (final n in _ewallet) _chipTujuan(n)]),
              _judul('Transfer bank'),
              Wrap(spacing: 8, runSpacing: 8, children: [for (final n in _bank) _chipTujuan(n)]),
              _judul(_tujuan == null ? 'Nomor tujuan' : (_bankDipilih ? 'Nomor rekening $_tujuan' : 'Nomor $_tujuan')),
              TextField(
                controller: _nomor,
                keyboardType: TextInputType.number,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  hintText: _bankDipilih ? 'Contoh: 1234567890' : 'Contoh: 081234567890',
                ),
              ),
              _judul('Nama pemilik'),
              InputDecorator(
                decoration: const InputDecoration(suffixIcon: Icon(Icons.lock_outline, size: 18)),
                child: Text(_namaPemilik, style: const TextStyle(fontSize: 14)),
              ),
              const Padding(
                padding: EdgeInsets.only(top: 4),
                child: Text(
                  'Rekening atau e-wallet harus atas nama yang sama dengan akunmu.',
                  style: TextStyle(fontSize: 11, color: AppColors.grey),
                ),
              ),
              _judul('Nominal penarikan'),
              TextField(
                controller: _nominal,
                keyboardType: TextInputType.number,
                onChanged: (_) => setState(() {}),
                decoration: const InputDecoration(prefixText: 'Rp ', hintText: '0'),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final n in const [10000, 20000, 50000])
                    if (n <= saldo) _chipNominal(rupiah(n), n),
                  if (saldo >= minimumTarik) _chipNominal('Semua saldo', saldo),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                'Minimal ${rupiah(minimumTarik)}. Biaya penarikan ${rupiah(biayaTarik)}.',
                style: const TextStyle(fontSize: 11, color: AppColors.grey),
              ),
              const SizedBox(height: 16),
              AppCard(
                child: Column(
                  children: [
                    _baris('Nominal penarikan', rupiah(_jumlah)),
                    _baris('Biaya penarikan', '- ${rupiah(_jumlah > 0 ? biayaTarik : 0)}'),
                    const Divider(height: 18),
                    _baris('Dana diterima', rupiah(diterima), tebal: true),
                  ],
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
          child: PrimaryButton(
            label: _sedangKirim ? 'Memproses...' : 'Tarik saldo',
            onPressed: _sedangKirim ? null : _ajukan,
          ),
        ),
      ],
    );
  }

  Widget _sukses() {
    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              const SizedBox(height: 24),
              const Center(child: Icon(Icons.check_circle, size: 72, color: AppColors.green)),
              const SizedBox(height: 12),
              const Center(
                child: Text('Penarikan sedang diproses', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
              ),
              const SizedBox(height: 6),
              const Center(
                child: Text(
                  'Dana masuk maksimal 1 x 24 jam kerja.',
                  style: TextStyle(fontSize: 13, color: AppColors.grey),
                ),
              ),
              const SizedBox(height: 24),
              AppCard(
                child: Column(
                  children: [
                    _baris('Tujuan', '$_tujuanAkhir · $_nomorAkhir'),
                    _baris('Atas nama', _namaPemilik),
                    _baris('Nominal penarikan', rupiah(_jumlahTarik)),
                    _baris('Biaya penarikan', '- ${rupiah(biayaTarik)}'),
                    const Divider(height: 18),
                    _baris('Dana diterima', rupiah(_jumlahTarik - biayaTarik), tebal: true),
                    const SizedBox(height: 4),
                    _baris('Sisa saldo', rupiah(appState.saldo)),
                  ],
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
          child: PrimaryButton(label: 'Selesai', onPressed: () => Navigator.of(context).pop()),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Tarik Saldo')),
      body: _berhasil ? _sukses() : _formulir(),
    );
  }
}