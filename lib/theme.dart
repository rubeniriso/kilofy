import 'package:flutter/material.dart';

/// Seed for the Material 3 scheme in both brightnesses.
const appSeed = Color(0xFF1565C0);

/// Corner radii shared by cards, tiles and buttons.
abstract final class AppRadius {
  static const hero = 28.0;
  static const card = 20.0;
  static const tile = 14.0;
}

ThemeData buildAppTheme(Brightness brightness) {
  final scheme = ColorScheme.fromSeed(
    seedColor: appSeed,
    brightness: brightness,
  );
  final base = ThemeData(useMaterial3: true, colorScheme: scheme);
  final text = base.textTheme;
  const bigButton = WidgetStatePropertyAll(Size(64, 52));
  final bigButtonText = WidgetStatePropertyAll(
    text.labelLarge?.copyWith(fontSize: 16, fontWeight: FontWeight.w600),
  );

  return base.copyWith(
    scaffoldBackgroundColor: scheme.surface,
    textTheme: text.copyWith(
      headlineMedium: text.headlineMedium?.copyWith(
        fontWeight: FontWeight.w600,
        letterSpacing: -0.4,
      ),
      headlineSmall: text.headlineSmall?.copyWith(
        fontWeight: FontWeight.w600,
        letterSpacing: -0.3,
      ),
      titleLarge: text.titleLarge?.copyWith(fontWeight: FontWeight.w600),
      titleMedium: text.titleMedium?.copyWith(fontWeight: FontWeight.w600),
    ),
    appBarTheme: AppBarTheme(
      centerTitle: true,
      backgroundColor: scheme.surface,
      surfaceTintColor: Colors.transparent,
      scrolledUnderElevation: 0,
      titleTextStyle: text.titleMedium?.copyWith(
        color: scheme.onSurface,
        fontWeight: FontWeight.w500,
      ),
    ),
    cardTheme: CardThemeData(
      elevation: 0,
      color: scheme.surfaceContainerLowest,
      surfaceTintColor: Colors.transparent,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.card),
        side: BorderSide(color: scheme.outlineVariant),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: ButtonStyle(
        minimumSize: bigButton,
        textStyle: bigButtonText,
        shape: const WidgetStatePropertyAll(StadiumBorder()),
      ),
    ),
    outlinedButtonTheme: const OutlinedButtonThemeData(
      style: ButtonStyle(
        minimumSize: WidgetStatePropertyAll(Size(64, 48)),
        shape: WidgetStatePropertyAll(StadiumBorder()),
      ),
    ),
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: scheme.primary,
      foregroundColor: scheme.onPrimary,
      elevation: 2,
      extendedTextStyle: text.labelLarge?.copyWith(
        fontSize: 16,
        fontWeight: FontWeight.w600,
      ),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
    ),
    chipTheme: base.chipTheme.copyWith(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ),
    segmentedButtonTheme: SegmentedButtonThemeData(
      style: ButtonStyle(
        shape: WidgetStatePropertyAll(
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        ),
      ),
    ),
    drawerTheme: DrawerThemeData(
      backgroundColor: scheme.surfaceContainerLow,
      surfaceTintColor: Colors.transparent,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.horizontal(right: Radius.circular(28)),
      ),
    ),
    listTileTheme: const ListTileThemeData(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(AppRadius.tile)),
      ),
    ),
    dividerTheme: DividerThemeData(color: scheme.outlineVariant),
    // Undo bars can be closed with the X or swiped away sideways.
    snackBarTheme: const SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      showCloseIcon: true,
      dismissDirection: DismissDirection.horizontal,
    ),
  );
}

/// Warm-up sets wear amber so they never read as working sets.
abstract final class WarmupPalette {
  static Color background(Brightness brightness) =>
      brightness == Brightness.dark
      ? const Color(0xFF4A3500)
      : const Color(0xFFFFE7B0);

  static Color foreground(Brightness brightness) =>
      brightness == Brightness.dark
      ? const Color(0xFFFFDE9C)
      : const Color(0xFF4A3300);

  /// Amber for text and icons straight on a surface: at least 4.5:1.
  static Color text(Brightness brightness) => brightness == Brightness.dark
      ? const Color(0xFFE0B54A)
      : const Color(0xFF7A5600);

  static Color border(Brightness brightness) => brightness == Brightness.dark
      ? const Color(0xFFE0B54A)
      : const Color(0xFFB8860B);
}
