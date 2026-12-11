import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart' show LatLng;

import '../data/dummy_data.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';
import 'main_shell.dart';

// Layar memilih pasar terdekat.
class LokasiScreen extends StatefulWidget {
  // true kalau dibuka dari Beranda hanya untuk mengganti pasar
  final bool gantiSaja;

  const LokasiScreen({super.key, this.gantiSaja = false});

  @override
  State<LokasiScreen> createState() => _LokasiScreenState();
}

class _LokasiScreenState extends State<LokasiScreen> {
  static const String _placeholderAlamat = 'Ketuk peta atau pakai lokasi saya';

  late int _terpilih = daftarPasar.indexWhere((p) => p.nama == appState.pasar.nama);

  final TextEditingController _cari = TextEditingController();

  // ----- Peta nyata (OpenStreetMap) -----
  final MapController _petaController = MapController();
  // Titik awal: sekitar Pasar Wonokromo, Surabaya.
  LatLng _titik = const LatLng(-7.3058, 112.7372);
  String _alamat = _placeholderAlamat;
  bool _memuatAlamat = false;
  int _idAlamat = 0; // supaya hasil lama tidak menimpa hasil yang baru

  @override
  void initState() {
    super.initState();
    if (_terpilih < 0) _terpilih = 0;
  }

  @override
  void dispose() {
    _cari.dispose();
    super.dispose();
  }

  // Ubah alamat pada koordinat menjadi teks lewat layanan Nominatim (gratis).
  Future<String> _cariAlamat(LatLng p) async {
    try {
      final uri = Uri.https('nominatim.openstreetmap.org', '/reverse', {
        'format': 'jsonv2',
        'lat': '${p.latitude}',
        'lon': '${p.longitude}',
        'accept-language': 'id',
      });
      final res = await http.get(uri).timeout(const Duration(seconds: 8));
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        if (data is Map && data['display_name'] is String) {
          return data['display_name'] as String;
        }
      }
    } catch (_) {
      // Abaikan: di bawah ini ada cadangan berupa koordinat.
    }
    return '${p.latitude.toStringAsFixed(5)}, ${p.longitude.toStringAsFixed(5)}';
  }

  // Pindahkan pin ke titik baru, lalu cari alamatnya.
  Future<void> _setTitik(LatLng p, {bool geserPeta = false}) async {
    final id = ++_idAlamat;
    setState(() {
      _titik = p;
      _memuatAlamat = true;
    });
    if (geserPeta) _petaController.move(p, 16);
    final alamat = await _cariAlamat(p);
    if (!mounted || id != _idAlamat) return;
    setState(() {
      _alamat = alamat;
      _memuatAlamat = false;
    });
  }

  void _pesan(String teks) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(teks)));
  }

  // Tombol "Gunakan lokasi saya saat ini": baca GPS lalu pindahkan pin ke sana.
  Future<void> _pakaiLokasiSaya() async {
    try {
      final aktif = await Geolocator.isLocationServiceEnabled();
      if (!aktif) {
        _pesan('Aktifkan GPS di perangkatmu dulu.');
        return;
      }
      var izin = await Geolocator.checkPermission();
      if (izin == LocationPermission.denied) {
        izin = await Geolocator.requestPermission();
      }
      if (izin == LocationPermission.denied ||
          izin == LocationPermission.deniedForever) {
        _pesan('Izin lokasi ditolak. Aktifkan lewat pengaturan perangkat atau browser.');
        return;
      }
      final posisi = await Geolocator.getCurrentPosition();
      if (!mounted) return;
      await _setTitik(LatLng(posisi.latitude, posisi.longitude), geserPeta: true);
    } catch (_) {
      if (mounted) _pesan('Lokasi belum bisa dibaca. Coba lagi sebentar.');
    }
  }

  // Nomor urut pasar (di daftarPasar) yang cocok dengan kata yang diketik.
  List<int> get _cocok {
    final kata = _cari.text.trim().toLowerCase();
    return [
      for (var i = 0; i < daftarPasar.length; i++)
        if (kata.isEmpty || daftarPasar[i].nama.toLowerCase().contains(kata)) i,
    ];
  }

  void _simpanLokasiTerpilih() {
    appState.setPasar(daftarPasar[_terpilih]);
    final alamatBaru = _alamat.trim();
    if (alamatBaru.isNotEmpty && alamatBaru != _placeholderAlamat) {
      final utama = appState.alamatUtama;
      appState.ubahAlamat(
        utama,
        label: utama.label,
        penerima: appState.nama.isNotEmpty ? appState.nama : utama.penerima,
        hp: appState.telepon.isNotEmpty ? '0${appState.telepon}' : utama.hp,
        alamat: alamatBaru,
        catatan: utama.catatan,
        utama: true,
      );
    }
  }

  Widget _peta() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: SizedBox(
        height: 220,
        child: Stack(
          children: [
            FlutterMap(
              mapController: _petaController,
              options: MapOptions(
                initialCenter: _titik,
                initialZoom: 15,
                onTap: (tapPosition, titik) => _setTitik(titik),
              ),
              children: [
                TileLayer(
                  urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                  // Ganti dengan nama paket aplikasimu kalau sudah rilis.
                  userAgentPackageName: 'com.example.lapakita',
                ),
                MarkerLayer(
                  markers: [
                    Marker(
                      point: _titik,
                      width: 44,
                      height: 44,
                      alignment: Alignment.topCenter,
                      child: const Icon(Icons.location_on, size: 44, color: AppColors.red),
                    ),
                  ],
                ),
              ],
            ),
            // Wajib: pengakuan sumber peta.
            Positioned(
              top: 6,
              right: 6,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: const Color(0xCCFFFFFF),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: const Text(
                  '© OpenStreetMap',
                  style: TextStyle(fontSize: 10, color: AppColors.grey),
                ),
              ),
            ),
            Positioned(
              left: 10,
              right: 10,
              bottom: 10,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        _alamat,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                      ),
                    ),
                    if (_memuatAlamat)
                      const Padding(
                        padding: EdgeInsets.only(left: 8),
                        child: SizedBox(
                          width: 14,
                          height: 14,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _kartuPasar(int i) {
    final pasar = daftarPasar[i];
    final aktif = _terpilih == i;
    final bisa = pasar.dalamJangkauan;
    return Opacity(
      opacity: bisa ? 1 : 0.6,
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: bisa ? () => setState(() => _terpilih = i) : null,
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: aktif ? AppColors.red : Colors.transparent,
              width: 2,
            ),
          ),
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
                      style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${pasar.jarak} · ${pasar.jam}',
                      style: const TextStyle(fontSize: 12, color: AppColors.grey),
                    ),
                    const SizedBox(height: 4),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: bisa ? AppColors.green : AppColors.disabled,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        bisa ? 'Dalam jangkauan' : 'Di luar jangkauan (maks. 5 km)',
                        style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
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
    final cocok = _cocok;
    return Scaffold(
      appBar: AppBar(title: const Text('Pilih Lokasi')),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                TextField(
                  controller: _cari,
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    hintText: 'Cari alamat atau nama pasar',
                    prefixIcon: const Icon(Icons.search),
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
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: const BorderSide(color: AppColors.red),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                OutlineAppButton(
                  label: 'Gunakan lokasi saya saat ini',
                  icon: Icons.my_location,
                  onPressed: _pakaiLokasiSaya,
                ),
                const SizedBox(height: 12),
                _peta(),
                const SizedBox(height: 16),
                const Text(
                  'Pasar terdekat dari lokasimu',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 10),
                if (cocok.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 24),
                    child: Center(
                      child: Text(
                        'Pasar tidak ditemukan',
                        style: TextStyle(color: AppColors.grey),
                      ),
                    ),
                  ),
                for (final i in cocok) ...[
                  _kartuPasar(i),
                  const SizedBox(height: 10),
                ],
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
            child: PrimaryButton(
              label: 'Pilih ${daftarPasar[_terpilih].nama}',
              onPressed: () {
                _simpanLokasiTerpilih();
                if (widget.gantiSaja) {
                  Navigator.of(context).pop();
                  return;
                }
                // Pindah ke layar utama dan hapus layar-layar sebelumnya.
                appState.pindahTab(0);
                Navigator.of(context).pushAndRemoveUntil(
                  MaterialPageRoute(builder: (_) => const MainShell()),
                  (route) => false,
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}