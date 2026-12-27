import 'package:flutter/material.dart';

import 'package:flutter_antigravity_starter_pack/app/theme/app_tokens.dart';

/// Tema Material 3 aplikasi — identik dengan desain website **Bikin Toko ON**:
/// latar kertas krem hangat, kartu putih ber-outline tegas, aksen merah
/// stempel (`primary`), dan biru cobalt (`secondary`).
abstract final class AppTheme {
  static const seedColor = AppColors.stampRed;

  static ThemeData light() => _build(Brightness.light);
  static ThemeData dark() => _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) {
    final isLight = brightness == Brightness.light;

    final colors = isLight
        ? const ColorScheme(
            brightness: Brightness.light,
            primary: AppColors.stampRed,
            onPrimary: Colors.white,
            primaryContainer: AppColors.stampRedSoft,
            onPrimaryContainer: AppColors.stampRed,
            secondary: AppColors.cobaltBlue,
            onSecondary: Colors.white,
            secondaryContainer: AppColors.cobaltBlueSoft,
            onSecondaryContainer: AppColors.cobaltBlue,
            tertiary: AppColors.inkBlack,
            onTertiary: Colors.white,
            error: Color(0xFFB91C1C),
            onError: Colors.white,
            surface: AppColors.surfaceWhite,
            onSurface: AppColors.inkBlack,
            surfaceContainerLowest: AppColors.surfaceWhite,
            surfaceContainerLow: AppColors.creamCanvas,
            surfaceContainer: AppColors.surfaceWarm,
            surfaceContainerHigh: Color(0xFFE7E1D3),
            surfaceContainerHighest: Color(0xFFDFD8C8),
            onSurfaceVariant: AppColors.stoneMuted,
            outline: AppColors.inkBlack,
            outlineVariant: AppColors.warmBorder,
            shadow: Colors.black,
            scrim: Colors.black,
            inverseSurface: AppColors.inkBlack,
            onInverseSurface: AppColors.creamCanvas,
            inversePrimary: AppColors.darkStampRed,
          )
        : const ColorScheme(
            brightness: Brightness.dark,
            primary: AppColors.darkStampRed,
            onPrimary: Colors.white,
            primaryContainer: AppColors.darkStampRedSoft,
            onPrimaryContainer: Color(0xFFFFD8D3),
            secondary: AppColors.darkCobaltBlue,
            onSecondary: Colors.white,
            secondaryContainer: AppColors.darkCobaltBlueSoft,
            onSecondaryContainer: Color(0xFFBFDBFE),
            tertiary: AppColors.creamCanvas,
            onTertiary: AppColors.inkBlack,
            error: Color(0xFFF87171),
            onError: AppColors.inkBlack,
            surface: AppColors.darkSurface,
            onSurface: AppColors.creamCanvas,
            surfaceContainerLowest: AppColors.darkCanvas,
            surfaceContainerLow: AppColors.darkSurface,
            surfaceContainer: AppColors.darkSurfaceElevated,
            surfaceContainerHigh: Color(0xFF322F29),
            surfaceContainerHighest: Color(0xFF3D3932),
            onSurfaceVariant: AppColors.darkMuted,
            outline: AppColors.darkMuted,
            outlineVariant: AppColors.darkBorder,
            shadow: Colors.black,
            scrim: Colors.black,
            inverseSurface: AppColors.creamCanvas,
            onInverseSurface: AppColors.inkBlack,
            inversePrimary: AppColors.stampRed,
          );

    final scaffoldBg = isLight ? AppColors.creamCanvas : AppColors.darkCanvas;
    final cardBorderColor = isLight
        ? AppColors.warmBorder
        : AppColors.darkBorder;
    final roundedMd = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppRadius.md),
    );
    final roundedLg = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppRadius.lg),
      side: BorderSide(color: cardBorderColor, width: 1.2),
    );

    final baseTextTheme = ThemeData(brightness: brightness).textTheme;
    final textTheme = baseTextTheme.copyWith(
      headlineSmall: baseTextTheme.headlineSmall?.copyWith(
        fontWeight: FontWeight.w800,
        letterSpacing: -0.5,
        color: colors.onSurface,
      ),
      titleLarge: baseTextTheme.titleLarge?.copyWith(
        fontWeight: FontWeight.w800,
        letterSpacing: -0.3,
        color: colors.onSurface,
      ),
      titleMedium: baseTextTheme.titleMedium?.copyWith(
        fontWeight: FontWeight.w700,
        color: colors.onSurface,
      ),
      labelLarge: baseTextTheme.labelLarge?.copyWith(
        fontWeight: FontWeight.w700,
      ),
    );

    return ThemeData(
      colorScheme: colors,
      useMaterial3: true,
      scaffoldBackgroundColor: scaffoldBg,
      textTheme: textTheme,
      appBarTheme: AppBarTheme(
        centerTitle: false,
        backgroundColor: scaffoldBg,
        foregroundColor: colors.onSurface,
        elevation: 0,
        scrolledUnderElevation: 0,
        titleTextStyle: textTheme.titleLarge,
        shape: Border(bottom: BorderSide(color: cardBorderColor, width: 1)),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: colors.surface,
        elevation: 0,
        indicatorColor: colors.primaryContainer,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return TextStyle(
            fontSize: 12,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            color: selected ? colors.primary : colors.onSurfaceVariant,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(
            color: selected ? colors.primary : colors.onSurfaceVariant,
          );
        }),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: colors.surface,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: BorderSide(color: cardBorderColor, width: 1.2),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: BorderSide(color: cardBorderColor, width: 1.2),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: BorderSide(color: colors.outline, width: 1.6),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: BorderSide(color: colors.error, width: 1.4),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: colors.primary,
          foregroundColor: colors.onPrimary,
          minimumSize: const Size.fromHeight(48),
          elevation: 0,
          shape: roundedMd,
          textStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: colors.onSurface,
          backgroundColor: colors.surface,
          minimumSize: const Size.fromHeight(48),
          side: BorderSide(color: colors.outline, width: 1.4),
          shape: roundedMd,
          textStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
        ),
      ),
      chipTheme: ChipThemeData(
        shape: const StadiumBorder(),
        side: BorderSide(color: cardBorderColor),
        backgroundColor: colors.surface,
        selectedColor: colors.tertiary,
        labelStyle: TextStyle(
          color: colors.onSurface,
          fontWeight: FontWeight.w600,
        ),
        secondaryLabelStyle: TextStyle(
          color: colors.onTertiary,
          fontWeight: FontWeight.w700,
        ),
      ),
      cardTheme: CardThemeData(
        color: colors.surface,
        elevation: 0,
        shape: roundedLg,
        margin: EdgeInsets.zero,
      ),
      dividerTheme: DividerThemeData(color: cardBorderColor, thickness: 1),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: colors.inverseSurface,
        contentTextStyle: TextStyle(color: colors.onInverseSurface),
        shape: roundedMd,
      ),
      listTileTheme: const ListTileThemeData(
        contentPadding: EdgeInsets.symmetric(horizontal: AppSpacing.md),
      ),
    );
  }
}
