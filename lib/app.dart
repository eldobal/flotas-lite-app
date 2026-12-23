import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class FlotasApp extends StatelessWidget {
  const FlotasApp({super.key, required this.router});

  final GoRouter router;

  @override
  Widget build(BuildContext context) => MaterialApp.router(
    title: 'Flotas Lite',
    theme: _theme(Brightness.light),
    darkTheme: _theme(Brightness.dark),
    locale: const Locale('es'),
    supportedLocales: const [Locale('es')],
    localizationsDelegates: GlobalMaterialLocalizations.delegates,
    routerConfig: router,
  );
}

ThemeData _theme(Brightness brightness) => ThemeData(
  colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF0B57D0), brightness: brightness),
  inputDecorationTheme: const InputDecorationTheme(border: OutlineInputBorder()),
);
