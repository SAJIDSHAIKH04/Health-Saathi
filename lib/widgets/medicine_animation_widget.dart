import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import '../theme/app_theme.dart';

/// Displays an illustrative Lottie animation for a medicine (e.g. how to
/// take it, or a visual mnemonic). Falls back to a pill icon if the asset
/// is missing.
class MedicineAnimationWidget extends StatelessWidget {
  final String animationAsset;

  const MedicineAnimationWidget({super.key, required this.animationAsset});

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 16 / 9,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.black.withOpacity(0.05)),
        ),
        clipBehavior: Clip.antiAlias,
        child: Lottie.asset(
          animationAsset,
          errorBuilder: (context, error, stackTrace) => Container(
            color: AppTheme.surfaceLight,
            alignment: Alignment.center,
            child: const Icon(Icons.medication_rounded, size: 64, color: AppTheme.primaryBlue),
          ),
        ),
      ),
    );
  }
}
