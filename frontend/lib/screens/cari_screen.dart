import 'package:flutter/material.dart';

import '../data/dummy_data.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';
import 'detail_produk_screen.dart';

// Layar pencarian. Hasil dikelompokkan per pasar.
class CariScreen extends StatefulWidget {
  const CariScreen({super.key});

  @override
  State<CariScreen> createState() => _CariScreenState();
}

class _CariScreenState extends State<CariScreen> {
  final TextEditingController _cari = TextEditingController();

  @override
  void dispose() {
    _cari.dispose();
    super.dispose();
  }

  String get _kata => _cari.text.trim().toLowerCase();

  void _isiDanCari(String kata) {
    setState(() => _cari.text = kata);
    appState.catatCari(kata);
  }

  void _bukaDetail(Produk p) {
    appState.catatCari(_cari.text);
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => DetailProdukScreen(produk: p)),
    );
  }

  Widget _kartuHasil(Produk p) {
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: () => _bukaDetail(p),
      child: Opacity(
        opacity: p.habis ? 0.55 : 1,
        child: Container(
          width: 150,
          margin: const EdgeInsets.only(right: 10),
          child: AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ImagePlaceholder(
                  height: 80,
                  width: double.infinity,
                  redup: p.habis,
                  gambar: p.gambarDasar,
                ),
                const SizedBox(height: 8),
                SizedBox(
                  height: 34,
                  child: Text(
                    p.nama,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                  ),
                ),
                Text(
                  p.habis ? '${p.satuan} · Habis' : p.satuan,
                  style: const TextStyle(fontSize: 12, color: AppColors.grey),
                ),
                const SizedBox(height: 2),
                Text(
                  rupiah(p.harga),
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: AppColors.red,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _bagianPasar(Pasar pasar, List<Produk> hasil) {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.symmetric(vertical: 14),
      margin: const EdgeInsets.only(bottom: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: AppColors.greenTint,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.location_on_outlined, color: AppColors.red),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        pasar.nama,
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                      ),
                      Text(
                        '${pasar.jarak} · ${pasar.jam}',
                        style: const TextStyle(fontSize: 12, color: AppColors.grey),
                      ),
                    ],
                  ),
                ),
                TextButton(
                  onPressed: () {
                    appState.setPasar(pasar);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Pasar belanja diganti ke ${pasar.nama}'),
                        duration: const Duration(seconds: 2),
                      ),
                    );
                  },
                  child: const Text(
                    'Pilih pasar',
                    style: TextStyle(color: AppColors.red, fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 196,
            child: ListView(
              padding: const EdgeInsets.only(left: 20),
              scrollDirection: Axis.horizontal,
              children: [for (final p in hasil) _kartuHasil(p)],
            ),
          ),
        ],
      ),
    );
  }

  Widget _awal() {
    final populer = produkPopuler(appState.pasar.nama);
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        if (appState.riwayatCari.isNotEmpty) ...[
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Pencarian terakhir',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
                ),
              ),
              TextButton(
                onPressed: () => setState(appState.hapusRiwayatCari),
                child: const Text('Hapus', style: TextStyle(color: AppColors.red)),
              ),
            ],
          ),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final kata in appState.riwayatCari)
                ActionChip(
                  label: Text(kata),
                  backgroundColor: Colors.white,
                  onPressed: () => _isiDanCari(kata),
                ),
            ],
          ),
          const SizedBox(height: 20),
        ],
        Text(
          'Populer di ${appState.pasar.nama}',
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 4),
        for (var i = 0; i < populer.length; i++)
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: Text(
              '${i + 1}',
              style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.grey),
            ),
            title: Text(populer[i].nama),
            trailing: const Icon(Icons.chevron_right, color: AppColors.grey),
            onTap: () => _isiDanCari(populer[i].nama),
          ),
      ],
    );
  }

  Widget _hasil() {
    final kata = _kata;
    final bagian = <Widget>[];
    var jumlahPasar = 0;
    for (final pasar in daftarPasar) {
      final hasil = daftarProduk
          .where((p) => p.pasar == pasar.nama && p.nama.toLowerCase().contains(kata))
          .toList();
      if (hasil.isEmpty) continue;
      jumlahPasar++;
      bagian.add(_bagianPasar(pasar, hasil));
    }
    if (bagian.isEmpty) {
      return Center(
        child: Text(
          'Tidak ada produk "${_cari.text.trim()}"',
          style: const TextStyle(color: AppColors.grey),
        ),
      );
    }
    return ListView(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
          child: Text(
            '"${_cari.text.trim()}" tersedia di $jumlahPasar pasar',
            style: const TextStyle(fontSize: 14),
          ),
        ),
        ...bagian,
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: appState,
      builder: (context, _) {
        return Scaffold(
          appBar: AppBar(
            titleSpacing: 0,
            title: TextField(
              controller: _cari,
              autofocus: true,
              textInputAction: TextInputAction.search,
              onChanged: (_) => setState(() {}),
              onSubmitted: (teks) => appState.catatCari(teks),
              decoration: const InputDecoration(
                hintText: 'Cari produk di pasar...',
                border: InputBorder.none,
              ),
            ),
            actions: [
              if (_cari.text.isNotEmpty)
                IconButton(
                  onPressed: () => setState(_cari.clear),
                  icon: const Icon(Icons.close),
                ),
            ],
          ),
          backgroundColor: AppColors.background,
          body: _kata.isEmpty ? _awal() : _hasil(),
        );
      },
    );
  }
}
