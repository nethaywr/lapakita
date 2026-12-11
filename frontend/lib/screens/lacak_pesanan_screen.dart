import 'package:flutter/material.dart';

import '../data/checkout_data.dart';
import '../data/dummy_data.dart';
import '../services/api.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';
import '../widgets/pesanan_widgets.dart';
import '../widgets/chat_widgets.dart';
import 'chat_screen.dart';
import 'komplain_screen.dart';
import 'ulasan_screen.dart';
import 'detail_pesanan_screen.dart';

class LacakPesananScreen extends StatelessWidget {
  final Pesanan pesanan;

  const LacakPesananScreen({super.key, required this.pesanan});

  static const List<String> _daftarAlasanBatal = [
    'Salah pilih produk atau jumlah',
    'Salah pilih jadwal pengantaran',
    'Ingin mengubah alamat pengiriman',
    'Ingin mengganti metode pembayaran',
    'Ingin menambah atau menggunakan voucher',
    'Berubah pikiran / tidak jadi belanja',
    'Lainnya',
  ];

  String _judul(String status) {
    switch (status) {
      case 'Pesanan Diterima':
        return 'Pesananmu sudah kami terima';
      case 'Sedang Belanja di Pasar':
        return 'Picker sedang belanja di pasar';
      case 'Sedang Dikemas':
        return 'Pesananmu sedang dikemas';
      case 'Dalam Pengiriman':
        return 'Pesananmu sedang diantar';
      case 'Dibatalkan':
        return 'Pesanan dibatalkan';
      default:
        return 'Pesanan selesai';
    }
  }

  Future<void> _konfirmasiBatal(BuildContext context) async {
    final cod = metodeCOD(pesanan.metode);
    String? alasanTerpilih;
    final ctrlLainnya = TextEditingController();

    final alasanFinal = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            final isLainnya = alasanTerpilih == 'Lainnya';
            final valid = alasanTerpilih != null &&
                (!isLainnya || ctrlLainnya.text.trim().isNotEmpty);

            return Padding(
              padding: EdgeInsets.fromLTRB(
                20,
                16,
                20,
                MediaQuery.of(ctx).viewInsets.bottom + 20,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Container(
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(
                          color: const Color(0xFFD5D9CE),
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Pilih alasan pembatalan',
                      style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      cod
                          ? 'Pesanan ${pesanan.kode} akan langsung dibatalkan.'
                          : 'Dana sebesar ${rupiah(pesanan.total)} akan otomatis dikembalikan ke Saldo Lapakita.',
                      style: const TextStyle(fontSize: 12, color: AppColors.grey, height: 1.4),
                    ),
                    const SizedBox(height: 12),
                    for (final alasan in _daftarAlasanBatal)
                      InkWell(
                        borderRadius: BorderRadius.circular(10),
                        onTap: () => setModalState(() => alasanTerpilih = alasan),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
                          child: Row(
                            children: [
                              Icon(
                                alasanTerpilih == alasan
                                    ? Icons.radio_button_checked
                                    : Icons.radio_button_unchecked,
                                color: alasanTerpilih == alasan ? AppColors.red : AppColors.grey,
                                size: 20,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  alasan,
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: alasanTerpilih == alasan
                                        ? FontWeight.w600
                                        : FontWeight.w400,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    if (isLainnya) ...[
                      const SizedBox(height: 8),
                      TextField(
                        controller: ctrlLainnya,
                        maxLines: 2,
                        onChanged: (_) => setModalState(() {}),
                        decoration: InputDecoration(
                          hintText: 'Tulis alasan pembatalanmu...',
                          filled: true,
                          fillColor: AppColors.background,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide.none,
                          ),
                        ),
                      ),
                    ],
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: OutlineAppButton(
                            label: 'Kembali',
                            onPressed: () => Navigator.of(ctx).pop(null),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: PrimaryButton(
                            label: 'Batalkan pesanan',
                            onPressed: valid
                                ? () {
                                    final hasil = isLainnya
                                        ? ctrlLainnya.text.trim()
                                        : alasanTerpilih!;
                                    Navigator.of(ctx).pop(hasil);
                                  }
                                : null,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );

    ctrlLainnya.dispose();
    if (alasanFinal == null || !context.mounted) return;

    try {
      await appState.batalkanPesanan(pesanan, alasan: alasanFinal);
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            cod
                ? 'Pesanan dibatalkan ($alasanFinal)'
                : 'Pesanan dibatalkan. Dana ${rupiah(pesanan.total)} masuk ke Saldo Lapakita.',
          ),
        ),
      );
    } on ApiGalat catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.pesan)));
      }
    }
  }

  Widget _timeline() {
    final sekarang = pesanan.indeksStatus;
    return AppCard(
      padding: const EdgeInsets.fromLTRB(14, 16, 14, 6),
      child: Column(
        children: [
          for (var i = 0; i < urutanStatus.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: Row(
                children: [
                  Container(
                    width: i == sekarang ? 20 : 16,
                    height: i == sekarang ? 20 : 16,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: i < sekarang
                          ? AppColors.green
                          : (i == sekarang ? AppColors.red : const Color(0xFFC9CEC3)),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Text(
                      urutanStatus[i],
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: i == sekarang ? FontWeight.w700 : FontWeight.w400,
                        color: i > sekarang ? AppColors.grey : AppColors.ink,
                      ),
                    ),
                  ),
                  Text(
                    pesanan.jam[urutanStatus[i]] != null ? formatJam(pesanan.jam[urutanStatus[i]]!) : '',
                    style: const TextStyle(fontSize: 12, color: AppColors.grey),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _kurir(BuildContext context) {
    return AppCard(
      child: Row(
        children: [
          const CircleAvatar(
            radius: 22,
            backgroundColor: AppColors.green,
            child: Text('B', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: AppColors.ink)),
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Budi Santoso', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
                Text('Kurir Lapakita · 0812-3456-7890', style: TextStyle(fontSize: 12, color: AppColors.grey)),
              ],
            ),
          ),
          TombolChat(
            label: 'Chat',
            belumDibaca: appState.belumDibaca(pesanan, 'kurir'),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => ChatScreen(pesanan: pesanan, peran: 'kurir')),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _picker(BuildContext context) {
    return AppCard(
      child: Row(
        children: [
          const CircleAvatar(
            radius: 22,
            backgroundColor: AppColors.green,
            child: Text('R', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: AppColors.ink)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Rina', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
                Text('Picker Lapakita · ${pesanan.pasar}', style: const TextStyle(fontSize: 12, color: AppColors.grey)),
              ],
            ),
          ),
          TombolChat(
            label: 'Chat',
            belumDibaca: appState.belumDibaca(pesanan, 'picker'),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => ChatScreen(pesanan: pesanan, peran: 'picker')),
              );
            },
          ),
        ],
      ),
    );
  }

  void _keBeranda(BuildContext context) {
    appState.pindahTab(0);
    Navigator.of(context).popUntil((rute) => rute.isFirst);
  }

  Widget _headerSelesai() {
    final t = pesanan.jam['Selesai'];
    return Row(
      children: [
        Container(
          width: 52,
          height: 52,
          decoration: const BoxDecoration(color: AppColors.green, shape: BoxShape.circle),
          child: const Icon(Icons.check, size: 30, color: AppColors.ink),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Pesanan selesai', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
              Text(
                t == null ? 'Pesanan sudah diterima' : 'Diterima ${t.day}/${t.month}/${t.year}, ${formatJam(t)}',
                style: const TextStyle(fontSize: 12),
              ),
              Text(
                '${pesanan.kode} · diantar Budi Santoso',
                style: const TextStyle(fontSize: 12, color: AppColors.grey),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _barisHarga(String kiri, String kanan, {bool tebal = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(kiri, style: TextStyle(fontSize: tebal ? 16 : 13, fontWeight: tebal ? FontWeight.w700 : FontWeight.w400)),
          Text(kanan, style: TextStyle(fontSize: tebal ? 16 : 13, fontWeight: tebal ? FontWeight.w700 : FontWeight.w400)),
        ],
      ),
    );
  }

  Widget _ringkasan() {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '✓ Semua barang sesuai pesanan',
            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 6),
          for (final i in pesanan.item) _barisHarga('${i.produk.nama} x${i.jumlah}', rupiah(i.subtotal)),
          const Divider(height: 18),
          _barisHarga('Ongkos kirim', rupiah(pesanan.ongkir)),
          _barisHarga('Biaya layanan', rupiah(pesanan.biayaLayanan)),
          if (pesanan.diskon > 0) _barisHarga('Diskon ${pesanan.voucher ?? ''}', '- ${rupiah(pesanan.diskon)}'),
          const Divider(height: 18),
          _barisHarga('Total bayar', rupiah(pesanan.total), tebal: true),
          Text('Dibayar dengan ${pesanan.metode}', style: const TextStyle(fontSize: 11, color: AppColors.grey)),
        ],
      ),
    );
  }

  Widget _bawahSelesai(BuildContext context) {
    final sisa = pesanan.sisaKomplain;
    final bisaKomplain = sisa != null && sisa > Duration.zero;
    final sudahUlas = pesanan.bintang != null;
    String teksSisa() {
      final j = sisa!.inHours;
      final m = sisa.inMinutes % 60;
      return j > 0 ? '$j jam $m menit' : '$m menit';
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Expanded(
                child: OutlineAppButton(label: 'Ke beranda', onPressed: () => _keBeranda(context)),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: PrimaryButton(
                  label: sudahUlas ? 'Ulasan terkirim' : 'Beri ulasan',
                  onPressed: sudahUlas
                      ? () {}
                      : () {
                          Navigator.of(context).push(
                            MaterialPageRoute(builder: (_) => UlasanScreen(pesanan: pesanan)),
                          );
                        },
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (pesanan.komplain != null)
            Text('Komplain diajukan: ${pesanan.komplain}', style: const TextStyle(fontSize: 12, color: AppColors.grey))
          else if (bisaKomplain)
            TextButton(
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => KomplainScreen(pesanan: pesanan)),
                );
              },
              child: Text(
                'Ada masalah? Ajukan komplain (sisa ${teksSisa()})',
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 12, color: AppColors.red, fontWeight: FontWeight.w600),
              ),
            )
          else
            const Text('Batas waktu komplain sudah lewat.', style: TextStyle(fontSize: 12, color: AppColors.grey)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: appState,
      builder: (context, _) {
        final status = pesanan.status;
        final selesai = status == 'Selesai';
        final batal = status == 'Dibatalkan';
        final idx = pesanan.indeksStatus;
        return Scaffold(
          appBar: AppBar(title: Text(selesai ? 'Pesanan Selesai' : 'Lacak Pesanan')),
          body: Column(
            children: [
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(20),
                  children: [
                    AppCard(
                      color: AppColors.greenTint,
                      child: selesai
                          ? _headerSelesai()
                          : Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${pesanan.kode} · ${pesanan.slotNama}',
                                  style: const TextStyle(fontSize: 12, color: AppColors.grey),
                                ),
                                const SizedBox(height: 2),
                                Text(_judul(status), style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
                                const SizedBox(height: 2),
                                Text(
                                  batal
                                      ? (metodeCOD(pesanan.metode)
                                          ? 'Pesanan ini telah dibatalkan${pesanan.alasanBatal != null ? ' (${pesanan.alasanBatal})' : ''}.'
                                          : 'Pesanan dibatalkan${pesanan.alasanBatal != null ? ' (${pesanan.alasanBatal})' : ''}. Dana pengembalian masuk ke Saldo Lapakita.')
                                      : 'Estimasi tiba ${pesanan.hariKirim.toLowerCase()}, ${pesanan.slotJam}',
                                  style: const TextStyle(fontSize: 13),
                                ),
                              ],
                            ),
                    ),
                    const SizedBox(height: 12),
                    if (!batal) ...[
                      _timeline(),
                      const SizedBox(height: 12),
                    ],
                    if (idx == 1 || idx == 2) ...[
                      _picker(context),
                      const SizedBox(height: 12),
                    ],
                    if (idx >= 3) ...[
                      _kurir(context),
                      const SizedBox(height: 12),
                    ],
                    if (selesai) _ringkasan(),
                    if (batal)
                      Row(
                        children: [
                          Expanded(
                            child: TombolKecil(
                              label: 'Beli lagi',
                              utama: false,
                              onPressed: () => beliLagi(context, pesanan),
                            ),
                          ),
                        ],
                      )
                    else if (!selesai) ...[
                      AppCard(
                        color: AppColors.redTint,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Simulasi (contoh)',
                              style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.red),
                            ),
                            const SizedBox(height: 4),
                            const Text(
                              'Di aplikasi sungguhan, status berubah otomatis dari tim Lapakita. Di sini kamu bisa memajukannya sendiri.',
                              style: TextStyle(fontSize: 12, height: 1.5),
                            ),
                            const SizedBox(height: 10),
                            OutlineAppButton(
                              label: 'Lanjut ke tahap berikutnya',
                              onPressed: () => appState.majukanStatus(pesanan),
                            ),
                            if (idx == 1 && !appState.adaTawaranMenunggu(pesanan)) ...[
                              const SizedBox(height: 8),
                              OutlineAppButton(
                                label: 'Simulasi: barang habis',
                                onPressed: () {
                                  if (!appState.simulasiBarangHabis(pesanan)) return;
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: const Text('Rina mengirim pesan: ada barang yang habis'),
                                      action: SnackBarAction(
                                        label: 'Buka chat',
                                        onPressed: () {
                                          Navigator.of(context).push(
                                            MaterialPageRoute(
                                              builder: (_) => ChatScreen(pesanan: pesanan, peran: 'picker'),
                                            ),
                                          );
                                        },
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ],
                          ],
                        ),
                      ),
                      if (idx == 0) ...[
                        const SizedBox(height: 12),
                        OutlineAppButton(
                          label: 'Batalkan pesanan',
                          onPressed: () => _konfirmasiBatal(context),
                        ),
                      ],
                    ],
                  ],
                ),
              ),
              if (selesai)
                _bawahSelesai(context)
              else
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                  child: PrimaryButton(
                    label: 'Lihat detail pesanan',
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => DetailPesananScreen(pesanan: pesanan)),
                      );
                    },
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}