import 'dart:async';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:google_sign_in_platform_interface/google_sign_in_platform_interface.dart';
import 'package:google_sign_in_web/google_sign_in_web.dart' as google_web;

import '../services/api.dart';
import '../state/akun_dummy.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';
import 'lokasi_screen.dart';
import 'main_shell.dart';
import 'verifikasi_screen.dart';

class MasukScreen extends StatefulWidget {
  const MasukScreen({super.key});

  @override
  State<MasukScreen> createState() => _MasukScreenState();
}

class _MasukScreenState extends State<MasukScreen> {
  static const String _googleClientId =
      '802788409208-eic1smbpvhsjp3hq9f6apvlb04pu6iq0.apps.googleusercontent.com';
  static bool _googleSudahInit = false;

  int _tab = 0;
  final TextEditingController _kontakMasuk = TextEditingController();
  final TextEditingController _nama = TextEditingController();
  final TextEditingController _kontakDaftar = TextEditingController();
  bool _setuju = true;
  bool _memuat = false;
  bool _googleSiap = false;
  StreamSubscription<GoogleSignInAuthenticationEvent>? _googleSub;

  @override
  void initState() {
    super.initState();
    _siapkanGoogle();
  }

  Future<void> _siapkanGoogle() async {
    try {
      final signIn = GoogleSignIn.instance;
      if (!_googleSudahInit) {
        await signIn.initialize(
          clientId: kIsWeb ? _googleClientId : null,
          serverClientId: _googleClientId,
        );
        _googleSudahInit = true;
      }
      _googleSub = signIn.authenticationEvents.listen(
        (event) {
          if (event is GoogleSignInAuthenticationEventSignIn) {
            _prosesAkunGoogle(event.user);
          }
        },
        onError: (Object err) {
          if (!mounted) return;
          setState(() => _memuat = false);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Gagal login Google: $err')),
          );
        },
      );
      if (mounted) setState(() => _googleSiap = true);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Inisialisasi Google gagal: $e')),
      );
    }
  }

  bool _kontakValid(String isi) {
    final teks = isi.trim();
    if (teks.contains('@')) {
      return RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(teks);
    }
    final angka = teks.replaceAll(RegExp(r'[\s\-+]'), '');
    return RegExp(r'^\d{9,14}$').hasMatch(angka);
  }

  bool get _bisaMasuk => !_memuat && _kontakValid(_kontakMasuk.text);

  bool get _bisaDaftar =>
      !_memuat && _nama.text.trim().isNotEmpty && _kontakValid(_kontakDaftar.text) && _setuju;

  @override
  void dispose() {
    _googleSub?.cancel();
    _kontakMasuk.dispose();
    _nama.dispose();
    _kontakDaftar.dispose();
    super.dispose();
  }

  Future<JsonMap> _cekTerdaftar(String kontak) async {
    try {
      final res = await ApiService.cekKontak(kontak);
      return {
        'terdaftar': res['terdaftar'] == true,
        'nama': '${res['nama'] ?? ''}',
        'telepon': '${res['telepon'] ?? ''}',
      };
    } catch (_) {
      return {
        'terdaftar': AkunDummy.sudahTerdaftar(kontak),
        'nama': AkunDummy.namaDari(kontak) ?? '',
        'telepon': '',
      };
    }
  }

  Future<String?> _pilihMetode(String kontak) async {
    if (kontak.contains('@')) return 'Email';
    return showModalBottomSheet<String>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) => const _MetodeVerifikasiSheet(),
    );
  }

  void _masukKeBeranda(BuildContext ctx, String kontak, {String namaServer = '', String teleponServer = ''}) {
    final kontakPakai = kontak.contains('@') && teleponServer.isNotEmpty ? '0$teleponServer' : kontak;
    final namaPakai = namaServer.isNotEmpty ? namaServer : (AkunDummy.namaDari(kontak) ?? '');
    appState.setProfil(nama: namaPakai, kontak: kontakPakai);
    appState.pindahTab(0);
    Navigator.of(ctx).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const MainShell()),
      (rute) => false,
    );
  }

  Future<void> _lanjutMasuk() async {
    final kontak = _kontakMasuk.text.trim();
    setState(() => _memuat = true);
    final info = await _cekTerdaftar(kontak);
    if (!mounted) return;
    setState(() => _memuat = false);

    if (info['terdaftar'] != true) {
      await _dialogBelumTerdaftar(kontak);
      return;
    }
    final metode = await _pilihMetode(kontak);
    if (metode == null || !mounted) return;
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => VerifikasiScreen(
          nomor: kontak,
          metode: metode,
          onTerverifikasi: (ctx) => _masukKeBeranda(
            ctx,
            kontak,
            namaServer: '${info['nama'] ?? ''}',
            teleponServer: '${info['telepon'] ?? ''}',
          ),
        ),
      ),
    );
  }

  Future<void> _lanjutDaftar() async {
    final nama = _nama.text.trim();
    final kontak = _kontakDaftar.text.trim();
    setState(() => _memuat = true);
    final info = await _cekTerdaftar(kontak);
    if (!mounted) return;
    setState(() => _memuat = false);

    if (info['terdaftar'] == true) {
      await _dialogSudahTerdaftar(kontak);
      return;
    }
    final metode = await _pilihMetode(kontak);
    if (metode == null || !mounted) return;
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => VerifikasiScreen(
          nomor: kontak,
          metode: metode,
          onTerverifikasi: (ctx) {
            AkunDummy.daftar(kontak, nama);
            appState.setProfil(nama: nama, kontak: kontak);
            Navigator.of(ctx).push(
              MaterialPageRoute(builder: (_) => const LokasiScreen()),
            );
          },
        ),
      ),
    );
  }

  Future<void> _dialogBelumTerdaftar(String kontak) async {
    final daftar = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(kontak.contains('@') ? 'Email belum terdaftar' : 'Nomor belum terdaftar'),
        content: const Text('Yuk daftar dulu supaya bisa mulai belanja di Lapakita.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Batal', style: TextStyle(color: AppColors.grey)),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text(
              'Daftar sekarang',
              style: TextStyle(color: AppColors.red, fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
    if (daftar != true || !mounted) return;
    setState(() {
      _tab = 1;
      _kontakDaftar.text = kontak;
    });
  }

  Future<void> _dialogSudahTerdaftar(String kontak) async {
    final masuk = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(kontak.contains('@') ? 'Email sudah terdaftar' : 'Nomor sudah terdaftar'),
        content: const Text('Akun ini sudah ada. Masuk saja dengan akun tersebut.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Batal', style: TextStyle(color: AppColors.grey)),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text(
              'Masuk',
              style: TextStyle(color: AppColors.red, fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
    if (masuk != true || !mounted) return;
    setState(() {
      _tab = 0;
      _kontakMasuk.text = kontak;
    });
  }

  Future<void> _lanjutGoogleMobile() async {
    try {
      if (GoogleSignIn.instance.supportsAuthenticate()) {
        await GoogleSignIn.instance.authenticate(scopeHint: ['email', 'profile']);
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal login Google: $e')),
      );
    }
  }

  Future<void> _prosesAkunGoogle(GoogleSignInAccount akun) async {
    if (_memuat || !mounted) return;
    setState(() => _memuat = true);
    try {
      final auth = akun.authentication;
      final email = akun.email;
      final nama = akun.displayName ?? '';

      final hasil = await ApiService.masukDenganGoogle(
        idToken: auth.idToken,
        email: email,
        nama: nama,
      );
      final baru = hasil['baru'] == true;
      final pengguna = (hasil['pengguna'] as JsonMap?) ?? {};
      final namaServer = '${pengguna['nama'] ?? nama}';
      final teleponServer = '${pengguna['telepon'] ?? ''}';

      if (!mounted) return;
      setState(() => _memuat = false);

      if (baru) {
        appState.setProfil(
          nama: namaServer,
          kontak: teleponServer.isNotEmpty ? '0$teleponServer' : email,
        );
        Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const LokasiScreen()),
        );
      } else {
        _masukKeBeranda(
          context,
          email,
          namaServer: namaServer,
          teleponServer: teleponServer,
        );
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => _memuat = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal login Google: $e')),
      );
    }
  }

  Widget _tombolGoogle(bool masuk) {
    if (kIsWeb) {
      if (!_googleSiap) {
        return const SizedBox(
          height: 48,
          child: Center(child: CircularProgressIndicator()),
        );
      }
      final plugin = GoogleSignInPlatform.instance as google_web.GoogleSignInPlugin;
      return Center(
        child: plugin.renderButton(
          configuration: google_web.GSIButtonConfiguration(
            theme: google_web.GSIButtonTheme.outline,
            size: google_web.GSIButtonSize.large,
            text: masuk
                ? google_web.GSIButtonText.signinWith
                : google_web.GSIButtonText.signupWith,
            shape: google_web.GSIButtonShape.pill,
          ),
        ),
      );
    }
    return OutlineAppButton(
      label: masuk ? 'Masuk dengan Google' : 'Daftar dengan Google',
      icon: Icons.account_circle_outlined,
      onPressed: _lanjutGoogleMobile,
    );
  }

  OutlineInputBorder _garis(Color warna) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: BorderSide(color: warna),
    );
  }

  Widget _tabItem(int i, String label) {
    final aktif = _tab == i;
    return Expanded(
      child: InkWell(
        onTap: () => setState(() => _tab = i),
        child: Container(
          height: 44,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(
                color: aktif ? AppColors.red : AppColors.border,
                width: aktif ? 3 : 1,
              ),
            ),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: aktif ? AppColors.red : AppColors.grey,
            ),
          ),
        ),
      ),
    );
  }

  Widget _kolom({
    required String label,
    required TextEditingController controller,
    required String hint,
    TextInputType tipe = TextInputType.text,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
        const SizedBox(height: 6),
        TextField(
          controller: controller,
          keyboardType: tipe,
          onChanged: (_) => setState(() {}),
          decoration: InputDecoration(
            hintText: hint,
            filled: true,
            fillColor: Colors.white,
            contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
            border: _garis(AppColors.border),
            enabledBorder: _garis(AppColors.border),
            focusedBorder: _garis(AppColors.red),
          ),
        ),
      ],
    );
  }

  Widget _formMasuk() {
    return Column(
      children: [
        _kolom(
          label: 'Nomor telepon atau email',
          controller: _kontakMasuk,
          hint: 'cth: +628123xxx / kamu@contoh.com',
          tipe: TextInputType.emailAddress,
        ),
        const SizedBox(height: 14),
        PrimaryButton(
          label: 'Lanjut',
          onPressed: _bisaMasuk ? _lanjutMasuk : null,
        ),
      ],
    );
  }

  Widget _formDaftar() {
    return Column(
      children: [
        _kolom(
          label: 'Nama lengkap',
          controller: _nama,
          hint: 'Contoh: Dinda Pratama',
        ),
        const SizedBox(height: 14),
        _kolom(
          label: 'Nomor telepon atau email',
          controller: _kontakDaftar,
          hint: 'cth: +628123xxx / kamu@contoh.com',
          tipe: TextInputType.emailAddress,
        ),
        const SizedBox(height: 8),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Checkbox(
              value: _setuju,
              activeColor: AppColors.red,
              onChanged: (nilai) => setState(() => _setuju = nilai ?? false),
            ),
            const Expanded(
              child: Padding(
                padding: EdgeInsets.only(top: 12),
                child: Text.rich(
                  TextSpan(
                    style: TextStyle(fontSize: 13, height: 1.5),
                    children: [
                      TextSpan(text: 'Saya setuju dengan '),
                      TextSpan(
                        text: 'Syarat & Ketentuan',
                        style: TextStyle(color: AppColors.red, fontWeight: FontWeight.w700),
                      ),
                      TextSpan(text: ' dan '),
                      TextSpan(
                        text: 'Kebijakan Privasi',
                        style: TextStyle(color: AppColors.red, fontWeight: FontWeight.w700),
                      ),
                      TextSpan(text: ' Lapakita.'),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        PrimaryButton(
          label: 'Daftar',
          onPressed: _bisaDaftar ? _lanjutDaftar : null,
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final masuk = _tab == 0;
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          child: Column(
            children: [
              const SizedBox(height: 8),
              const LogoMaskot(tinggi: 110),
              const SizedBox(height: 16),
              Text(
                masuk ? 'Masuk ke Lapakita' : 'Buat akun Lapakita',
                style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 6),
              Text(
                masuk
                    ? 'Gunakan nomor telepon atau email kamu'
                    : 'Isi data singkat untuk mulai belanja',
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 15, color: AppColors.grey),
              ),
              const SizedBox(height: 16),
              Row(children: [_tabItem(0, 'Masuk'), _tabItem(1, 'Daftar')]),
              const SizedBox(height: 20),
              if (masuk) _formMasuk() else _formDaftar(),
              const SizedBox(height: 20),
              Row(
                children: [
                  const Expanded(child: Divider(color: AppColors.border)),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    child: Text(
                      masuk ? 'Atau masuk dengan' : 'Atau daftar dengan',
                      style: const TextStyle(fontSize: 13, color: AppColors.grey),
                    ),
                  ),
                  const Expanded(child: Divider(color: AppColors.border)),
                ],
              ),
              const SizedBox(height: 16),
              _tombolGoogle(masuk),
              if (masuk) ...[
                const SizedBox(height: 40),
                const Text.rich(
                  TextSpan(
                    style: TextStyle(fontSize: 12, color: AppColors.grey, height: 1.6),
                    children: [
                      TextSpan(text: 'Dengan masuk, kamu menyetujui\n'),
                      TextSpan(
                        text: 'Syarat & Ketentuan',
                        style: TextStyle(color: AppColors.red, fontWeight: FontWeight.w700),
                      ),
                      TextSpan(text: ' & '),
                      TextSpan(
                        text: 'Kebijakan Privasi',
                        style: TextStyle(color: AppColors.red, fontWeight: FontWeight.w700),
                      ),
                      TextSpan(text: ' Lapakita'),
                    ],
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _MetodeVerifikasiSheet extends StatefulWidget {
  const _MetodeVerifikasiSheet();

  @override
  State<_MetodeVerifikasiSheet> createState() => _MetodeVerifikasiSheetState();
}

class _MetodeVerifikasiSheetState extends State<_MetodeVerifikasiSheet> {
  final List<String> _metode = ['WhatsApp', 'Pesan SMS'];
  int _terpilih = 1;

  Widget _pilihan(int i, IconData ikon) {
    final aktif = _terpilih == i;
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: () => setState(() => _terpilih = i),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: aktif ? AppColors.red : AppColors.border,
            width: 2,
          ),
        ),
        child: Row(
          children: [
            CircleAvatar(
              radius: 22,
              backgroundColor: aktif ? AppColors.redTint : AppColors.green,
              child: Icon(ikon, color: aktif ? AppColors.red : AppColors.ink),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                _metode[i],
                style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
              ),
            ),
            RadioDot(selected: aktif),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              IconButton(
                onPressed: () => Navigator.of(context).pop(),
                icon: const Icon(Icons.close),
              ),
              const Expanded(
                child: Padding(
                  padding: EdgeInsets.only(right: 48),
                  child: Text(
                    'Pilih metode verifikasi',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          const Text(
            'Pilih opsi untuk menerima kode OTP',
            style: TextStyle(fontSize: 14, color: AppColors.grey),
          ),
          const SizedBox(height: 12),
          _pilihan(0, Icons.chat_outlined),
          const SizedBox(height: 10),
          _pilihan(1, Icons.sms_outlined),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: OutlineAppButton(
                  label: 'Batal',
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: PrimaryButton(
                  label: 'Kirim OTP',
                  onPressed: () => Navigator.of(context).pop(_metode[_terpilih]),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}