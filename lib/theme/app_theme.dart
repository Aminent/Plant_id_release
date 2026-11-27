import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Palette — source unique de vérité
// ─────────────────────────────────────────────────────────────────────────────
class AppColors {
  AppColors._();

  static const green      = Color(0xFF3FAE55);
  static const greenLight = Color(0xFF63B94A);
  static const greenDark  = Color(0xFF286B46);
  static const greenBg    = Color(0xFFEAF5E7);

  static const background = Color(0xFFFAFBF8);
  static const white      = Color(0xFFFFFFFF);

  static const text    = Color(0xFF292929);
  static const grey    = Color(0xFF858585);
  static const border  = Color(0xFFDCE6DA);

  // ── Aliases conservés pour compatibilité ────────────────────────────────
  static const lime        = Color(0xFFCAD182);
  static const lime50      = Color(0xFFF5F9E3);
  static const lime100     = Color(0xFFECF4C8);
  static const limeOnDark  = Color(0xFF3A4E10);
  static const brandGreen  = Color(0xFF286B46);
  static const primary900  = Color(0xFF1A4530);
  static const primary800  = Color(0xFF286B46);
  static const primary700  = Color(0xFF32855A);
  static const primary500  = Color(0xFF3FAE55);
  static const primary200  = Color(0xFFCAD182);
  static const primary50   = Color(0xFFF5F9E3);
  static const accent      = Color(0xFF286B46);
  static const accentLight = Color(0xFFCAD182);
  static const olive       = Color(0xFF5C7A29);
  static const oliveMid    = Color(0xFF8FAF4A);
  static const oliveSurface= Color(0xFFF4F8EC);
  static const healthy     = Color(0xFF286B46);
  static const disease     = Color(0xFFB71C1C);
  static const warning     = Color(0xFFE65100);
  static const grey900     = Color(0xFF1A1A1A);
  static const grey700     = Color(0xFF424242);
  static const grey500     = Color(0xFF858585);
  static const grey300     = Color(0xFFBDBDBD);
  static const grey100     = Color(0xFFF5F5F5);
  static const grey50      = Color(0xFFFAFAFA);
  static const textTitle   = Color(0xFF292929);
  static const textSubtitle= Color(0xFF858585);
  static const textDark    = Color(0xFF1A1A1A);
  static const surface     = Color(0xFFFAFBF8);
  static const surfaceDark = Color(0xFF121212);
}

// ─────────────────────────────────────────────────────────────────────────────
// Typographie Poppins — specs exactes
// ─────────────────────────────────────────────────────────────────────────────
class AppTextStyles {
  AppTextStyles._();

  /// Gros titre — 23 / w700 / greenDark
  static TextStyle get bigTitle => GoogleFonts.poppins(
    fontSize: 23, fontWeight: FontWeight.w700, color: AppColors.greenDark, height: 1.3);

  /// Sous-titre — 15 / w400 / grey
  static TextStyle get subtitle => GoogleFonts.poppins(
    fontSize: 15, fontWeight: FontWeight.w400, color: AppColors.grey, height: 1.5);

  /// Titre de section — 15 / w600 / text
  static TextStyle get sectionTitle => GoogleFonts.poppins(
    fontSize: 15, fontWeight: FontWeight.w600, color: AppColors.text, height: 1.4);

  /// Texte bouton — 14 / w600 / white
  static TextStyle get button => GoogleFonts.poppins(
    fontSize: 14, fontWeight: FontWeight.w600, color: Colors.white, letterSpacing: 0.1);

  /// Texte secondaire — 12 / w400 / grey
  static TextStyle get secondary => GoogleFonts.poppins(
    fontSize: 12, fontWeight: FontWeight.w400, color: AppColors.grey, height: 1.5);

  // Alias Material TextTheme
  static TextStyle get displayLarge   => GoogleFonts.poppins(fontSize: 32, fontWeight: FontWeight.w700, color: AppColors.greenDark, height: 1.2);
  static TextStyle get headlineLarge  => GoogleFonts.poppins(fontSize: 24, fontWeight: FontWeight.w700, color: AppColors.greenDark, height: 1.3);
  static TextStyle get headlineMedium => GoogleFonts.poppins(fontSize: 20, fontWeight: FontWeight.w600, color: AppColors.text, height: 1.3);
  static TextStyle get titleLarge     => GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w600, color: AppColors.text, height: 1.4);
  static TextStyle get titleMedium    => GoogleFonts.poppins(fontSize: 15, fontWeight: FontWeight.w600, color: AppColors.text, height: 1.4);
  static TextStyle get bodyLarge      => GoogleFonts.poppins(fontSize: 15, fontWeight: FontWeight.w400, color: AppColors.grey, height: 1.6);
  static TextStyle get bodyMedium     => GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w400, color: AppColors.text, height: 1.5);
  static TextStyle get bodySmall      => GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w400, color: AppColors.grey, height: 1.5);
  static TextStyle get labelLarge     => GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w600, color: Colors.white, letterSpacing: 0.2);
  static TextStyle get labelMedium    => GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w500, color: AppColors.grey, letterSpacing: 0.1);
  static TextStyle get caption        => GoogleFonts.poppins(fontSize: 11, fontWeight: FontWeight.w400, color: AppColors.grey, height: 1.4);
}

// ─────────────────────────────────────────────────────────────────────────────
// Ombres & Rayons
// ─────────────────────────────────────────────────────────────────────────────
class AppShadows {
  AppShadows._();
  static const sm = [BoxShadow(color: Color(0x14000000), blurRadius: 4,  offset: Offset(0, 1))];
  static const md = [BoxShadow(color: Color(0x1A000000), blurRadius: 8,  offset: Offset(0, 3))];
  static const lg = [BoxShadow(color: Color(0x1F000000), blurRadius: 16, offset: Offset(0, 6))];
}

class AppRadius {
  AppRadius._();
  static const sm   = BorderRadius.all(Radius.circular(8));
  static const md   = BorderRadius.all(Radius.circular(12));
  static const lg   = BorderRadius.all(Radius.circular(16));
  static const xl   = BorderRadius.all(Radius.circular(24));
  static const full = BorderRadius.all(Radius.circular(999));
}

// ─────────────────────────────────────────────────────────────────────────────
// Thèmes Material
// ─────────────────────────────────────────────────────────────────────────────
class AppTheme {
  AppTheme._();

  static ThemeData get light {
    const scheme = ColorScheme(
      brightness:           Brightness.light,
      primary:              AppColors.greenDark,
      onPrimary:            Colors.white,
      primaryContainer:     Color(0xFFF0F8ED),
      onPrimaryContainer:   AppColors.greenDark,
      secondary:            AppColors.green,
      onSecondary:          Colors.white,
      secondaryContainer:   AppColors.greenBg,
      onSecondaryContainer: AppColors.greenDark,
      surface:              AppColors.white,
      onSurface:            AppColors.text,
      surfaceContainerHighest: AppColors.background,
      error:                AppColors.disease,
      onError:              Colors.white,
      outline:              AppColors.border,
      outlineVariant:       Color(0xFFE8ECE6),
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: AppColors.background,

      textTheme: TextTheme(
        displayLarge:   AppTextStyles.displayLarge,
        headlineLarge:  AppTextStyles.headlineLarge,
        headlineMedium: AppTextStyles.headlineMedium,
        titleLarge:     AppTextStyles.titleLarge,
        titleMedium:    AppTextStyles.titleMedium,
        bodyLarge:      AppTextStyles.bodyLarge,
        bodyMedium:     AppTextStyles.bodyMedium,
        bodySmall:      AppTextStyles.bodySmall,
        labelLarge:     AppTextStyles.labelLarge,
        labelMedium:    AppTextStyles.labelMedium,
        labelSmall:     AppTextStyles.caption,
      ),

      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.greenDark,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w700, color: Colors.white),
        iconTheme: const IconThemeData(color: Colors.white),
        systemOverlayStyle: SystemUiOverlayStyle.light,
      ),

      cardTheme: CardThemeData(
        elevation: 0,
        color: AppColors.white,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadius.md,
          side: const BorderSide(color: Color(0xFFE8ECE6)),
        ),
        margin: const EdgeInsets.only(bottom: 12),
      ),

      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.greenDark,
          foregroundColor: Colors.white,
          elevation: 0,
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 20),
          shape: RoundedRectangleBorder(borderRadius: AppRadius.md),
          textStyle: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w600),
        ),
      ),

      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.greenDark,
          side: const BorderSide(color: AppColors.greenDark, width: 1.2),
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 20),
          shape: RoundedRectangleBorder(borderRadius: AppRadius.md),
          textStyle: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w600),
        ),
      ),

      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppColors.greenDark,
          textStyle: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w500),
        ),
      ),

      snackBarTheme: SnackBarThemeData(
        backgroundColor: AppColors.grey900,
        contentTextStyle: GoogleFonts.poppins(fontSize: 14, color: Colors.white),
        shape: RoundedRectangleBorder(borderRadius: AppRadius.md),
        behavior: SnackBarBehavior.floating,
      ),

      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.grey50,
        border: OutlineInputBorder(borderRadius: AppRadius.md, borderSide: const BorderSide(color: AppColors.border)),
        enabledBorder: OutlineInputBorder(borderRadius: AppRadius.md, borderSide: const BorderSide(color: AppColors.border)),
        focusedBorder: OutlineInputBorder(borderRadius: AppRadius.md, borderSide: const BorderSide(color: AppColors.greenDark, width: 2)),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),

      dividerTheme: const DividerThemeData(color: Color(0xFFE8ECE6), thickness: 1, space: 0),

      chipTheme: ChipThemeData(
        backgroundColor: AppColors.greenBg,
        labelStyle: GoogleFonts.poppins(fontSize: 12, color: AppColors.greenDark),
        side: BorderSide.none,
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        shape: RoundedRectangleBorder(borderRadius: AppRadius.full),
      ),
    );
  }

  static ThemeData get dark {
    const scheme = ColorScheme(
      brightness:           Brightness.dark,
      primary:              Color(0xFF63B94A),
      onPrimary:            Color(0xFF1A4530),
      primaryContainer:     Color(0xFF1C3325),
      onPrimaryContainer:   Color(0xFFA8D9A0),
      secondary:            Color(0xFF63B94A),
      onSecondary:          Color(0xFF1A4530),
      secondaryContainer:   Color(0xFF1A3020),
      onSecondaryContainer: Color(0xFFA8D9A0),
      surface:              Color(0xFF1E1E1E),
      onSurface:            Color(0xFFECECEC),
      surfaceContainerHighest: Color(0xFF2A2A2A),
      error:                Color(0xFFEF9A9A),
      onError:              Color(0xFF1A1A1A),
      outline:              Color(0xFF3A3A3A),
      outlineVariant:       Color(0xFF2C2C2C),
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: const Color(0xFF121212),

      textTheme: GoogleFonts.poppinsTextTheme(ThemeData.dark().textTheme),

      appBarTheme: AppBarTheme(
        backgroundColor: const Color(0xFF1E1E1E),
        foregroundColor: Colors.white,
        elevation: 0,
        titleTextStyle: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w700, color: Colors.white),
        systemOverlayStyle: SystemUiOverlayStyle.light,
      ),

      cardTheme: CardThemeData(
        elevation: 0,
        color: const Color(0xFF1E1E1E),
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadius.md,
          side: const BorderSide(color: Color(0xFF2C2C2C)),
        ),
        margin: const EdgeInsets.only(bottom: 12),
      ),

      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF63B94A),
          foregroundColor: Colors.white,
          elevation: 0,
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 20),
          shape: RoundedRectangleBorder(borderRadius: AppRadius.md),
          textStyle: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w600),
        ),
      ),

      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: const Color(0xFF63B94A),
          side: const BorderSide(color: Color(0xFF63B94A), width: 1.2),
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 20),
          shape: RoundedRectangleBorder(borderRadius: AppRadius.md),
          textStyle: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w600),
        ),
      ),

      snackBarTheme: SnackBarThemeData(
        backgroundColor: const Color(0xFF2A2A2A),
        contentTextStyle: GoogleFonts.poppins(fontSize: 14, color: Colors.white),
        shape: RoundedRectangleBorder(borderRadius: AppRadius.md),
        behavior: SnackBarBehavior.floating,
      ),

      dividerTheme: const DividerThemeData(color: Color(0xFF2C2C2C), thickness: 1, space: 0),
    );
  }
}
