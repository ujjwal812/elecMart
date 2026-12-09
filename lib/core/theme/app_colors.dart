import 'package:flutter/material.dart';

/// Brand color palette designed around the Sage & Forest Green theme:
/// - Dark Forest Charcoal: #242E25
/// - Soft Sage Green: #8AAB8F
/// - Soft Pale Mint: #D3E8D6
/// - Slate Muted: #7C827C
abstract final class AppColors {
  // ── Brand Core Colors ──────────────────────────────────────────────────
  static const Color primary = Color(0xFF242E25); // Deep Forest Charcoal (#242E25)
  static const Color primaryAction = Color(0xFF8AAB8F); // Soft Sage Green (#8AAB8F)
  static const Color accent = Color(0xFFD3E8D6); // Soft Pale Mint (#D3E8D6)
  static const Color accentLight = Color(0xFFEBF5EC); // Lightest Mint Tint

  // ── Text & Dark Surfaces ─────────────────────────────────────────────
  static const Color textPrimary = Color(0xFF242E25); // Deep Forest Charcoal (#242E25)
  static const Color navy = Color(0xFF242E25); // Deep Charcoal Accent (#242E25)
  static const Color textSecondary = Color(0xFF566157); // Dark Muted Forest
  static const Color textMuted = Color(0xFF7C827C); // Slate Muted (#7C827C)
  static const Color textOnPrimary = Colors.white;

  // ── Canvas & Surfaces ──────────────────────────────────────────────────
  static const Color background = Color(0xFFF2F7F3); // Soft Mint Tint Canvas
  static const Color surface = Color(0xFFFFFFFF); // Pure White Surface
  static const Color divider = Color(0xFFD3E8D6); // Soft Mint Divider (#D3E8D6)
  static const Color inputFill = Color(0xFFEAF3EB); // Soft Mint Input Field

  /// Subtle sage-tinted shadow
  static const Color shadow = Color(0x1C242E25);

  // ── Chips / Pills / Badges ──────────────────────────────────────────────
  static const Color chipBackground = Color(0xFFE5F1E6); // Light Sage Chip
  static const Color chipBorder = Color(0xFFC4DBC6); // Mint Border

  // ── Status Semantics ───────────────────────────────────────────────────
  static const Color success = Color(0xFF4E8752); // Natural Leaf Green
  static const Color successBg = Color(0xFFE6F3E7);
  static const Color warning = Color(0xFFD97706); // Warm Amber
  static const Color warningBg = Color(0xFFFEF3C7);
  static const Color error = Color(0xFFDC2626); // Coral Red
  static const Color errorBg = Color(0xFFFEE2E2);
  static const Color offline = Color(0xFF7C827C); // Slate (#7C827C)
  static const Color offlineBg = Color(0xFFEAF3EB);

  // ── Gradients ──────────────────────────────────────────────────────────
  static const LinearGradient heroGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFF242E25),
      Color(0xFF384A3B),
      Color(0xFF8AAB8F),
    ],
    stops: [0.0, 0.55, 1.0],
  );

  static const LinearGradient mintCardGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFFD3E8D6),
      Color(0xFFB8D4BB),
    ],
  );

  static const List<BoxShadow> cardShadow = [
    BoxShadow(color: shadow, blurRadius: 16, offset: Offset(0, 4)),
  ];
}
