import 'dart:async';

import 'package:flutter/material.dart';

import '../data/checkout_data.dart';
import '../data/dummy_data.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';
import '../widgets/produk_widgets.dart';
import 'alamat_saya_screen.dart';
import 'bayar_berhasil_screen.dart';
import 'instruksi_bayar_screen.dart';
import 'metode_bayar_screen.dart';
import 'pilih_pengantaran_screen.dart';
import 'tambah_pesanan_screen.dart';
import 'voucher_screen.dart';

// Checkout: ringkasan alamat, jam pengantaran, voucher, dan pembayaran.
// Setiap bagian bisa diketuk untuk membuka layar pilihannya.
class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  Timer? _timerSlot;

  PilihanSlot? _pilihanSlot; // null = belum memilih jam pengantaran
  late String? _metode = appState.metodeUtama; // null = belum memilih
  late Alamat _alamatDipilih = appState.alamatUtama;
  Voucher? _voucher;

  @override
  void initState() {
    super.initState();
    // Pakai jadwal yang dipilih dari Beranda kalau masih tersedia.
    final pilihan = appState.slotPilihan;
    if (pilihan != null && slotUntuk(pilihan.hari)[pilihan.slot].tersedia) {
      _pilihanSlot = pilihan;
    }
    // Cek tiap 15 detik: kalau batch yang dipilih sudah lewat, pindah ke batch berikutnya.
    _timerSlot = Timer.periodic(const Duration(seconds: 15), (_) => _periksaSlot());
  }

  @override
  void dispose() {
    _timerSlot?.cancel();
    super.dispose();
  }

  // Slot berikutnya yang masih tersedia: batch lain hari ini, kalau habis maka besok.
  PilihanSlot _slotBerikutnya(PilihanSlot dari) {
    if (dari.hari == 0) {
      final hariIni = slotUntuk(0);
      for (var i = dari.slot + 1; i < hariIni.length; i++) {
        if (hariIni[i].tersedia) return PilihanSlot(0, i);
      }
    }
    return PilihanSlot(1, slotUntuk(1).indexWhere((s) => s.tersedia));
  }

  // Kalau jadwal yang dipilih sudah ditutup, otomatis pindah dan beri tahu pengguna.
  // Mengembalikan true kalau jadwalnya dipindah.
  bool _periksaSlot() {
    final lamaPilihan = _pilihanSlot;
    final lamaSlot = _slotTerpilih;
    if (!mounted || lamaPilihan == null || lamaSlot == null || lamaSlot.tersedia) return false;
    final baru = _slotBerikutnya(lamaPilihan);
    setState(() => _pilihanSlot = baru);
    final slot = _slotTerpilih!;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${lamaSlot.nama} sudah ditutup. Jadwal dipindah ke $_namaHari, ${slot.nama} (${slot.jam}).'),
        duration: const Duration(seconds: 5),
      ),
    );
    return true;
  }

  String get _nama => _alamatDipilih.penerima;
  // Catatan dan nomor HP bisa diubah khusus untuk pesanan ini.
  String? _catatanKhusus;
  String? _hpKhusus;
  String get _hp => _hpKhusus ?? _alamatDipilih.hp;
  String get _alamat => _alamatDipilih.alamat;
  String get _catatan {
    final c = _catatanKhusus ?? ''; // awalnya kosong, diisi manual per pesanan
    return c.isEmpty ? 'Tambah catatan untuk kurir' : c;
  }

  Future<String?> _ubahTeks(String judul, String awal, String hint, TextInputType jenis) {
    final kontrol = TextEditingController(text: awal);
    return showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(judul),
        content: TextField(
          controller: kontrol,
          autofocus: true,
          keyboardType: jenis,
          decoration: InputDecoration(hintText: hint),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('Batal')),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(kontrol.text.trim()),
            child: const Text('Simpan', style: TextStyle(color: AppColors.red)),
          ),
        ],
      ),
    );
  }

  Future<void> _ubahCatatan() async {
    final hasil = await _ubahTeks(
      'Catatan untuk kurir',
      _catatanKhusus ?? '',
      'Contoh: rumah cat putih, pagar hitam',
      TextInputType.text,
    );
    if (hasil == null || !mounted) return;
    setState(() => _catatanKhusus = hasil);
  }

  Future<void> _ubahHp() async {
    final hasil = await _ubahTeks('Nomor HP penerima', _hp, '0812 3456 7890', TextInputType.phone);
    if (hasil == null || !mounted) return;
    final angka = hasil.replaceAll(RegExp(r'[^0-9]'), '');
    if (angka.length < 9 || angka.length > 14) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Nomor HP belum benar')));
      return;
    }
    setState(() => _hpKhusus = hasil);
  }

  Future<void> _pilihAlamat() async {
    final hasil = await Navigator.of(context).push<Alamat>(
      MaterialPageRoute(builder: (_) => AlamatSayaScreen(pilih: true, terpilihId: _alamatDipilih.id)),
    );
    if (hasil == null || !mounted) return;
    setState(() {
      _alamatDipilih = hasil;
      _catatanKhusus = null;
      _hpKhusus = null;
    });
  }

  int get _subtotal => appState.totalKeranjang;
  int get _ongkir => ongkirUntuk(appState.pasar.jarak);
  int get _diskon => _voucher?.potongan(_subtotal, _ongkir) ?? 0;
  int get _total => _subtotal + _ongkir + biayaLayananTetap - _diskon;
  Slot? get _slotTerpilih {
    final p = _pilihanSlot;
    return p == null ? null : slotUntuk(p.hari)[p.slot];
  }

  String get _namaHari => _pilihanSlot?.hari == 0 ? 'Hari ini' : 'Besok';

  Future<void> _pilihSlot() async {
    final hasil = await Navigator.of(context).push<PilihanSlot>(
      MaterialPageRoute(
        builder: (_) => PilihPengantaranScreen(hari: _pilihanSlot?.hari, slot: _pilihanSlot?.slot),
      ),
    );
    if (hasil == null || !mounted) return;
    setState(() => _pilihanSlot = hasil);
  }

  Future<void> _pilihMetode() async {
    final hasil = await Navigator.of(context).push<String>(
      MaterialPageRoute(builder: (_) => MetodeBayarScreen(terpilih: _metode)),
    );
    if (hasil == null || !mounted) return;
    setState(() => _metode = hasil);
  }

  Future<void> _pilihVoucher() async {
    final hasil = await Navigator.of(context).push<HasilVoucher>(
      MaterialPageRoute(
        builder: (_) => VoucherScreen(subtotal: _subtotal, terpilih: _voucher),
      ),
    );
    if (hasil == null || !mounted) return;
    setState(() => _voucher = hasil.voucher);
  }

  bool _selesai = false; // true setelah pesanan dibuat (keranjang sengaja kosong)

  Future<void> _tambahPesanan() async {
    await Navigator.of(context).push(MaterialPageRoute(builder: (_) => const TambahPesananScreen()));
  }

  Widget _kartuPesanan() {
    final daftar = appState.keranjang;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Pesanan kamu (${daftar.length} produk)',
                  style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                ),
              ),
              TextButton.icon(
                onPressed: _tambahPesanan,
                icon: const Icon(Icons.add, size: 18, color: AppColors.red),
                label: const Text(
                  'Tambah',
                  style: TextStyle(color: AppColors.red, fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
          for (var i = 0; i < daftar.length; i++) ...[
            if (i > 0) const Divider(height: 20),
            Row(
              children: [
                ImagePlaceholder(height: 48, width: 48, gambar: daftar[i].produk.gambarDasar),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(daftar[i].produk.nama, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
                      Text(
                        '${daftar[i].produk.satuan} · ${daftar[i].produk.lapak}',
                        style: const TextStyle(fontSize: 11, color: AppColors.grey),
                      ),
                      Text(
                        '${rupiah(daftar[i].produk.harga)} x ${daftar[i].jumlah} = ${rupiah(daftar[i].produk.harga * daftar[i].jumlah)}',
                        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.red),
                      ),
                      if (daftar[i].catatan.trim().isNotEmpty)
                        Text(
                          'Catatan: ${daftar[i].catatan}',
                          style: const TextStyle(fontSize: 11, color: AppColors.grey),
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                SizedBox(
                  width: 110,
                  child: UbahJumlah(
                    jumlah: daftar[i].jumlah,
                    onChanged: (n) => appState.ubahJumlah(daftar[i].produk, n),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Future<void> _bayar() async {
    if (_subtotal < minimumBelanja) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Belanja minimal ${rupiah(minimumBelanja)}. Tambah produk dulu.')),
      );
      return;
    }
    // Jadwal sudah lewat: pindah otomatis, lalu minta pengguna memeriksa dulu.
    if (_periksaSlot()) return;
    if (_pilihanSlot == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pilih waktu pengantaran dulu')),
      );
      _pilihSlot();
      return;
    }
    final metode = _metode;
    if (metode == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pilih metode pembayaran dulu')),
      );
      _pilihMetode();
      return;
    }
    // Cek ke server dulu (keranjang, minimum belanja, voucher) sebelum pembayaran.
    final masalah = await appState.periksaKeServer(voucher: _voucher?.kode);
    if (!mounted) return;
    if (masalah != null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(masalah)));
      return;
    }
    if (metodeCOD(metode)) {
      _selesaikan();
      return;
    }
    final berhasil = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => InstruksiBayarScreen(metode: metode, total: _total),
      ),
    );
    if (berhasil == true && mounted) _selesaikan();
  }

  bool _memproses = false;

  // Membuat pesanan di server dan membuka layar "Pembayaran berhasil".
  Future<void> _selesaikan() async {
    if (_memproses) return;
    _memproses = true;
    _selesai = true; // supaya layar tidak sempat menampilkan "keranjang kosong"
    final pilihan = _pilihanSlot!;
    try {
      final pesanan = await appState.buatPesananServer(
        alamat: _alamat,
        penerima: _nama,
        hp: _hp,
        hari: pilihan.hari,
        batch: pilihan.slot + 1,
        metode: _metode!,
        voucher: _voucher?.kode,
        catatanKurir: _catatanKhusus ?? '',
      );
      if (!mounted) return;
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => BayarBerhasilScreen(pesanan: pesanan)),
        (rute) => rute.isFirst,
      );
    } catch (e) {
      _selesai = false;
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e')));
      }
    } finally {
      _memproses = false;
    }
  }

  Widget _kartuNav({
    required IconData ikon,
    required String label,
    required String nilai,
    required VoidCallback onTap,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: onTap,
      child: AppCard(
        child: Row(
          children: [
            Icon(ikon, color: AppColors.grey),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: const TextStyle(fontSize: 12, color: AppColors.grey)),
                  const SizedBox(height: 2),
                  Text(nilai, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: AppColors.grey),
          ],
        ),
      ),
    );
  }

  Widget _baris(String kiri, String kanan, {bool tebal = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(kiri, style: TextStyle(fontSize: tebal ? 16 : 14, fontWeight: tebal ? FontWeight.w700 : FontWeight.w400)),
          Text(kanan, style: TextStyle(fontSize: tebal ? 16 : 14, fontWeight: tebal ? FontWeight.w700 : FontWeight.w600)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final slot = _slotTerpilih;
    return ListenableBuilder(
      listenable: appState,
      builder: (context, _) {
        // Semua produk dihapus: kembali ke keranjang.
        if (appState.keranjang.isEmpty && !_selesai) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted && Navigator.of(context).canPop()) Navigator.of(context).pop();
          });
          return const Scaffold(body: SizedBox.shrink());
        }
        return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Checkout'),
            Text(
              appState.pasar.nama,
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w400, color: AppColors.grey),
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      InkWell(
                        onTap: _pilihAlamat,
                        child: Row(
                          children: [
                            const Icon(Icons.location_on_outlined, color: AppColors.grey),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(_nama, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
                                  Text(_alamat, style: const TextStyle(fontSize: 13)),
                                ],
                              ),
                            ),
                            const Text('Ganti', style: TextStyle(fontSize: 12, color: AppColors.red, fontWeight: FontWeight.w600)),
                            const Icon(Icons.chevron_right, color: AppColors.grey),
                          ],
                        ),
                      ),
                      const Divider(height: 22),
                      InkWell(
                        onTap: _ubahCatatan,
                        child: Row(
                          children: [
                            const Icon(Icons.edit_note, color: AppColors.grey),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                _catatan,
                                style: TextStyle(
                                  fontSize: 13,
                                  color: (_catatanKhusus ?? '').isEmpty ? AppColors.grey : AppColors.ink,
                                ),
                              ),
                            ),
                            const Icon(Icons.edit_outlined, size: 16, color: AppColors.grey),
                          ],
                        ),
                      ),
                      const Divider(height: 22),
                      InkWell(
                        onTap: _ubahHp,
                        child: Row(
                          children: [
                            const Icon(Icons.phone_android, color: AppColors.grey),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(_hp, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
                            ),
                            const Icon(Icons.edit_outlined, size: 16, color: AppColors.grey),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                _kartuPesanan(),
                const SizedBox(height: 10),
                _kartuNav(
                  ikon: Icons.schedule,
                  label: 'Waktu pengantaran',
                  nilai: slot == null ? 'Pilih waktu pengantaran' : '$_namaHari, ${slot.jam} (${slot.nama})',
                  onTap: _pilihSlot,
                ),
                const SizedBox(height: 10),
                _kartuNav(
                  ikon: Icons.credit_card,
                  label: 'Pembayaran',
                  nilai: _metode ?? 'Pilih metode pembayaran',
                  onTap: _pilihMetode,
                ),
                const SizedBox(height: 10),
                _kartuNav(
                  ikon: Icons.local_offer_outlined,
                  label: 'Voucher & promo',
                  nilai: _voucher == null
                      ? 'Pilih atau masukkan kode'
                      : '${_voucher!.kode} · hemat ${rupiah(_diskon)}',
                  onTap: _pilihVoucher,
                ),
                const SizedBox(height: 10),
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Rincian pembayaran', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
                      const SizedBox(height: 6),
                      _baris('Total belanja (${appState.jumlahProdukKeranjang} produk)', rupiah(_subtotal)),
                      _baris('Ongkos kirim (${appState.pasar.jarak})', rupiah(_ongkir)),
                      _baris('Biaya layanan', rupiah(biayaLayananTetap)),
                      if (_diskon > 0) _baris('Diskon ${_voucher!.kode}', '- ${rupiah(_diskon)}'),
                      const Divider(height: 20),
                      _baris('Total bayar', rupiah(_total), tebal: true),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
            child: TombolBar(
              kiri: 'Konfirmasi dan bayar',
              kanan: rupiah(_total),
              onPressed: _bayar,
            ),
          ),
        ],
      ),
    );
      },
    );
  }
}
