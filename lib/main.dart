import 'package:flutter/material.dart';
import 'services/energy_storage_service.dart';
import 'theme/app_theme.dart';
import 'views/home_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final storageService = await EnergyStorageService.init();
  runApp(WattWatchApp(storageService: storageService));
}

class WattWatchApp extends StatefulWidget {
  final EnergyStorageService storageService;

  const WattWatchApp({super.key, required this.storageService});

  @override
  State<WattWatchApp> createState() => _WattWatchAppState();
}

class _WattWatchAppState extends State<WattWatchApp> {
  late bool _isDarkMode;

  @override
  void initState() {
    super.initState();
    _isDarkMode = widget.storageService.loadDarkMode();
  }

  void _toggleTheme(bool isDark) {
    setState(() {
      _isDarkMode = isDark;
    });
    widget.storageService.saveDarkMode(isDark);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'WattWatch',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: _isDarkMode ? ThemeMode.dark : ThemeMode.light,
      home: HomeScreen(
        storageService: widget.storageService,
        onToggleTheme: _toggleTheme,
        isDarkMode: _isDarkMode,
      ),
    );
  }
}
