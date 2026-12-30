import 'package:al_qari_mobile/core/theme/app_colors.dart';
import 'package:material_ui/material_ui.dart';
import 'package:google_fonts/google_fonts.dart';

/// Custom semantic tokens not directly covered by Material 3 [ColorScheme].
@immutable
final class AppThemeExtension extends ThemeExtension<AppThemeExtension> {
  const AppThemeExtension({
    required this.backgroundGradient,
    required this.surfaceColor,
    required this.surfaceHoverColor,
    required this.borderColor,
    required this.textHeading,
    required this.textBase,
    required this.textMuted,
    required this.accentBlue,
    required this.accentGreen,
    required this.accentRed,
  });

  final Gradient backgroundGradient;
  final Color surfaceColor;
  final Color surfaceHoverColor;
  final Color borderColor;
  final Color textHeading;
  final Color textBase;
  final Color textMuted;
  final Color accentBlue;
  final Color accentGreen;
  final Color accentRed;

  static const light = AppThemeExtension(
    backgroundGradient: LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [AppColors.lightBgStart, AppColors.lightBgEnd],
    ),
    surfaceColor: AppColors.lightSurface,
    surfaceHoverColor: AppColors.lightSurfaceHover,
    borderColor: AppColors.lightBorder,
    textHeading: AppColors.lightTextHeading,
    textBase: AppColors.lightTextBase,
    textMuted: AppColors.lightTextMuted,
    accentBlue: AppColors.accentBlue,
    accentGreen: AppColors.accentGreen,
    accentRed: AppColors.accentRed,
  );

  static const dark = AppThemeExtension(
    backgroundGradient: LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [AppColors.darkBgStart, AppColors.darkBgEnd],
    ),
    surfaceColor: AppColors.darkSurface,
    surfaceHoverColor: AppColors.darkSurfaceHover,
    borderColor: AppColors.darkBorder,
    textHeading: AppColors.darkTextHeading,
    textBase: AppColors.darkTextBase,
    textMuted: AppColors.darkTextMuted,
    accentBlue: AppColors.accentBlue,
    accentGreen: AppColors.accentGreen,
    accentRed: AppColors.accentRed,
  );

  @override
  AppThemeExtension copyWith({
    Gradient? backgroundGradient,
    Color? surfaceColor,
    Color? surfaceHoverColor,
    Color? borderColor,
    Color? textHeading,
    Color? textBase,
    Color? textMuted,
    Color? accentBlue,
    Color? accentGreen,
    Color? accentRed,
  }) {
    return AppThemeExtension(
      backgroundGradient: backgroundGradient ?? this.backgroundGradient,
      surfaceColor: surfaceColor ?? this.surfaceColor,
      surfaceHoverColor: surfaceHoverColor ?? this.surfaceHoverColor,
      borderColor: borderColor ?? this.borderColor,
      textHeading: textHeading ?? this.textHeading,
      textBase: textBase ?? this.textBase,
      textMuted: textMuted ?? this.textMuted,
      accentBlue: accentBlue ?? this.accentBlue,
      accentGreen: accentGreen ?? this.accentGreen,
      accentRed: accentRed ?? this.accentRed,
    );
  }

  @override
  AppThemeExtension lerp(
    covariant ThemeExtension<AppThemeExtension>? other,
    double t,
  ) {
    if (other is! AppThemeExtension) return this;
    return AppThemeExtension(
      backgroundGradient:
          Gradient.lerp(backgroundGradient, other.backgroundGradient, t) ??
          backgroundGradient,
      surfaceColor:
          Color.lerp(surfaceColor, other.surfaceColor, t) ?? surfaceColor,
      surfaceHoverColor:
          Color.lerp(surfaceHoverColor, other.surfaceHoverColor, t) ??
          surfaceHoverColor,
      borderColor: Color.lerp(borderColor, other.borderColor, t) ?? borderColor,
      textHeading: Color.lerp(textHeading, other.textHeading, t) ?? textHeading,
      textBase: Color.lerp(textBase, other.textBase, t) ?? textBase,
      textMuted: Color.lerp(textMuted, other.textMuted, t) ?? textMuted,
      accentBlue: Color.lerp(accentBlue, other.accentBlue, t) ?? accentBlue,
      accentGreen: Color.lerp(accentGreen, other.accentGreen, t) ?? accentGreen,
      accentRed: Color.lerp(accentRed, other.accentRed, t) ?? accentRed,
    );
  }
}

/// Convenience getter for [AppThemeExtension] from [BuildContext].
extension AppThemeContext on BuildContext {
  AppThemeExtension get appColors =>
      Theme.of(this).extension<AppThemeExtension>() ?? AppThemeExtension.dark;
}

/// Centralized Material 3 Light and Dark theme definitions for Al-Qari.
abstract final class AppTheme {
  /// Returns Arabic Quran typography configured for diacritics readability.
  static TextStyle quranTextStyle({
    required Color color,
    double fontSize = 28,
  }) {
    return GoogleFonts.amiri(
      color: color,
      fontSize: fontSize,
      height: 1.95,
      fontWeight: FontWeight.w400,
    );
  }

  static ThemeData get light => _buildTheme(
    brightness: Brightness.light,
    primary: AppColors.lightPrimary,
    scaffoldBg: AppColors.lightBgStart,
    surface: AppColors.lightSurface,
    surfaceContainerHigh: AppColors.lightSurfaceHover,
    border: AppColors.lightBorder,
    textHeading: AppColors.lightTextHeading,
    textBase: AppColors.lightTextBase,
    textMuted: AppColors.lightTextMuted,
    extension: AppThemeExtension.light,
  );

  static ThemeData get dark => _buildTheme(
    brightness: Brightness.dark,
    primary: AppColors.darkPrimary,
    scaffoldBg: AppColors.darkBgStart,
    surface: AppColors.darkSurface,
    surfaceContainerHigh: AppColors.darkSurfaceHover,
    border: AppColors.darkBorder,
    textHeading: AppColors.darkTextHeading,
    textBase: AppColors.darkTextBase,
    textMuted: AppColors.darkTextMuted,
    extension: AppThemeExtension.dark,
  );

  static ThemeData _buildTheme({
    required Brightness brightness,
    required Color primary,
    required Color scaffoldBg,
    required Color surface,
    required Color surfaceContainerHigh,
    required Color border,
    required Color textHeading,
    required Color textBase,
    required Color textMuted,
    required AppThemeExtension extension,
  }) {
    final isDark = brightness == Brightness.dark;
    final colorScheme = ColorScheme(
      brightness: brightness,
      primary: primary,
      onPrimary: isDark ? AppColors.darkBgStart : Colors.white,
      secondary: primary,
      onSecondary: isDark ? AppColors.darkBgStart : Colors.white,
      error: AppColors.accentRed,
      onError: Colors.white,
      surface: surface,
      onSurface: textBase,
      surfaceContainerHighest: surfaceContainerHigh,
      outline: border,
      outlineVariant: border.withValues(alpha: 0.45),
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: scaffoldBg,
      extensions: <ThemeExtension<dynamic>>[extension],
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          color: textHeading,
          fontSize: 20,
          fontWeight: FontWeight.w700,
        ),
        iconTheme: IconThemeData(color: textHeading),
      ),
      cardTheme: CardThemeData(
        color: surface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: border.withValues(alpha: 0.6)),
        ),
        margin: EdgeInsets.zero,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: surface,
        indicatorColor: primary.withValues(alpha: 0.16),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return IconThemeData(color: primary);
          }
          return IconThemeData(color: textMuted);
        }),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final color = states.contains(WidgetState.selected)
              ? primary
              : textMuted;
          return TextStyle(
            color: color,
            fontSize: 12,
            fontWeight: states.contains(WidgetState.selected)
                ? FontWeight.w600
                : FontWeight.w500,
          );
        }),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surfaceContainerHigh,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: border.withValues(alpha: 0.65)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: primary, width: 1.5),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: primary,
          foregroundColor: isDark ? AppColors.darkBgStart : Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          textStyle: const TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
      dividerTheme: DividerThemeData(
        color: border.withValues(alpha: 0.45),
        thickness: 1,
      ),
    );
  }
}
