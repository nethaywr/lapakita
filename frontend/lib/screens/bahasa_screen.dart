import 'package:flutter/material.dart';

import '../state/app_state.dart';
import '../theme/app_theme.dart';

// Pilihan bahasa. Saat ini baru Bahasa Indonesia yang tersedia.
class BahasaScreen extends StatelessWidget {
  const BahasaScreen({super.key});

  Widget _baris(BuildContext context, String nama, {required bool tersedia}) {
    final aktif = appState.bahasa == nama;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: tersedia
            ? () {
                appState.setBahasa(nama);
                Navigator.of(context).pop();
              }
            : null,
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: aktif ? AppColors.red : const Color(0xFFE3E6DD), width: 2),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(nama, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: tersedia ? AppColors.ink : AppColors.grey)),
                    if (!tersedia) const Text('Segera hadir', style: TextStyle(fontSize: 11, color: AppColors.grey)),
                  ],
                ),
              ),
              if (aktif) const Icon(Icons.check_circle, color: AppColors.red),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: appState,
      builder: (context, _) {
        return Scaffold(
          appBar: AppBar(title: const Text('Bahasa')),
          body: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              _baris(context, 'Indonesia', tersedia: true),
              _baris(context, 'English', tersedia: false),
            ],
          ),
        );
      },
    );
  }
}
