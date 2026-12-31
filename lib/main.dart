import 'package:flutter/material.dart';

import 'screens/main_screen.dart';
import 'services/app_storage.dart';
import 'services/times_service.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final storage = AppStorage();
  runApp(
    RamanApp(
      startDark: await storage.loadDarkMode(),
      startCity: await storage.loadCity(),
    ),
  );
}

class RamanApp extends StatefulWidget {
  final bool startDark;
  final int startCity;
  final TimesService? timesService;
  final DateTime Function() clock;

  const RamanApp({
    super.key,
    this.startDark = false,
    this.startCity = 0,
    this.timesService,
    this.clock = DateTime.now,
  });

  @override
  State<RamanApp> createState() => _RamanAppState();
}

class _RamanAppState extends State<RamanApp> {
  late bool _dark = widget.startDark;
  late final TimesService _service = widget.timesService ?? TimesService();

  void _toggleDark() {
    setState(() => _dark = !_dark);
    AppStorage().saveDarkMode(_dark);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Raman',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: _dark ? ThemeMode.dark : ThemeMode.light,
      // Every page is laid out from right to left.
      builder: (context, child) =>
          Directionality(textDirection: TextDirection.rtl, child: child!),
      home: MainScreen(
        startCity: widget.startCity,
        service: _service,
        clock: widget.clock,
        onToggleDark: _toggleDark,
      ),
    );
  }
}
