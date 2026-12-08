import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

// Tombol Chat berbentuk garis dengan lencana angka pesan belum dibaca.
// Kalau label kosong, hanya ikon (dipakai di kartu riwayat).
class TombolChat extends StatelessWidget {
  final int belumDibaca;
  final String? label;
  final VoidCallback onPressed;

  const TombolChat({super.key, required this.belumDibaca, required this.onPressed, this.label});

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        OutlinedButton(
          onPressed: onPressed,
          style: OutlinedButton.styleFrom(
            foregroundColor: AppColors.red,
            side: const BorderSide(color: AppColors.red),
            minimumSize: const Size(40, 38),
            padding: EdgeInsets.symmetric(horizontal: label == null ? 10 : 14),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.chat_bubble_outline, size: 16),
              if (label != null) ...[
                const SizedBox(width: 6),
                Text(label!, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
              ],
            ],
          ),
        ),
        if (belumDibaca > 0)
          Positioned(
            right: -4,
            top: -6,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
              decoration: BoxDecoration(color: AppColors.red, borderRadius: BorderRadius.circular(10)),
              child: Text(
                '$belumDibaca',
                style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w700),
              ),
            ),
          ),
      ],
    );
  }
}
