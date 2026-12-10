import 'dart:ui' show PointerDeviceKind;

import 'package:flutter/material.dart';

import 'screens/splash_screen.dart';
import 'theme/app_theme.dart';

// Titik awal aplikasi. Flutter selalu mulai dari fungsi main().
void main() {
  runApp(const LapakitaApp());
}

class LapakitaApp extends StatelessWidget {
  const LapakitaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Lapakita',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      scrollBehavior: const AppScrollBehavior(),
      // Supaya di Chrome tampilannya selebar HP (maksimal 430 piksel) dengan skala teks proporsional
      builder: (context, child) {
        final media = MediaQuery.of(context);
        return MediaQuery(
          data: media.copyWith(textScaler: const TextScaler.linear(0.92)),
          child: ColoredBox(
            color: const Color(0xFFE3E6DE),
            child: Align(
              alignment: Alignment.topCenter,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 430),
                child: child ?? const SizedBox.shrink(),
              ),
            ),
          ),
        );
      },
      home: const SplashScreen(),
    );
  }
}

// Supaya slider dan daftar bisa digeser memakai mouse di Chrome (bukan hanya jari).
class AppScrollBehavior extends MaterialScrollBehavior {
  const AppScrollBehavior();

  @override
  Set<PointerDeviceKind> get dragDevices => {
        PointerDeviceKind.touch,
        PointerDeviceKind.mouse,
        PointerDeviceKind.trackpad,
        PointerDeviceKind.stylus,
      };
}