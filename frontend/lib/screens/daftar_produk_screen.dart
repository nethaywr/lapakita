import 'package:flutter/material.dart';

import '../data/dummy_data.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/produk_widgets.dart';

// Daftar produk satu kategori, dengan kolom pencarian di dalam kategori itu.
class DaftarProdukScreen extends StatefulWidget {
  final String kategori;

  const DaftarProdukScreen({super.key, required this.kategori});

  @override
  State<DaftarProdukScreen> createState() => _DaftarProdukScreenState();
}

class _DaftarProdukScreenState extends State<DaftarProdukScreen> {
  final TextEditingController _cari = TextEditingController();

  @override
  void dispose() {
    _cari.dispose();
    super.dispose();
  }

  List<Produk> get _daftar {
    final kata = _cari.text.trim().toLowerCase();
    return daftarProduk.where((p) {
      final cocokKategori =
          p.kategori == widget.kategori && p.pasar == appState.pasar.nama;
      final cocokKata = kata.isEmpty || p.nama.toLowerCase().contains(kata);
      return cocokKategori && cocokKata;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final daftar = _daftar;
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.kategori),
        actions: const [CartButton(), SizedBox(width: 4)],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 4),
            child: TextField(
              controller: _cari,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                hintText: 'Cari di ${widget.kategori}',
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
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 0),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                '${daftar.length} produk · ${appState.pasar.nama}',
                style: const TextStyle(fontSize: 12, color: AppColors.grey),
              ),
            ),
          ),
          Expanded(
            child: daftar.isEmpty
                ? const Center(
                    child: Text(
                      'Produk tidak ditemukan',
                      style: TextStyle(color: AppColors.grey),
                    ),
                  )
                : GridProduk(daftar: daftar),
          ),
          const BarKeranjang(),
        ],
      ),
    );
  }
}
