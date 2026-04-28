import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'screens/main_shell.dart';
import 'services/settings_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SettingsService.initialize();
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
    ),
  );
  runApp(const HermitProvApp());
}

class HermitProvApp extends StatelessWidget {
  const HermitProvApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'hermit-prov',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF0D0D0F),
        colorScheme: const ColorScheme.dark(
          surface: Color(0xFF1A1A1E),
          primary: Color(0xFFF2F2F4),
        ),
        splashColor: Colors.white.withValues(alpha: 0.04),
        highlightColor: Colors.transparent,
      ),
      home: const MainShell(),
    );
  }
}
