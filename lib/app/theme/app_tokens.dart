import 'package:flutter/material.dart';

/// Identitas brand aplikasi — selaras dengan website Bikin Toko ON.
abstract final class AppBrand {
  static const appName = 'Bikin Toko ON';
  static const baseDomain = 'bikintokoon.my.id';
}

/// Palet warna resmi Bikin Toko ON (diekstrak dari desain website).
/// Dipakai oleh [AppTheme]; widget fitur tetap mengakses lewat `context.colors`.
abstract final class AppColors {
  // Light — warm paper canvas + tinta hitam + merah stempel + biru cobalt
  static const creamCanvas = Color(0xFFF7F3E8);
  static const surfaceWhite = Color(0xFFFFFFFF);
  static const surfaceWarm = Color(0xFFEFEADF);
  static const stampRed = Color(0xFFC93B2B);
  static const stampRedSoft = Color(0xFFFDECE9);
  static const cobaltBlue = Color(0xFF1D4ED8);
  static const cobaltBlueSoft = Color(0xFFDBEAFE);
  static const inkBlack = Color(0xFF18181B);
  static const stoneMuted = Color(0xFF57534E);
  static const warmBorder = Color(0xFFD6D1C4);

  // Dark — charcoal hangat dengan aksen identik
  static const darkCanvas = Color(0xFF141311);
  static const darkSurface = Color(0xFF1E1C19);
  static const darkSurfaceElevated = Color(0xFF282521);
  static const darkStampRed = Color(0xFFE05242);
  static const darkStampRedSoft = Color(0xFF3D1D1A);
  static const darkCobaltBlue = Color(0xFF3B82F6);
  static const darkCobaltBlueSoft = Color(0xFF172554);
  static const darkBorder = Color(0xFF3A3630);
  static const darkMuted = Color(0xFFA8A29E);
}

/// Design token: angka jarak, radius, dan durasi yang dipakai konsisten di
/// seluruh UI. Ubah di sini, seluruh aplikasi ikut berubah.
///
/// Contoh: `const SizedBox(height: AppSpacing.md)`,
/// `EdgeInsets.all(AppSpacing.lg)`.
abstract final class AppSpacing {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 16;
  static const double lg = 24;
  static const double xl = 32;
}

abstract final class AppRadius {
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
}

abstract final class AppDurations {
  static const fast = Duration(milliseconds: 150);
  static const normal = Duration(milliseconds: 250);

  /// Jeda debounce untuk input pencarian.
  static const debounce = Duration(milliseconds: 400);
}
