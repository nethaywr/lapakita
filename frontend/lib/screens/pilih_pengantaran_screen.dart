import 'package:flutter/material.dart';

import '../data/checkout_data.dart';
import '../data/dummy_data.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';

// Memilih hari dan jam pengantaran.
class PilihPengantaranScreen extends StatefulWidget {
  final int? hari; // null = belum ada pilihan
  final int? slot; // null = belum memilih slot

  const PilihPengantaranScreen({super.key, this.hari, this.slot});

  @override
  State<PilihPengantaranScreen> createState() => _PilihPengantaranScreenState();
}

class _PilihPengantaranScreenState extends State<PilihPengantaranScreen> {
  late int _hari = widget.hari ?? (slotUntuk(0).any((s) => s.tersedia) ? 0 : 1);
  int? _slot; // null = belum memilih

  @override
  void initState() {
    super.initState();
    final awal = widget.slot;
    if (awal != null && slotUntuk(_hari)[awal].tersedia) _slot = awal;
  }

  Widget _tab(int i, String judul, DateTime tanggal) {
    final aktif = _hari == i;
    return Expanded(
      child: InkWell(
        onTap: () {
          setState(() {
            _hari = i;
            // Kalau jam yang dipilih tidak tersedia di hari baru, pilihan dikosongkan.
            final pilih = _slot;
            if (pilih != null && !slotUntuk(i)[pilih].tersedia) _slot = null;
          });
        },
        child: Container(
          height: 64,
          decoration: BoxDecoration(
            color: aktif ? Colors.white : const Color(0xFFEDEEE8),
            border: Border(
              top: BorderSide(color: aktif ? AppColors.green : Colors.transparent, width: 4),
            ),
          ),
          alignment: Alignment.center,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                judul,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: aktif ? FontWeight.w700 : FontWeight.w400,
                ),
              ),
              Text(labelTanggal(tanggal), style: const TextStyle(fontSize: 13)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _kartuSlot(int i, Slot slot) {
    if (!slot.tersedia) {
      return Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: const Color(0xFFEDEEE8),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                slot.jam,
                style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: AppColors.grey),
              ),
            ),
            const Text('Tidak tersedia', style: TextStyle(fontSize: 13, color: AppColors.grey)),
          ],
        ),
      );
    }
    final aktif = _slot == i;
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: () => setState(() => _slot = i),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: aktif ? AppColors.red : Colors.transparent, width: 2),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${slot.nama} · ${slot.jam}',
                    style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                  ),
                  Text(slot.batas, style: const TextStyle(fontSize: 12, color: AppColors.grey)),
                ],
              ),
            ),
            Text(
              rupiah(ongkirUntuk(appState.pasar.jarak)),
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
            ),
            const SizedBox(width: 10),
            RadioDot(selected: aktif),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final sekarang = waktuSekarang();
    final daftar = slotUntuk(_hari);
    return Scaffold(
      appBar: AppBar(title: const Text('Pilih opsi pengantaran')),
      body: Column(
        children: [
          Row(
            children: [
              _tab(0, 'Hari ini', sekarang),
              _tab(1, 'Besok', sekarang.add(const Duration(days: 1))),
            ],
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                const Row(
                  children: [
                    Text('Terjadwal', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
                    SizedBox(width: 8),
                    Icon(Icons.calendar_month_outlined, size: 22),
                  ],
                ),
                const SizedBox(height: 4),
                const Text(
                  'Pilih slot pengantaran',
                  style: TextStyle(fontSize: 13, color: AppColors.grey),
                ),
                const SizedBox(height: 14),
                if (_hari == 0 && !daftar.any((s) => s.tersedia))
                  const Padding(
                    padding: EdgeInsets.only(bottom: 10),
                    child: AppCard(
                      color: AppColors.redTint,
                      child: Text(
                        'Semua slot hari ini sudah ditutup. Pilih besok untuk memesan.',
                        style: TextStyle(fontSize: 13, color: AppColors.red, height: 1.4),
                      ),
                    ),
                  ),
                for (var i = 0; i < daftar.length; i++) ...[
                  _kartuSlot(i, daftar[i]),
                  const SizedBox(height: 10),
                ],
                const Text(
                  'Ongkos kirim Rp 5.000 untuk jarak sampai 2 km, Rp 8.000 untuk 2 sampai 5 km.',
                  style: TextStyle(fontSize: 12, color: AppColors.grey, height: 1.5),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
            child: PrimaryButton(
              label: 'Pilih slot ini',
              onPressed: _slot == null
                  ? null
                  : () => Navigator.of(context).pop(PilihanSlot(_hari, _slot!)),
            ),
          ),
        ],
      ),
    );
  }
}
