import 'package:flutter/material.dart';

abstract final class AppColors {
  // Brand Primary (Emerald Green)
  static const Color primary = Color(0xFF059669);
  static const Color primaryDark = Color(0xFF047857);
  static const Color primaryLight = Color(0xFF10B981);
  static const Color primaryContainer = Color(0xFFD1FAE5);
  static const Color onPrimaryContainer = Color(0xFF065F46);

  // Semantic Status Colors
  static const Color collected = Color(0xFF10B981);
  static const Color pending = Color(0xFFF59E0B);
  static const Color overdue = Color(0xFFEF4444);
  static const Color info = Color(0xFF3B82F6);
  static const Color inactive = Color(0xFF6B7280);

  // Additional category/accent colors — used for things like activity-type
  // icons, KPI card accents, and chart series that need more than the four
  // status colors above to stay visually distinct. Fixed across both
  // themes (like the status colors) since they're identity/category
  // markers, not surfaces.
  static const Color accentPurple = Color(0xFF8B5CF6);
  static const Color accentTeal = Color(0xFF14B8A6);
  static const Color accentIndigo = Color(0xFF6366F1);

  // Light Theme Surfaces
  static const Color surfaceLight = Color(0xFFF8F9FA);
  static const Color cardLight = Color(0xFFFFFFFF);
  static const Color borderLight = Color(0xFFE5E7EB);

  // Dark Theme Surfaces
  static const Color surfaceDark = Color(0xFF121212);
  static const Color cardDark = Color(0xFF1E1E1E);
  static const Color borderDark = Color(0xFF2C2C2C);

  // Near-black used as an icon/text accent on flat pastel card surfaces
  // (light theme). `paper` is its dark-theme counterpart — a near-white
  // accent for icons/text on the muted dark tile surfaces below.
  static const Color ink = Color(0xFF14151A);
  static const Color paper = Color(0xFFF5F5F7);

  // Flat pastel accent surfaces for stat cards (light theme).
  static const Color accentBlue = Color(0xFFDCEBFF);
  static const Color accentPink = Color(0xFFFFE1EC);
  static const Color accentYellow = Color(0xFFFFF3C4);
  static const Color accentMint = Color(0xFFD9F7E8);

  // Same stat-tile accents, muted/darkened for dark theme — same hues so
  // the tiles stay recognizable, but low enough luminance to read as a
  // tinted surface against a dark background instead of a glaring light
  // patch (the classic "white card in dark mode" bug).
  static const Color accentBlueDark = Color(0xFF1E3A5F);
  static const Color accentPinkDark = Color(0xFF4A2536);
  static const Color accentYellowDark = Color(0xFF4A3F1A);
  static const Color accentMintDark = Color(0xFF1B3D2E);
}

abstract final class AppGradients {
  static const LinearGradient primaryHeader = LinearGradient(
    colors: <Color>[Color(0xFF065F46), Color(0xFF059669), Color(0xFF10B981)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient heroCard = LinearGradient(
    colors: <Color>[Color(0xFF047857), Color(0xFF10B981)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient success = LinearGradient(
    colors: <Color>[Color(0xFF059669), Color(0xFF34D399)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  static const LinearGradient accentCard = LinearGradient(
    colors: <Color>[Color(0xFF1F2937), Color(0xFF111827)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // Onboarding slide illustration gradients — fixed across both themes
  // (each slide has its own identity color), single-sourced here instead
  // of as raw hex literals in the onboarding page itself.
  static const LinearGradient onboardingGreen = LinearGradient(
    colors: <Color>[Color(0xFF34D399), Color(0xFF059669)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient onboardingBlue = LinearGradient(
    colors: <Color>[Color(0xFF60A5FA), Color(0xFF2563EB)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient onboardingPurple = LinearGradient(
    colors: <Color>[Color(0xFFA78BFA), Color(0xFF7C3AED)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient onboardingIndigo = LinearGradient(
    colors: <Color>[Color(0xFF818CF8), Color(0xFF4F46E5)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient onboardingAmber = LinearGradient(
    colors: <Color>[Color(0xFFFBBF24), Color(0xFFEA580C)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}

abstract final class AppSpacing {
  static const double xxs = 4;
  static const double xs = 8;
  static const double sm = 12;
  static const double md = 16;
  static const double lg = 24;
  static const double xl = 32;
  static const double xxl = 48;
}

abstract final class AppRadii {
  static const BorderRadius small = BorderRadius.all(Radius.circular(10));
  static const BorderRadius medium = BorderRadius.all(Radius.circular(16));
  static const BorderRadius large = BorderRadius.all(Radius.circular(22));
  static const BorderRadius xlarge = BorderRadius.all(Radius.circular(28));
  static const BorderRadius pill = BorderRadius.all(Radius.circular(100));
}

abstract final class AppDurations {
  static const Duration fast = Duration(milliseconds: 150);
  static const Duration standard = Duration(milliseconds: 250);
  static const Duration slow = Duration(milliseconds: 400);
}

abstract final class AppCurves {
  static const Curve standard = Curves.easeInOutCubic;
  static const Curve decelerate = Curves.easeOutCubic;
  static const Curve emphasize = Curves.fastOutSlowIn;
}
