import 'package:flutter/material.dart';

import '../data/checkout_data.dart';
import '../data/dummy_data.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';
import '../widgets/produk_widgets.dart';
import 'checkout_screen.dart';

// Keranjang: hanya menampilkan produk pilihan. Total harga baru muncul di Checkout.
class KeranjangScreen extends StatefulWidget {
  const KeranjangScreen({super.key});

  @override
  State<KeranjangScreen> createState() => _KeranjangScreenState();
}

class _KeranjangScreenState extends State<KeranjangScreen> {
  bool _pilihMode = false;
  final Set<String> _dipilih = {}; // kode produk yang dicentang

  void _keluarMode() {
    setState(() {
      _pilihMode = false;
      _dipilih.clear();
    });
  }

  void _pilihSemua(bool nilai) {
    setState(() {
      _dipilih.clear();
      if (nilai) _dipilih.addAll(appState.keranjang.map((i) => i.produk.kode));
    });
  }

  Future<void> _hapusTerpilih() async {
    final jumlah = _dipilih.length;
    final ya = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus dari keranjang?'),
        content: Text('$jumlah produk akan dihapus dari keranjangmu.'),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: const Text('Batal')),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Hapus', style: TextStyle(color: AppColors.red)),
          ),
        ],
      ),
    );
    if (ya != true || !mounted) return;
    final produk = appState.keranjang
        .where((i) => _dipilih.contains(i.produk.kode))
        .map((i) => i.produk)
        .toList();
    for (final p in produk) {
      appState.ubahJumlah(p, 0);
    }
    _keluarMode();
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$jumlah produk dihapus')));
  }

  Widget _kosong(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const LogoMaskot(tinggi: 110),
            const SizedBox(height: 16),
            const Text(
              'Keranjangmu masih kosong',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            const Text(
              'Yuk, mulai belanja kebutuhan dapur dari pasar terdekat.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 14, color: AppColors.grey, height: 1.5),
            ),
            const SizedBox(height: 20),
            PrimaryButton(
              label: 'Mulai belanja',
              onPressed: () {
                // Kembali ke layar utama, lalu buka tab Beranda.
                Navigator.of(context).popUntil((rute) => rute.isFirst);
                appState.pindahTab(0);
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: appState,
      builder: (context, _) {
        final kosong = appState.keranjang.isEmpty;
        return Scaffold(
          appBar: AppBar(
            title: const Text('Keranjang'),
            actions: [
              if (!kosong)
                TextButton(
                  onPressed: () => _pilihMode ? _keluarMode() : setState(() => _pilihMode = true),
                  child: Text(
                    _pilihMode ? 'Selesai' : 'Pilih',
                    style: const TextStyle(color: AppColors.red, fontWeight: FontWeight.w700),
                  ),
                ),
            ],
          ),
          body: kosong
              ? _kosong(context)
              : Column(
                  children: [
                    Expanded(
                      child: ListView(
                        padding: const EdgeInsets.all(20),
                        children: [
                          Text(
                            'Belanja dari ${appState.pasar.nama} · ${appState.jumlahProdukKeranjang} produk',
                            style: const TextStyle(fontSize: 12, color: AppColors.grey),
                          ),
                          const SizedBox(height: 4),
                          if (_pilihMode)
                            Row(
                              children: [
                                Checkbox(
                                  value: _dipilih.length == appState.keranjang.length && _dipilih.isNotEmpty,
                                  activeColor: AppColors.red,
                                  onChanged: (v) => _pilihSemua(v ?? false),
                                ),
                                const Text('Pilih semua', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                              ],
                            )
                          else
                            const SizedBox(height: 8),
                          for (final item in appState.keranjang) ...[
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                if (_pilihMode)
                                  Checkbox(
                                    value: _dipilih.contains(item.produk.kode),
                                    activeColor: AppColors.red,
                                    onChanged: (v) => setState(() {
                                      v == true ? _dipilih.add(item.produk.kode) : _dipilih.remove(item.produk.kode);
                                    }),
                                  ),
                                Expanded(child: _BarisKeranjang(key: ValueKey(item.produk.kode), item: item)),
                              ],
                            ),
                            const SizedBox(height: 12),
                          ],
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                      child: _pilihMode
                          ? PrimaryButton(
                              label: _dipilih.isEmpty ? 'Pilih produk untuk dihapus' : 'Hapus (${_dipilih.length})',
                              onPressed: _dipilih.isEmpty ? null : _hapusTerpilih,
                            )
                          : Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (appState.totalKeranjang < minimumBelanja)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 8),
                              child: AppCard(
                                color: AppColors.redTint,
                                child: Text(
                                  'Belanja minimal ${rupiah(minimumBelanja)} untuk checkout. Tambah ${rupiah(minimumBelanja - appState.totalKeranjang)} lagi.',
                                  style: const TextStyle(fontSize: 12, color: AppColors.red, height: 1.4),
                                ),
                              ),
                            ),
                          TombolBar(
                            kiri: '${appState.jumlahProdukKeranjang} produk',
                            kanan: 'Lanjut ke checkout',
                            onPressed: appState.totalKeranjang < minimumBelanja
                                ? null
                                : () {
                                    Navigator.of(context).push(
                                      MaterialPageRoute(builder: (_) => const CheckoutScreen()),
                                    );
                                  },
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
        );
      },
    );
  }
}

// Satu produk di keranjang. Dibuat StatefulWidget supaya kolom catatan
// tidak hilang isinya saat jumlah diubah.
class _BarisKeranjang extends StatefulWidget {
  final ItemKeranjang item;

  const _BarisKeranjang({super.key, required this.item});

  @override
  State<_BarisKeranjang> createState() => _BarisKeranjangState();
}

class _BarisKeranjangState extends State<_BarisKeranjang> {
  late final TextEditingController _catatan =
      TextEditingController(text: widget.item.catatan);

  @override
  void dispose() {
    _catatan.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.item.produk;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              ImagePlaceholder(height: 56, width: 56, gambar: p.gambarDasar),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(p.nama, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
                    Text(
                      '${p.satuan} · ${p.lapak}',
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
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _catatan,
                  onChanged: (teks) => appState.ubahCatatan(p, teks),
                  style: const TextStyle(fontSize: 13),
                  decoration: InputDecoration(
                    hintText: 'Catatan untuk picker',
                    isDense: true,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: const BorderSide(color: AppColors.border),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: const BorderSide(color: AppColors.border),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              SizedBox(
                width: 116,
                child: UbahJumlah(
                  jumlah: widget.item.jumlah,
                  onChanged: (n) => appState.ubahJumlah(p, n),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
