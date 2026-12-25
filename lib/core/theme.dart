import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

/// Verde de la señalética de carreteras: el color de la app.
const roadGreen = Color(0xFF00704A);

/// El tema de la app: paleta, tipografía, formas y componentes. Lo que va sobre el mapa usa `MapColors`.
ThemeData appTheme(Brightness brightness) {
  final light = brightness == Brightness.light;
  final colors = light ? _light : _dark;
  // Las tarjetas se separan del fondo por color, no por sombra.
  final card = light ? colors.surfaceContainerLowest : colors.surfaceContainerLow;
  const radius = BorderRadius.all(Radius.circular(14));
  const shape = RoundedRectangleBorder(borderRadius: radius);
  // Mínimo 48 de alto para el dedo. El ancho no se fuerza: hay botones al final de filas y diálogos.
  const button = ButtonStyle(
    shape: WidgetStatePropertyAll(shape),
    minimumSize: WidgetStatePropertyAll(Size(64, 48)),
  );
  // La fuente de iOS necesita las letras más juntas en tamaños de lectura; la de Android, no.
  final tight = defaultTargetPlatform == TargetPlatform.iOS ? -0.3 : 0.0;
  OutlineInputBorder field(Color color, [double width = 1]) => OutlineInputBorder(
    borderRadius: radius,
    borderSide: BorderSide(color: color, width: width),
  );

  return ThemeData(
    colorScheme: colors,
    scaffoldBackgroundColor: colors.surface,
    typography: Typography.material2025(platform: defaultTargetPlatform, colorScheme: colors),
    // Solo ajustes: el resto lo pone la tipografía.
    textTheme: TextTheme(
      displaySmall: const TextStyle(fontWeight: FontWeight.w700, letterSpacing: -1, height: 1),
      headlineLarge: const TextStyle(fontWeight: FontWeight.w800, letterSpacing: -0.5),
      headlineSmall: const TextStyle(fontWeight: FontWeight.w700, letterSpacing: -0.3),
      titleLarge: const TextStyle(fontSize: 24, fontWeight: FontWeight.w700, letterSpacing: -0.4),
      titleMedium: TextStyle(fontWeight: FontWeight.w600, letterSpacing: tight),
      bodyLarge: TextStyle(fontWeight: FontWeight.w500, letterSpacing: tight),
      bodyMedium: TextStyle(letterSpacing: tight),
      bodySmall: TextStyle(letterSpacing: tight),
      labelLarge: TextStyle(fontWeight: FontWeight.w600, letterSpacing: tight),
      labelMedium: TextStyle(letterSpacing: tight),
      labelSmall: TextStyle(letterSpacing: tight),
    ),
    appBarTheme: const AppBarTheme(centerTitle: false, scrolledUnderElevation: 0),
    cardTheme: CardThemeData(
      color: card,
      elevation: 0,
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(18))),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: button.copyWith(minimumSize: const WidgetStatePropertyAll(Size(64, 52))),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: button.copyWith(
        side: WidgetStateProperty.resolveWith(
          (states) => BorderSide(
            color: states.contains(WidgetState.disabled) ? colors.outlineVariant : colors.outline,
          ),
        ),
      ),
    ),
    textButtonTheme: const TextButtonThemeData(style: button),
    segmentedButtonTheme: SegmentedButtonThemeData(
      style: ButtonStyle(
        shape: const WidgetStatePropertyAll(shape),
        side: WidgetStatePropertyAll(BorderSide(color: colors.outlineVariant)),
        backgroundColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected) ? colors.primaryContainer : card,
        ),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: card,
      prefixIconColor: colors.onSurfaceVariant,
      enabledBorder: field(colors.outline),
      focusedBorder: field(colors.primary, 2),
      errorBorder: field(colors.error),
      focusedErrorBorder: field(colors.error, 2),
      border: field(colors.outline),
    ),
    listTileTheme: const ListTileThemeData(
      minVerticalPadding: 14,
      contentPadding: EdgeInsets.only(left: 14, right: 10),
      horizontalTitleGap: 14,
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: card,
      surfaceTintColor: Colors.transparent,
      indicatorColor: colors.primaryContainer,
      iconTheme: WidgetStateProperty.resolveWith(
        (states) => IconThemeData(
          color: states.contains(WidgetState.selected)
              ? colors.onPrimaryContainer
              : colors.onSurfaceVariant,
        ),
      ),
    ),
    badgeTheme: BadgeThemeData(backgroundColor: colors.error, textColor: colors.onError),
    dividerTheme: DividerThemeData(color: colors.outlineVariant),
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: colors.primary,
      foregroundColor: colors.onPrimary,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(18))),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: card,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(24))),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: card,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
    ),
    snackBarTheme: const SnackBarThemeData(behavior: SnackBarBehavior.floating, shape: shape),
  );
}

final _light = ColorScheme.fromSeed(
  seedColor: roadGreen,
  dynamicSchemeVariant: DynamicSchemeVariant.fidelity,
  primary: roadGreen,
  onPrimary: Colors.white,
  primaryContainer: const Color(0xFFCFE9DC),
  onPrimaryContainer: const Color(0xFF00382A),
  secondaryContainer: const Color(0xFFCFE9DC),
  onSecondaryContainer: const Color(0xFF00382A),
  tertiary: const Color(0xFF6A1B9A),
  tertiaryContainer: const Color(0xFFF1E3F8),
  onTertiaryContainer: const Color(0xFF4A1070),
  error: const Color(0xFFC62828),
  onError: Colors.white,
  errorContainer: const Color(0xFFFBE3E1),
  onErrorContainer: const Color(0xFF7A1414),
  surface: const Color(0xFFF0F4F1),
  onSurface: const Color(0xFF13211B),
  onSurfaceVariant: const Color(0xFF4C5B53),
  surfaceContainerLowest: Colors.white,
  surfaceContainerLow: const Color(0xFFF7FAF8),
  surfaceContainer: const Color(0xFFEAF0EC),
  surfaceContainerHigh: const Color(0xFFE4EBE7),
  surfaceContainerHighest: const Color(0xFFDDE5E0),
  outline: const Color(0xFF7C8B83),
  outlineVariant: const Color(0xFFD3DCD7),
);

final _dark = ColorScheme.fromSeed(
  seedColor: roadGreen,
  brightness: Brightness.dark,
  dynamicSchemeVariant: DynamicSchemeVariant.fidelity,
  primary: const Color(0xFF6FD3A8),
  onPrimary: const Color(0xFF00382A),
  primaryContainer: const Color(0xFF00513A),
  onPrimaryContainer: const Color(0xFFCFF3E1),
  secondaryContainer: const Color(0xFF00513A),
  onSecondaryContainer: const Color(0xFFCFF3E1),
  tertiary: const Color(0xFFD9A6EE),
  tertiaryContainer: const Color(0xFF43205A),
  onTertiaryContainer: const Color(0xFFF1DAFB),
  error: const Color(0xFFFF8A80),
  onError: const Color(0xFF4A0A0A),
  errorContainer: const Color(0xFF5A1613),
  onErrorContainer: const Color(0xFFFFDAD6),
  surface: const Color(0xFF0C1411),
  onSurface: const Color(0xFFE3EBE6),
  onSurfaceVariant: const Color(0xFFA9B8B0),
  surfaceContainerLowest: const Color(0xFF08100D),
  surfaceContainerLow: const Color(0xFF16211C),
  surfaceContainer: const Color(0xFF1A2621),
  surfaceContainerHigh: const Color(0xFF212E28),
  surfaceContainerHighest: const Color(0xFF2B3933),
  outline: const Color(0xFF7F8F87),
  outlineVariant: const Color(0xFF2F3D37),
);
