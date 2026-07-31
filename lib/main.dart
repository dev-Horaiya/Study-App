import 'package:flutter/material.dart';
import 'screens/main_navigation_screen.dart';
import 'services/theme_controller.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  ThemeController.instance.loadSaved();
  runApp(const StudyApp());
}

class StudyApp extends StatelessWidget {
  const StudyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: ThemeController.instance.mode,
      builder: (context, mode, _) {
        return MaterialApp(
          title: 'Study App',
          debugShowCheckedModeBanner: false,
          themeMode: mode,
          theme: ThemeData(
            useMaterial3: true,
            colorSchemeSeed: const Color(0xFF3E64FF),
            brightness: Brightness.light,
            scaffoldBackgroundColor: const Color(0xFFF7F8FC),
          ),
          darkTheme: ThemeData(
            useMaterial3: true,
            colorSchemeSeed: const Color(0xFF3E64FF),
            brightness: Brightness.dark,
          ),
          home: const MainNavigationScreen(),
        );
      },
    );
  }
}
