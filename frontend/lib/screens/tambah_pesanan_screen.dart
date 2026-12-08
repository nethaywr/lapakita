import 'package:flutter/material.dart';

import '../data/dummy_data.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';
import '../widgets/produk_widgets.dart';

// Dibuka dari Checkout: cari dan tambah produk lagi tanpa keluar dari checkout.
class TambahPesananScreen extends StatefulWidget {
  const TambahPesananScreen({super.key});

  @override
  State<TambahPesananScreen> createState() => _TambahPesananScreenState();
}

class _TambahPesananScreenState extends State<TambahPesananScreen> {
  final TextEditingController _cari = TextEditingController();
  String _kategori = 'Semua';

  @override
  void dispose() {
    _cari.dispose();
    super.dispose();
  }

  List<Produk> get _daftar {
    final kata = _cari.text.trim().toLowerCase();
    return daftarProduk.where((p) {
      final cocokKategori = _kategori == 'Semua' || p.kategori == _kategori;
      final cocokPasar = p.pasar == appState.pasar.nama;
      final cocokKata = kata.isEmpty || p.nama.toLowerCase().contains(kata);
      return cocokKategori && cocokPasar && cocokKata;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final daftar = _daftar;
    return Scaffold(
      appBar: AppBar(title: const Text('Tambah Pesanan')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
            child: TextField(
              controller: _cari,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                hintText: 'Cari produk di ${appState.pasar.nama}',
                prefixIcon: const Icon(Icons.search, color: AppColors.grey),
                suffixIcon: _cari.text.isEmpty
                    ? null
                    : IconButton(
                        onPressed: () => setState(_cari.clear),
                        icon: const Icon(Icons.close, size: 20),
                      ),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(color: AppColors.border),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(color: AppColors.border),
                ),
              ),
            ),
          ),
          SizedBox(
            height: 40,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              children: [
                for (final k in ['Semua', ...namaKategori])
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(k, style: const TextStyle(fontSize: 12)),
                      selected: _kategori == k,
                      showCheckmark: false,
                      selectedColor: AppColors.green,
                      backgroundColor: Colors.white,
                      shape: const StadiumBorder(),
                      onSelected: (_) => setState(() => _kategori = k),
                    ),
                  ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                '${daftar.length} produk',
                style: const TextStyle(fontSize: 12, color: AppColors.grey),
              ),
            ),
          ),
          Expanded(
            child: daftar.isEmpty
                ? const Center(child: Text('Produk tidak ditemukan', style: TextStyle(color: AppColors.grey)))
                : GridProduk(daftar: daftar),
          ),
          ListenableBuilder(
            listenable: appState,
            builder: (context, _) => Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
              child: PrimaryButton(
                label: 'Selesai · ${appState.jumlahProdukKeranjang} produk di pesanan',
                onPressed: () => Navigator.of(context).pop(),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
