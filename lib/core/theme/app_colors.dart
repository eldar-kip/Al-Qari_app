import 'package:material_ui/material_ui.dart';

/// Color tokens mirrored from Al-Qari-Website (`base.css`) for brand consistency.
abstract final class AppColors {
  // Light theme palette
  static const Color lightPrimary = Color(0xFF91712D);
  static const Color lightBgStart = Color(0xFFDCDCDC);
  static const Color lightBgEnd = Color(0xFFC0C0C0);
  static const Color lightSurface = Color(0xFFDDDDDD);
  static const Color lightSurfaceHover = Color(0xFFE9E9E9);
  static const Color lightBorder = Color(0xFF6D6D6D);
  static const Color lightTextHeading = Color(0xFF111827);
  static const Color lightTextBase = Color(0xFF374151);
  static const Color lightTextMuted = Color(0xFF6B7280);

  // Dark theme palette (signature Al-Qari deep emerald + luminous gold)
  static const Color darkPrimary = Color(0xFFD4AF60);
  static const Color darkBgStart = Color(0xFF0C1510);
  static const Color darkBgEnd = Color(0xFF193726);
  static const Color darkSurface = Color(0xFF142017);
  static const Color darkSurfaceHover = Color(0xFF1A281E);
  static const Color darkBorder = Color(0xFF1F3024);
  static const Color darkTextHeading = Color(0xFFFFFFFF);
  static const Color darkTextBase = Color(0xFFE5E7EB);
  static const Color darkTextMuted = Color(0xFF9CA3AF);

  // Semantic accents
  static const Color accentBlue = Color(0xFF2A57B1);
  static const Color accentGreen = Color(0xFF39C05F);
  static const Color accentRed = Color(0xFFFF3333);
}
