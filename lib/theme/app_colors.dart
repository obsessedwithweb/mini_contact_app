import 'package:flutter/material.dart';

/// Design System Colors — "The Digital Lithograph"
///
/// Full tonal palette from DESIGN.md. Dark and Light modes
/// follow the same hierarchy, only the "light pressure" changes.
abstract final class AppColors {
  // ─── Dark Mode ───────────────────────────────────────────
  static const Color darkSurface = Color(0xFF131313);
  static const Color darkSurfaceContainerLowest = Color(0xFF0E0E0E);
  static const Color darkSurfaceContainerLow = Color(0xFF1C1B1B);
  static const Color darkSurfaceContainer = Color(0xFF211F20);
  static const Color darkSurfaceContainerHigh = Color(0xFF2A2A2A);
  static const Color darkSurfaceContainerHighest = Color(0xFF353535);
  static const Color darkSurfaceBright = Color(0xFF393939);
  static const Color darkSurfaceVariant = Color(0xFF44464F);

  static const Color darkOnSurface = Color(0xFFE3E2E6);
  static const Color darkOnSurfaceVariant = Color(0xFFC4C6D0);

  // ─── Light Mode ──────────────────────────────────────────
  static const Color lightSurface = Color(0xFFF5F5F3);
  static const Color lightSurfaceContainerLowest = Color(0xFFFFFFFF);
  static const Color lightSurfaceContainerLow = Color(0xFFFAFAF8);
  static const Color lightSurfaceContainer = Color(0xFFEFEFED);
  static const Color lightSurfaceContainerHigh = Color(0xFFE8E8E6);
  static const Color lightSurfaceContainerHighest = Color(0xFFE0E0DE);
  static const Color lightSurfaceBright = Color(0xFFD8D8D6);
  static const Color lightSurfaceVariant = Color(0xFFE1E2EC);

  static const Color lightOnSurface = Color(0xFF1B1B1F);
  static const Color lightOnSurfaceVariant = Color(0xFF44474F);

  // ─── Shared Accent Colors ────────────────────────────────
  static const Color primary = Color(0xFFADC6FF);
  static const Color primaryContainer = Color(0xFF005BC2);
  static const Color onPrimary = Color(0xFF00315E);
  static const Color onPrimaryContainer = Color(0xFFD8E2FF);

  static const Color secondary = Color(0xFFBEC6DC);
  static const Color secondaryContainer = Color(0xFF3E4759);
  static const Color onSecondaryContainer = Color(0xFFDAE2F9);

  static const Color tertiary = Color(0xFFFFB691);
  static const Color tertiaryContainer = Color(0xFF723519);
  static const Color onTertiaryContainer = Color(0xFFFFDBC9);

  static const Color outline = Color(0xFF8E9099);
  static const Color outlineVariant = Color(0xFF424752);

  static const Color error = Color(0xFFFFB4AB);
  static const Color onError = Color(0xFF690005);
  static const Color errorContainer = Color(0xFF93000A);

  // ─── Gradient helpers ────────────────────────────────────
  static const LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [primary, primaryContainer],
  );

  static const LinearGradient primaryGradientSubtle = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0x33ADC6FF), // primary at 20%
      Color(0x33005BC2), // primaryContainer at 20%
    ],
  );
}
