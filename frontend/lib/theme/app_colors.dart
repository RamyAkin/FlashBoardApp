import 'package:flutter/material.dart';

class AppColors {
  static const background = Color(0xFF2D455C);
  static const surface = Color(0xFF2F3D4B);
  static const cardBg = Color(0xFF35516C);
  static const accent = Color(0xFF298EB9);
  static const textLight = Color(0xFFFEFEFE);
  static const accentFade = Color(0xFF298EB9);
}

class AppGradients {
  static const primary = LinearGradient(
    colors: [AppColors.accent, AppColors.background],
  );

  static const darkFade = LinearGradient(
    colors: [AppColors.surface, AppColors.background],
  );

  static const heroOverlay = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [
      Colors.transparent,
      AppColors.background,
    ],
  );
}
