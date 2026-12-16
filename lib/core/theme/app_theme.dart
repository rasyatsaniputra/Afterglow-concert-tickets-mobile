import 'package:flutter/material.dart';

/// Palet final dari color scheme referensi "Afterglow Concert Tickets"
/// (docs/grilling/bagian-02-color-scheme.md) — dipakai verbatim.
///
/// Satu-satunya sumber warna aplikasi: semua layar wajib mengambil warna
/// dari `Theme.of(context)`, dilarang hardcode.
abstract final class AppPalette {
  /// CTA, highlight harga, teks fokus, selection, glowing outline.
  static const Color electricMagenta = Color(0xFFD14D91);

  /// Aksen sekunder, radial vignette panggung, gradient overlay.
  static const Color deepMagenta = Color(0xFF70264F);

  /// Background utama mode gelap (base canvas gelap).
  static const Color voidBlack = Color(0xFF0B090B);

  /// Surface kartu tiket, navbar, container, border halus (mode gelap).
  static const Color darkPlum = Color(0xFF20151D);

  /// Teks judul utama & body copy kontras tinggi (mode gelap).
  static const Color softWhite = Color(0xFFF8F0F5);

  /// Subtitle, tanggal event, placeholder, metadata (mode gelap).
  static const Color mutedGray = Color(0xFFA58D9C);

  /// Background utama mode terang.
  static const Color lightBg = Color(0xFFFAF7F9);

  /// Surface card mode terang.
  static const Color lightCard = Color(0xFFFFFFFF);

  /// Teks utama mode terang.
  static const Color lightText = Color(0xFF120C11);

  /// Teks sekunder mode terang.
  static const Color lightMuted = Color(0xFF6B5B67);
}

/// Status colors di luar role Material ColorScheme (tidak ada success/
/// warning di ColorScheme) — diakses lewat ThemeExtension agar disiplin
/// `Theme.of(context)` tetap berlaku.
class AppSemanticColors extends ThemeExtension<AppSemanticColors> {
  const AppSemanticColors({required this.success, required this.warning});

  final Color success;
  final Color warning;

  static const dark = AppSemanticColors(
    success: Color(0xFF3DD68C),
    warning: Color(0xFFF5C518),
  );

  static const light = AppSemanticColors(
    success: Color(0xFF1A7F5A),
    warning: Color(0xFF8A6D00),
  );

  @override
  AppSemanticColors copyWith({Color? success, Color? warning}) =>
      AppSemanticColors(
        success: success ?? this.success,
        warning: warning ?? this.warning,
      );

  @override
  AppSemanticColors lerp(AppSemanticColors? other, double t) {
    if (other == null) return this;
    return AppSemanticColors(
      success: Color.lerp(success, other.success, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
    );
  }
}

abstract final class AppTheme {
  static ThemeData get light => _build(_lightScheme, AppSemanticColors.light);
  static ThemeData get dark => _build(_darkScheme, AppSemanticColors.dark);

  /// Keluarga font terbundel (redesign-01, OFL — teks lisensi di
  /// `assets/fonts/`): Anton untuk display/headline dengan fallback wrap
  /// Archivo Black, JetBrains Mono untuk label kecil. Satu-satunya tempat
  /// `fontFamily` boleh muncul; widget memakai role `textTheme`.
  static const _displayFamily = 'Anton';
  static const _displayFallback = ['Archivo Black'];
  static const _monoFamily = 'JetBrains Mono';

  static const _displayStyle = TextStyle(
    fontFamily: _displayFamily,
    fontFamilyFallback: _displayFallback,
  );
  static const _monoStyle = TextStyle(fontFamily: _monoFamily);

  /// Teks isi (`body*`, `title*`, `labelLarge`) tetap font platform;
  /// hanya judul display dan label kecil yang berganti keluarga.
  static const _textTheme = TextTheme(
    displayLarge: _displayStyle,
    displayMedium: _displayStyle,
    displaySmall: _displayStyle,
    headlineLarge: _displayStyle,
    headlineMedium: _displayStyle,
    headlineSmall: _displayStyle,
    labelMedium: _monoStyle,
    labelSmall: _monoStyle,
  );

  static ThemeData _build(ColorScheme scheme, AppSemanticColors semantic) {
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      extensions: [semantic],
      textTheme: _textTheme,
      appBarTheme: AppBarTheme(
        backgroundColor: scheme.surface,
        foregroundColor: scheme.onSurface,
        elevation: 0,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        // Label CTA putih tebal 16 — lolos AA-large di atas Electric
        // Magenta (keputusan bagian 02).
        style: ElevatedButton.styleFrom(
          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        ),
      ),
    );
  }

  /// Dark mode — atmosfer default referensi.
  static ColorScheme get _darkScheme => const ColorScheme(
    brightness: Brightness.dark,
    primary: AppPalette.electricMagenta,
    onPrimary: Color(0xFFFFFFFF),
    primaryContainer: Color(0xFF461D33),
    onPrimaryContainer: AppPalette.softWhite,
    secondary: AppPalette.deepMagenta,
    onSecondary: Color(0xFFFFFFFF),
    secondaryContainer: Color(0xFF3E182D),
    onSecondaryContainer: AppPalette.softWhite,
    tertiary: AppPalette.mutedGray,
    onTertiary: AppPalette.voidBlack,
    tertiaryContainer: AppPalette.darkPlum,
    onTertiaryContainer: AppPalette.mutedGray,
    error: Color(0xFFE5484D),
    onError: AppPalette.voidBlack,
    errorContainer: Color(0xFF622225),
    onErrorContainer: AppPalette.softWhite,
    outline: Color(0xFF3D3038),
    outlineVariant: Color(0xFF31232D),
    shadow: Color(0xFF000000),
    scrim: Color(0xFF000000),
    inverseSurface: AppPalette.softWhite,
    onInverseSurface: AppPalette.lightText,
    inversePrimary: AppPalette.deepMagenta,
    surface: AppPalette.voidBlack,
    onSurface: AppPalette.softWhite,
    surfaceDim: Color(0xFF070608),
    surfaceBright: Color(0xFF171219),
    surfaceContainerLowest: Color(0xFF050405),
    surfaceContainerLow: Color(0xFF120D11),
    surfaceContainer: AppPalette.darkPlum,
    surfaceContainerHigh: Color(0xFF2A1B26),
    surfaceContainerHighest: Color(0xFF34232F),
  );

  /// Light mode — fallback/alternatif referensi.
  static ColorScheme get _lightScheme => const ColorScheme(
    brightness: Brightness.light,
    primary: AppPalette.electricMagenta,
    onPrimary: Color(0xFFFFFFFF),
    primaryContainer: Color(0xFFF9EAF2),
    onPrimaryContainer: Color(0xFF4A1837),
    secondary: AppPalette.deepMagenta,
    onSecondary: Color(0xFFFFFFFF),
    secondaryContainer: Color(0xFFEADEE4),
    onSecondaryContainer: Color(0xFF4A1837),
    tertiary: AppPalette.lightMuted,
    onTertiary: AppPalette.lightBg,
    tertiaryContainer: Color(0xFFEFE7EC),
    onTertiaryContainer: AppPalette.lightMuted,
    error: Color(0xFFC0283F),
    onError: Color(0xFFFFFFFF),
    errorContainer: Color(0xFFF1D8DD),
    onErrorContainer: Color(0xFF3F080F),
    outline: Color(0xFFE0D8DE),
    outlineVariant: Color(0xFFEDE8EC),
    shadow: Color(0xFF000000),
    scrim: Color(0xFF000000),
    inverseSurface: AppPalette.voidBlack,
    onInverseSurface: AppPalette.softWhite,
    inversePrimary: AppPalette.electricMagenta,
    surface: AppPalette.lightBg,
    onSurface: AppPalette.lightText,
    surfaceDim: Color(0xFFE8E1E6),
    surfaceBright: AppPalette.lightCard,
    surfaceContainerLowest: AppPalette.lightCard,
    surfaceContainerLow: Color(0xFFFBF8FB),
    surfaceContainer: AppPalette.lightCard,
    surfaceContainerHigh: Color(0xFFF0EAF0),
    surfaceContainerHighest: Color(0xFFEAE2E9),
  );
}
