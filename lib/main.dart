import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:southsea_cinema/constants.dart';
import 'package:southsea_cinema/database/cinema_db.dart';
import 'package:southsea_cinema/views/basket_view.dart';
import 'package:southsea_cinema/views/home_view.dart';
import 'package:southsea_cinema/views/settings_view.dart';

const prefLightMode = 'cinema_light_mode';

void main() {
  runApp(isSupportedPlatform()
      ? const SouthseaCinemaApp()
      : const UnsupportedPlatformApp());
}

class SouthseaCinemaApp extends StatefulWidget {
  const SouthseaCinemaApp({super.key, this.database});

  final CinemaDatabase? database;

  @override
  State<SouthseaCinemaApp> createState() => _SouthseaCinemaAppState();
}

class _SouthseaCinemaAppState extends State<SouthseaCinemaApp> {
  SharedPreferencesAsync get _prefs => SharedPreferencesAsync();
  ThemeMode _mode = ThemeMode.dark;
  late final Future<void> _themeLoad;

  @override
  void initState() {
    super.initState();
    _themeLoad = _loadTheme();
  }

  Future<void> _loadTheme() async {
    try {
      final light = await _prefs.getBool(prefLightMode) ?? false;
      if (mounted && light) setState(() => _mode = ThemeMode.light);
    } catch (_) {
      // The original dark theme remains available if preferences cannot load.
    }
  }

  Future<void> _setLightMode(bool light) async {
    await _themeLoad;
    await _prefs.setBool(prefLightMode, light);
    if (mounted) {
      setState(() => _mode = light ? ThemeMode.light : ThemeMode.dark);
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: appTitle,
      debugShowCheckedModeBanner: false,
      themeMode: _mode,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: cinemaBrand),
        appBarTheme: const AppBarTheme(
            titleTextStyle: TextStyle(
          color: cinemaBackground,
          fontSize: 18,
          fontWeight: FontWeight.bold,
        )),
      ),
      darkTheme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: cinemaBackground,
        colorScheme: ColorScheme.fromSeed(
          brightness: Brightness.dark,
          seedColor: cinemaBrand,
          primary: cinemaBrand,
          surface: cinemaSurface,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: cinemaSurface,
          iconTheme: IconThemeData(color: cinemaBrand),
          titleTextStyle: cinemaHeaderStyle,
          elevation: 0,
        ),
      ),
      initialRoute: '/',
      routes: {
        '/': (context) => const HomeView(),
        '/basket': (context) => BasketView(database: widget.database),
        '/settings': (context) => SettingsView(
              onLightModeChanged: _setLightMode,
            ),
      },
    );
  }
}

bool isSupportedPlatform() =>
    !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

class UnsupportedPlatformApp extends StatelessWidget {
  const UnsupportedPlatformApp({super.key});

  @override
  Widget build(BuildContext context) => const MaterialApp(
        home: Scaffold(
          body: Center(
              child: Text(
                  'Run Southsea Cinema on an Android emulator or device.')),
        ),
      );
}
