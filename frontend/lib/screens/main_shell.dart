import 'package:flutter/material.dart';

import '../state/app_state.dart';
import '../theme/app_theme.dart';
import 'beranda_screen.dart';
import 'kategori_screen.dart';
import 'pesanan_screen.dart';
import 'akun_screen.dart';

// "Cangkang" layar utama: isinya menu bawah (Beranda, Kategori, Pesanan, Akun).
class MainShell extends StatelessWidget {
  const MainShell({super.key});

  @override
  Widget build(BuildContext context) {
    // ListenableBuilder membuat layar ini ikut berubah saat appState berubah.
    return ListenableBuilder(
      listenable: appState,
      builder: (context, _) {
        return Scaffold(
          body: IndexedStack(
            index: appState.tab,
            children: const [
              BerandaScreen(),
              KategoriScreen(),
              PesananScreen(),
              AkunScreen(),
            ],
          ),
          bottomNavigationBar: NavigationBar(
            selectedIndex: appState.tab,
            onDestinationSelected: appState.pindahTab,
            backgroundColor: Colors.white,
            surfaceTintColor: Colors.transparent,
            indicatorColor: AppColors.greenTint,
            destinations: const [
              NavigationDestination(
                icon: Icon(Icons.home_outlined),
                selectedIcon: Icon(Icons.home, color: AppColors.red),
                label: 'Beranda',
              ),
              NavigationDestination(
                icon: Icon(Icons.grid_view_outlined),
                selectedIcon: Icon(Icons.grid_view, color: AppColors.red),
                label: 'Kategori',
              ),
              NavigationDestination(
                icon: Icon(Icons.receipt_long_outlined),
                selectedIcon: Icon(Icons.receipt_long, color: AppColors.red),
                label: 'Pesanan',
              ),
              NavigationDestination(
                icon: Icon(Icons.person_outline),
                selectedIcon: Icon(Icons.person, color: AppColors.red),
                label: 'Akun',
              ),
            ],
          ),
        );
      },
    );
  }
}
