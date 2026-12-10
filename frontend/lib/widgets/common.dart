import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

// Tombol utama: merah, isi penuh.
class PrimaryButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;

  const PrimaryButton({super.key, required this.label, this.onPressed});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 48,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.red,
          foregroundColor: Colors.white,
          disabledBackgroundColor: AppColors.disabled,
          disabledForegroundColor: AppColors.grey,
          elevation: 0,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
        ),
        child: Text(label),
      ),
    );
  }
}

// Tombol kedua: garis merah, isi putih.
class OutlineAppButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;

  const OutlineAppButton({
    super.key,
    required this.label,
    this.onPressed,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final style = OutlinedButton.styleFrom(
      foregroundColor: AppColors.red,
      backgroundColor: Colors.white,
      side: const BorderSide(color: AppColors.red, width: 1.5),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
    );
    return SizedBox(
      width: double.infinity,
      height: 48,
      child: icon == null
          ? OutlinedButton(onPressed: onPressed, style: style, child: Text(label))
          : OutlinedButton.icon(
              onPressed: onPressed,
              style: style,
              icon: Icon(icon, size: 20),
              label: Text(label),
            ),
    );
  }
}

// Kotak putih bersudut membulat, dipakai di banyak layar.
class AppCard extends StatelessWidget {
  final Widget child;
  final EdgeInsets padding;
  final Color color;
  final Border? border;

  const AppCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(12),
    this.color = Colors.white,
    this.border,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(14),
        border: border,
      ),
      child: child,
    );
  }
}

// Foto produk. Kalau file gambarnya belum ada, tampil kotak hijau muda.
// "gambar" diisi alamat dasar tanpa akhiran, mis. assets/images/produk/bayam.
// Aplikasi mencoba .jpg dulu, lalu .png.
class ImagePlaceholder extends StatelessWidget {
  final double height;
  final double? width;
  final bool redup; // true untuk produk yang habis
  final String? gambar;

  const ImagePlaceholder({
    super.key,
    this.height = 56,
    this.width,
    this.redup = false,
    this.gambar,
  });

  @override
  Widget build(BuildContext context) {
    final warna = redup ? const Color(0xFFDADDD3) : const Color(0xFFE6EDCF);
    Widget isi = Container(color: warna);
    if (gambar != null) {
      isi = Stack(
        fit: StackFit.expand,
        children: [
          Container(color: warna),
          Image.asset(
            '$gambar.png',
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) => Image.asset(
              '$gambar.jpg',
              fit: BoxFit.cover,
              errorBuilder: (context, error2, stackTrace2) => const SizedBox.shrink(),
            ),
          ),
        ],
      );
    }
    if (redup) {
      // Produk habis ditampilkan abu-abu.
      isi = ColorFiltered(
        colorFilter: const ColorFilter.matrix(<double>[
          0.2126, 0.7152, 0.0722, 0, 0,
          0.2126, 0.7152, 0.0722, 0, 0,
          0.2126, 0.7152, 0.0722, 0, 0,
          0, 0, 0, 1, 0,
        ]),
        child: isi,
      );
    }
    return ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: SizedBox(height: height, width: width, child: isi),
    );
  }
}

// Bulatan pilihan (radio). Merah + centang kalau dipilih.
class RadioDot extends StatelessWidget {
  final bool selected;

  const RadioDot({super.key, required this.selected});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 22,
      height: 22,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: selected ? AppColors.red : Colors.transparent,
        border: selected
            ? null
            : Border.all(color: const Color(0xFFC9CEC3), width: 2),
      ),
      child: selected
          ? const Icon(Icons.check, size: 14, color: Colors.white)
          : null,
    );
  }
}

// Ilustrasi bulat hijau dengan kotak putih berisi ikon (di layar Masuk dan OTP).
class HeroBlob extends StatelessWidget {
  final String jenis; // 'keranjang' atau 'amplop'

  const HeroBlob({super.key, required this.jenis});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 170,
      height: 150,
      child: Stack(
        children: [
          Positioned(
            left: 20,
            top: 10,
            child: Container(
              width: 130,
              height: 130,
              decoration: const BoxDecoration(
                color: AppColors.green,
                shape: BoxShape.circle,
              ),
            ),
          ),
          Positioned(
            left: 0,
            top: 30,
            child: Container(
              width: 30,
              height: 30,
              decoration: const BoxDecoration(
                color: AppColors.red,
                shape: BoxShape.circle,
              ),
            ),
          ),
          Positioned(
            right: 0,
            top: 6,
            child: Container(
              width: 22,
              height: 22,
              decoration: const BoxDecoration(
                color: AppColors.red,
                shape: BoxShape.circle,
              ),
            ),
          ),
          Positioned(
            left: 43,
            top: 33,
            child: Container(
              width: 84,
              height: 84,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(22),
              ),
              child: Center(child: LineIcon(jenis: jenis, size: 52)),
            ),
          ),
        ],
      ),
    );
  }
}

// Gambar garis yang sama persis dengan logo di desain (keranjang dan amplop).
class LineIcon extends StatelessWidget {
  final String jenis; // 'keranjang' atau 'amplop'
  final double size;
  final Color color;

  const LineIcon({
    super.key,
    required this.jenis,
    this.size = 24,
    this.color = AppColors.red,
  });

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size(size, size),
      painter: _LineIconPainter(jenis, color),
    );
  }
}

class _LineIconPainter extends CustomPainter {
  final String jenis;
  final Color color;

  _LineIconPainter(this.jenis, this.color);

  @override
  void paint(Canvas canvas, Size size) {
    // Desain aslinya dibuat di kotak 24 x 24, lalu diskalakan ke ukuran sebenarnya.
    final s = size.width / 24;
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8 * s
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    if (jenis == 'amplop') {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(3 * s, 5 * s, 18 * s, 14 * s),
          Radius.circular(2 * s),
        ),
        paint,
      );
      final lipatan = Path()
        ..moveTo(3 * s, 7 * s)
        ..lineTo(12 * s, 13 * s)
        ..lineTo(21 * s, 7 * s);
      canvas.drawPath(lipatan, paint);
    } else {
      final badan = Path()
        ..moveTo(3 * s, 9 * s)
        ..lineTo(21 * s, 9 * s)
        ..lineTo(19 * s, 20 * s)
        ..lineTo(5 * s, 20 * s)
        ..close();
      final gagang = Path()
        ..moveTo(8 * s, 9 * s)
        ..lineTo(12 * s, 3 * s)
        ..lineTo(16 * s, 9 * s);
      canvas.drawPath(badan, paint);
      canvas.drawPath(gagang, paint);
      canvas.drawLine(Offset(9 * s, 13 * s), Offset(9 * s, 17 * s), paint);
      canvas.drawLine(Offset(15 * s, 13 * s), Offset(15 * s, 17 * s), paint);
    }
  }

  @override
  bool shouldRepaint(covariant _LineIconPainter lama) {
    return lama.jenis != jenis || lama.color != color;
  }
}

// Pesan kecil di bawah layar untuk fitur yang belum dibuat.
void tampilkanSegera(BuildContext context, String fitur) {
  ScaffoldMessenger.of(context).hideCurrentSnackBar();
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text('$fitur dibuat di tahap berikutnya'),
      duration: const Duration(seconds: 2),
    ),
  );
}

// Logo maskot Lapakita. Kalau file gambarnya belum terpasang, tampil ikon cadangan.
class LogoMaskot extends StatelessWidget {
  final double tinggi;

  const LogoMaskot({super.key, this.tinggi = 120});

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      'assets/images/logo_maskot.png',
      height: tinggi,
      errorBuilder: (context, error, stackTrace) =>
          LineIcon(jenis: 'keranjang', size: tinggi * 0.6),
    );
  }
}
