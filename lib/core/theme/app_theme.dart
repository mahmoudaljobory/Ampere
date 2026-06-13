import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// هوية «أمبير» البصرية: طاقة، سرعة، نيون كهربائي.
class AmpereColors {
  // النيون الكهربائي
  static const Color volt = Color(0xFF00E5FF); // سماوي كهربائي — اللون الرئيسي
  static const Color charge = Color(0xFFB4FF39); // أخضر فولت — النجاح والتوفير
  static const Color overload = Color(0xFFFF5252); // أحمر الحمل الزائد
  static const Color warn = Color(0xFFFFC400); // كهرماني التحذير

  // الوضع الداكن (الافتراضي)
  static const Color darkBg = Color(0xFF0A0E16);
  static const Color darkSurface = Color(0xFF121A28);
  static const Color darkCard = Color(0xFF182238);
  static const Color darkText = Color(0xFFEAF2FF);
  static const Color darkMuted = Color(0xFF8FA3C0);

  // الوضع الفاتح
  static const Color lightBg = Color(0xFFF4F7FB);
  static const Color lightSurface = Colors.white;
  static const Color lightText = Color(0xFF0E1726);
  static const Color lightMuted = Color(0xFF5B6B82);
}

class AppTheme {
  static ThemeData get dark => _build(
        brightness: Brightness.dark,
        bg: AmpereColors.darkBg,
        surface: AmpereColors.darkSurface,
        card: AmpereColors.darkCard,
        text: AmpereColors.darkText,
        muted: AmpereColors.darkMuted,
      );

  static ThemeData get light => _build(
        brightness: Brightness.light,
        bg: AmpereColors.lightBg,
        surface: AmpereColors.lightSurface,
        card: AmpereColors.lightSurface,
        text: AmpereColors.lightText,
        muted: AmpereColors.lightMuted,
      );

  static ThemeData _build({
    required Brightness brightness,
    required Color bg,
    required Color surface,
    required Color card,
    required Color text,
    required Color muted,
  }) {
    final base = ThemeData(brightness: brightness, useMaterial3: true);
    final textTheme = GoogleFonts.ibmPlexSansArabicTextTheme(base.textTheme)
        .apply(bodyColor: text, displayColor: text);

    return base.copyWith(
      scaffoldBackgroundColor: bg,
      colorScheme: base.colorScheme.copyWith(
        primary: AmpereColors.volt,
        secondary: AmpereColors.charge,
        error: AmpereColors.overload,
        surface: surface,
        onPrimary: const Color(0xFF03252B),
        onSurface: text,
      ),
      textTheme: textTheme,
      appBarTheme: AppBarTheme(
        backgroundColor: bg,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: textTheme.titleLarge?.copyWith(
          fontWeight: FontWeight.w700,
          color: text,
        ),
        iconTheme: IconThemeData(color: text),
      ),
      cardTheme: CardThemeData(
        color: card,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: AmpereColors.volt.withOpacity(.10)),
        ),
        margin: const EdgeInsets.symmetric(vertical: 6),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: brightness == Brightness.dark
            ? AmpereColors.darkCard
            : const Color(0xFFEDF2F9),
        labelStyle: TextStyle(color: muted),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AmpereColors.volt, width: 1.6),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AmpereColors.volt,
          foregroundColor: const Color(0xFF03252B),
          minimumSize: const Size.fromHeight(54),
          textStyle:
              textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: SegmentedButton.styleFrom(
          selectedBackgroundColor: AmpereColors.volt.withOpacity(.18),
          selectedForegroundColor: AmpereColors.volt,
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: surface,
        indicatorColor: AmpereColors.volt.withOpacity(.16),
        labelTextStyle: WidgetStatePropertyAll(
          textTheme.labelMedium?.copyWith(fontWeight: FontWeight.w600),
        ),
      ),
      dividerTheme: DividerThemeData(color: muted.withOpacity(.15)),
    );
  }
}
