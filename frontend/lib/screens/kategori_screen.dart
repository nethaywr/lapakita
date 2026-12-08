import 'package:flutter/material.dart';

import '../data/dummy_data.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';
import '../widgets/produk_widgets.dart';
import 'daftar_produk_screen.dart';

// Menu "Kategori": judul di bar merah (sama seperti Riwayat Pesanan), lalu lima kategori.
class KategoriScreen extends StatelessWidget {
  const KategoriScreen({super.key});

  Widget _kotak(BuildContext context, String nama) {
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => DaftarProdukScreen(kategori: nama)),
        );
      },
      child: AppCard(
        padding: const EdgeInsets.all(10),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ImagePlaceholder(height: 72, width: 72, gambar: gambarKategori(nama)),
            const SizedBox(height: 8),
            Text(
              nama,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
          Container(
          width: double.infinity,
          color: AppColors.red,
          padding: EdgeInsets.fromLTRB(
            20,
            MediaQuery.of(context).padding.top + 20,
            20,
            16,
          ),
          child: Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.center,
            children: [
              const SizedBox(
                width: double.infinity,
                child: Text(
                  'Kategori',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const Positioned(
                right: -12,
                top: -12,
                bottom: -12,
                child: Center(child: CartButton(putih: true)),
              ),
            ],
          ),
        ),
        const Padding(
          padding: EdgeInsets.fromLTRB(20, 16, 20, 10),
          child: Text(
            'Pilihan kategori',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
          ),
        ),
        Expanded(
          child: GridView.count(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
            crossAxisCount: 3,
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            childAspectRatio: 0.8,
            children: [for (final nama in kategoriProduk) _kotak(context, nama)],
          ),
        ),
      ],
    );
  }
}
