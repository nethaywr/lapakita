import 'package:flutter/material.dart';

import '../data/dummy_data.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/banner_batch.dart';
import '../widgets/common.dart';
import '../widgets/langkah_carousel.dart';
import '../widgets/produk_widgets.dart';
import 'cari_screen.dart';
import 'daftar_produk_screen.dart';
import 'detail_produk_screen.dart';
import 'lacak_pesanan_screen.dart';
import 'lokasi_screen.dart';

// Layar Beranda. Di awal bersih: tanpa info pelacakan dan tanpa "Beli lagi".
// Setelah pengguna checkout, info pelacakan muncul di bagian bawah.
class BerandaScreen extends StatelessWidget {
  const BerandaScreen({super.key});

  // Ikon dengan angka merah kecil di pojok. Angka kosong = tanpa badge.
  Widget _ikonBadge(BuildContext context, IconData ikon, String angka, String fitur) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        IconButton(
          onPressed: () => tampilkanSegera(context, fitur),
          icon: Icon(ikon, size: 26, color: AppColors.red),
        ),
        if (angka.isNotEmpty)
          Positioned(
            top: 4,
            right: 4,
            child: Container(
              constraints: const BoxConstraints(minWidth: 18),
              height: 18,
              padding: const EdgeInsets.symmetric(horizontal: 4),
              decoration: BoxDecoration(
                color: AppColors.red,
                borderRadius: BorderRadius.circular(9),
                border: Border.all(color: AppColors.background, width: 2),
                boxShadow: const [
                  BoxShadow(color: Color(0x40000000), blurRadius: 12, offset: Offset(0, 4)),
                ],
              ),
              alignment: Alignment.center,
              child: Text(
                angka,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _header(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 8, 4),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Belanja dari',
                  style: TextStyle(fontSize: 12, color: AppColors.grey),
                ),
                const SizedBox(height: 2),
                InkWell(
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const LokasiScreen(gantiSaja: true),
                      ),
                    );
                  },
                  child: Row(
                    children: [
                      const Icon(Icons.location_on_outlined, color: AppColors.red, size: 22),
                      const SizedBox(width: 4),
                      Flexible(
                        child: Text(
                          '${appState.pasar.nama} · ${appState.pasar.jarak}',
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
                        ),
                      ),
                      const Icon(Icons.keyboard_arrow_down, size: 20, color: AppColors.grey),
                    ],
                  ),
                ),
              ],
            ),
          ),
          _ikonBadge(context, Icons.notifications_none, '', 'Notifikasi'),
          const CartButton(),
        ],
      ),
    );
  }

  Widget _kolomCari(BuildContext context) {
    return TextField(
      readOnly: true,
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const CariScreen()),
        );
      },
      decoration: InputDecoration(
        hintText: 'Cari bayam, ayam, bawang...',
        prefixIcon: const Icon(Icons.search, color: AppColors.grey),
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }

  Widget _kategori(BuildContext context) {
    return GridView.count(
      crossAxisCount: 3,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 10,
      crossAxisSpacing: 10,
      childAspectRatio: 1.0,
      children: [
        for (final nama in namaKategori)
          InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: () {
              if (nama == 'Semua Kategori') {
                appState.pindahTab(1);
              } else {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => DaftarProdukScreen(kategori: nama),
                  ),
                );
              }
            },
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (nama == 'Semua Kategori')
                    const SizedBox(
                      height: 52,
                      width: 52,
                      child: Icon(Icons.grid_view, size: 30, color: AppColors.red),
                    )
                  else
                    ImagePlaceholder(
                      height: 52,
                      width: 52,
                      gambar: gambarKategori(nama),
                    ),
                  const SizedBox(height: 6),
                  Text(
                    nama,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }

  Widget _kartuProduk(BuildContext context, Produk p) {
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => DetailProdukScreen(produk: p)),
        );
      },
      child: Container(
        width: 140,
        margin: const EdgeInsets.only(right: 10),
        child: AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ImagePlaceholder(height: 64, width: double.infinity, gambar: p.gambarDasar),
              const SizedBox(height: 8),
              Text(
                p.nama,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
              ),
              Text(
                p.satuan,
                style: const TextStyle(fontSize: 12, color: AppColors.grey),
              ),
              const SizedBox(height: 4),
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
    );
  }

  // Info pelacakan: hanya muncul kalau ada pesanan yang sedang berjalan.
  Widget _stripPesanan(BuildContext context, Pesanan p) {
    return Container(
      margin: const EdgeInsets.fromLTRB(20, 4, 20, 10),
      padding: const EdgeInsets.fromLTRB(14, 10, 10, 10),
      decoration: BoxDecoration(
        color: AppColors.red,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Pesanan ${p.status.toLowerCase()}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  p.kode,
                  style: const TextStyle(color: Colors.white, fontSize: 12),
                ),
              ],
            ),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => LacakPesananScreen(pesanan: p)),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: AppColors.red,
              elevation: 0,
            ),
            child: const Text('Lacak'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Layar ini ikut berubah otomatis kalau data di appState berubah.
    return ListenableBuilder(
      listenable: appState,
      builder: (context, _) {
        final aktif = appState.pesananAktif;
        final pernahPesan = appState.pesanan.isNotEmpty;
        return SafeArea(
          child: Column(
            children: [
              _header(context),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                  children: [
                    _kolomCari(context),
                    const SizedBox(height: 14),
                    const LangkahCarousel(),
                    const SizedBox(height: 14),
                    const BannerBatch(),
                    const SizedBox(height: 16),
                    const Text(
                      'Kategori',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 10),
                    _kategori(context),
                    const SizedBox(height: 16),
                    Text(
                      pernahPesan ? 'Beli lagi' : 'Populer di pasar ini',
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 10),
                    SizedBox(
                      height: 170,
                      child: ListView(
                        scrollDirection: Axis.horizontal,
                        children: [
                          for (final p in (pernahPesan
                              ? appState.produkBeliLagi
                              : produkPopuler(appState.pasar.nama)))
                            _kartuProduk(context, p),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              if (aktif != null) _stripPesanan(context, aktif),
            ],
          ),
        );
      },
    );
  }
}