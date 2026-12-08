import 'package:flutter/material.dart';

import '../data/dummy_data.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';
import '../widgets/produk_widgets.dart';

// Detail satu produk: pilih jumlah, tulis catatan, lalu masukkan ke keranjang.
class DetailProdukScreen extends StatefulWidget {
  final Produk produk;

  const DetailProdukScreen({super.key, required this.produk});

  @override
  State<DetailProdukScreen> createState() => _DetailProdukScreenState();
}

class _DetailProdukScreenState extends State<DetailProdukScreen> {
  late int _jumlah;
  late final TextEditingController _catatan;
  late final bool _sudahDiKeranjang;

  @override
  void initState() {
    super.initState();
    final ada = appState.itemDi(widget.produk);
    _sudahDiKeranjang = ada != null;
    _jumlah = ada?.jumlah ?? 1;
    _catatan = TextEditingController(text: ada?.catatan ?? '');
  }

  @override
  void dispose() {
    _catatan.dispose();
    super.dispose();
  }

  Future<void> _simpan() async {
    final boleh = await siapkanTambah(context, widget.produk);
    if (!boleh || !mounted) return;
    appState.tambah(widget.produk, jumlah: _jumlah, catatan: _catatan.text.trim());
    final pesan = ScaffoldMessenger.of(context);
    Navigator.of(context).pop();
    pesan.showSnackBar(
      SnackBar(
        content: Text('${widget.produk.nama} masuk keranjang'),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.produk;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail Produk'),
        actions: const [CartButton(), SizedBox(width: 4)],
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ImagePlaceholder(
                    height: 210,
                    width: double.infinity,
                    redup: p.habis,
                    gambar: p.gambarDasar,
                  ),
                  const SizedBox(height: 16),
                  Text(p.nama, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 4),
                  Text(
                    'Dari ${p.lapak} · ${p.pasar}',
                    style: const TextStyle(fontSize: 13, color: AppColors.grey),
                  ),
                  const SizedBox(height: 12),
                  Text.rich(
                    TextSpan(
                      text: rupiah(p.harga),
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                        color: AppColors.red,
                      ),
                      children: [
                        TextSpan(
                          text: ' / ${p.satuan}',
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w400,
                            color: AppColors.grey,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(p.deskripsi, style: const TextStyle(fontSize: 14, height: 1.5)),
                  const SizedBox(height: 16),
                  if (p.habis)
                    AppCard(
                      color: AppColors.redTint,
                      child: const Text(
                        'Barang ini sedang habis dan belum bisa dipesan.',
                        style: TextStyle(fontSize: 13, color: AppColors.red),
                      ),
                    )
                  else ...[
                    const Text(
                      'Catatan untuk picker',
                      style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 6),
                    TextField(
                      controller: _catatan,
                      decoration: InputDecoration(
                        hintText: 'Contoh: pilih yang segar',
                        filled: true,
                        fillColor: Colors.white,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(color: AppColors.border),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(color: AppColors.border),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
            child: p.habis
                ? const PrimaryButton(label: 'Barang habis', onPressed: null)
                : Row(
                    children: [
                      SizedBox(
                        width: 130,
                        child: UbahJumlah(
                          jumlah: _jumlah,
                          onChanged: (n) {
                            if (n >= 1) setState(() => _jumlah = n);
                          },
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: PrimaryButton(
                          label: '${_sudahDiKeranjang ? 'Perbarui' : 'Tambah'} · ${rupiah(p.harga * _jumlah)}',
                          onPressed: _simpan,
                        ),
                      ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}
