import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

/// El tema de la app: tipografía, formas y componentes. Lo que va sobre el mapa usa `MapColors`.
ThemeData appTheme(Brightness brightness) {
  final colors = ColorScheme.fromSeed(seedColor: const Color(0xFF0B57D0), brightness: brightness);
  const radius = BorderRadius.all(Radius.circular(12));
  const shape = RoundedRectangleBorder(borderRadius: radius);
  // Mínimo 48 de alto para el dedo. El ancho no se fuerza: hay botones al final de filas y diálogos.
  const button = ButtonStyle(
    shape: WidgetStatePropertyAll(shape),
    minimumSize: WidgetStatePropertyAll(Size(64, 48)),
  );

  return ThemeData(
    colorScheme: colors,
    typography: Typography.material2025(platform: defaultTargetPlatform, colorScheme: colors),
    // Solo ajustes: el tamaño y el color los pone la tipografía.
    textTheme: const TextTheme(
      headlineMedium: TextStyle(fontWeight: FontWeight.w700),
      titleLarge: TextStyle(fontWeight: FontWeight.w600),
      // Título y resto de las filas. Sin separación extra entre letras, que en la fuente de iOS se nota.
      bodyLarge: TextStyle(fontWeight: FontWeight.w500, letterSpacing: 0),
      bodyMedium: TextStyle(letterSpacing: 0),
    ),
    appBarTheme: const AppBarTheme(centerTitle: false),
    filledButtonTheme: const FilledButtonThemeData(style: button),
    outlinedButtonTheme: const OutlinedButtonThemeData(style: button),
    textButtonTheme: const TextButtonThemeData(style: button),
    segmentedButtonTheme: const SegmentedButtonThemeData(
      style: ButtonStyle(shape: WidgetStatePropertyAll(shape)),
    ),
    inputDecorationTheme: const InputDecorationTheme(
      border: OutlineInputBorder(borderRadius: radius),
    ),
    listTileTheme: const ListTileThemeData(minVerticalPadding: 12),
    dividerTheme: DividerThemeData(color: colors.outlineVariant),
    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(16))),
    ),
    dialogTheme: const DialogThemeData(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(20))),
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
    ),
    snackBarTheme: const SnackBarThemeData(behavior: SnackBarBehavior.floating, shape: shape),
  );
}
