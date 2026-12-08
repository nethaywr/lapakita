import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/app_theme.dart';
import '../widgets/common.dart';

// Layar memasukkan kode OTP 4 angka.
// Beberapa detik setelah layar terbuka, muncul pop-up notifikasi di atas
// seolah-olah kode OTP masuk lewat WhatsApp, SMS, atau email.
// Untuk dummy, kode apa saja dianggap benar.
class VerifikasiScreen extends StatefulWidget {
  final String nomor;
  final String metode; // 'WhatsApp', 'Pesan SMS', atau 'Email'
  // Dijalankan saat tombol Lanjut ditekan setelah kode terisi.
  // Layar yang membuka halaman ini yang menentukan tujuan berikutnya.
  final void Function(BuildContext context) onTerverifikasi;

  const VerifikasiScreen({
    super.key,
    required this.nomor,
    required this.metode,
    required this.onTerverifikasi,
  });

  @override
  State<VerifikasiScreen> createState() => _VerifikasiScreenState();
}

class _VerifikasiScreenState extends State<VerifikasiScreen> {
  static const String _kodeOtp = '5180';

  final List<TextEditingController> _isi =
      List.generate(4, (_) => TextEditingController());
  final List<FocusNode> _fokus = List.generate(4, (_) => FocusNode());
  int _sisaDetik = 26;
  bool _tampilNotif = false;
  Timer? _timer;
  Timer? _timerMuncul;
  Timer? _timerTutup;

  bool get _lengkap => _isi.every((c) => c.text.isNotEmpty);

  // Nama aplikasi, ikon, dan warna pada pop-up sesuai metode yang dipilih.
  String get _namaApp {
    if (widget.metode == 'WhatsApp') return 'WhatsApp';
    if (widget.metode == 'Email') return 'Email';
    return 'Pesan';
  }

  IconData get _ikonApp {
    if (widget.metode == 'WhatsApp') return Icons.chat;
    if (widget.metode == 'Email') return Icons.mail;
    return Icons.sms;
  }

  Color get _warnaApp {
    if (widget.metode == 'WhatsApp') return const Color(0xFF25D366);
    if (widget.metode == 'Email') return AppColors.grey;
    return AppColors.red;
  }

  @override
  void initState() {
    super.initState();
    _mulaiHitungMundur();
    _jadwalkanNotif();
  }

  void _mulaiHitungMundur() {
    _timer?.cancel();
    _sisaDetik = 26;
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted || _sisaDetik <= 0) {
        t.cancel();
        return;
      }
      setState(() => _sisaDetik--);
    });
  }

  // Pop-up muncul setelah 1,5 detik dan hilang sendiri setelah 7 detik.
  void _jadwalkanNotif() {
    _timerMuncul?.cancel();
    _timerTutup?.cancel();
    _timerMuncul = Timer(const Duration(milliseconds: 1500), () {
      if (!mounted) return;
      setState(() => _tampilNotif = true);
      _timerTutup = Timer(const Duration(seconds: 7), _tutupNotif);
    });
  }

  void _tutupNotif() {
    if (!mounted) return;
    setState(() => _tampilNotif = false);
  }

  // Mengetuk pop-up mengisi 4 kotak kode secara otomatis.
  void _isiOtomatis() {
    for (var i = 0; i < 4; i++) {
      _isi[i].text = _kodeOtp[i];
    }
    FocusScope.of(context).unfocus();
    setState(() => _tampilNotif = false);
  }

  void _kirimUlang() {
    for (final c in _isi) {
      c.clear();
    }
    setState(() {});
    _mulaiHitungMundur();
    _jadwalkanNotif();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _timerMuncul?.cancel();
    _timerTutup?.cancel();
    for (final c in _isi) {
      c.dispose();
    }
    for (final f in _fokus) {
      f.dispose();
    }
    super.dispose();
  }

  Widget _kotak(int i) {
    return SizedBox(
      width: 52,
      child: TextField(
        controller: _isi[i],
        focusNode: _fokus[i],
        textAlign: TextAlign.center,
        keyboardType: TextInputType.number,
        maxLength: 1,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w700),
        decoration: const InputDecoration(
          counterText: '',
          enabledBorder: UnderlineInputBorder(
            borderSide: BorderSide(color: Color(0xFFC9CEC3), width: 3),
          ),
          focusedBorder: UnderlineInputBorder(
            borderSide: BorderSide(color: AppColors.red, width: 3),
          ),
        ),
        onChanged: (nilai) {
          if (nilai.isNotEmpty && i < 3) _fokus[i + 1].requestFocus();
          if (nilai.isEmpty && i > 0) _fokus[i - 1].requestFocus();
          setState(() {});
        },
      ),
    );
  }

  // Tampilan pop-up notifikasi di bagian atas layar.
  Widget _notifikasi() {
    return GestureDetector(
      onTap: _isiOtomatis,
      child: Container(
        padding: const EdgeInsets.fromLTRB(12, 12, 4, 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: const [
            BoxShadow(
              color: Color(0x33000000),
              blurRadius: 14,
              offset: Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CircleAvatar(
              radius: 18,
              backgroundColor: _warnaApp,
              child: Icon(_ikonApp, size: 20, color: Colors.white),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '$_namaApp · sekarang',
                    style: const TextStyle(fontSize: 12, color: AppColors.grey),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '$_kodeOtp adalah kode verifikasi Lapakita kamu. Jangan bagikan ke siapa pun.',
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: AppColors.ink,
                      height: 1.35,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Ketuk untuk mengisi kode otomatis',
                    style: TextStyle(fontSize: 11, color: AppColors.red),
                  ),
                ],
              ),
            ),
            IconButton(
              onPressed: _tutupNotif,
              icon: const Icon(Icons.close, size: 18, color: AppColors.grey),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Scaffold(
          appBar: AppBar(title: const Text('Verifikasi')),
          body: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
            child: Column(
              children: [
                const HeroBlob(jenis: 'amplop'),
                const SizedBox(height: 20),
                const Text(
                  'Verifikasi nomor telepon',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 10),
                Text(
                  'Masukkan kode OTP yang dikirim lewat ${widget.metode} ke',
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 15, color: AppColors.grey, height: 1.5),
                ),
                const SizedBox(height: 4),
                Text(
                  widget.nomor,
                  style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    for (var i = 0; i < 4; i++) ...[
                      if (i > 0) const SizedBox(width: 14),
                      _kotak(i),
                    ],
                  ],
                ),
                const SizedBox(height: 28),
                PrimaryButton(
                  label: 'Lanjut',
                  onPressed: _lengkap ? () => widget.onTerverifikasi(context) : null,
                ),
                const SizedBox(height: 16),
                _sisaDetik > 0
                    ? Text.rich(
                        TextSpan(
                          style: const TextStyle(fontSize: 14, color: AppColors.grey),
                          children: [
                            const TextSpan(text: 'Tidak menerima OTP? '),
                            TextSpan(
                              text: 'Coba lagi di $_sisaDetik detik',
                              style: const TextStyle(
                                color: AppColors.red,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      )
                    : TextButton(
                        onPressed: _kirimUlang,
                        child: const Text(
                          'Kirim ulang kode',
                          style: TextStyle(
                            color: AppColors.red,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
              ],
            ),
          ),
        ),
        // Pop-up notifikasi: meluncur turun dari atas layar.
        AnimatedPositioned(
          duration: const Duration(milliseconds: 350),
          curve: Curves.easeOut,
          top: _tampilNotif ? MediaQuery.of(context).padding.top + 8 : -200,
          left: 12,
          right: 12,
          child: Material(
            color: Colors.transparent,
            child: _notifikasi(),
          ),
        ),
      ],
    );
  }
}
