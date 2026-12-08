import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

// Layar sementara untuk menu yang belum dibuat.
class PlaceholderScreen extends StatelessWidget {
  final String judul;

  const PlaceholderScreen({super.key, required this.judul});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.construction, size: 48, color: AppColors.grey),
            const SizedBox(height: 12),
            Text(
              'Layar $judul dibuat di tahap berikutnya',
              style: const TextStyle(fontSize: 15, color: AppColors.grey),
            ),
          ],
        ),
      ),
    );
  }
}
