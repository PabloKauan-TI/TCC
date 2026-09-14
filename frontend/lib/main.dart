import 'package:flutter/material.dart';

import 'app_theme.dart';
import 'package:frontend/pages/appliances_screen.dart';
import 'templates/root_template.dart';
import 'pages/sign_in_screen.dart';
import 'pages/home_screen.dart';
import 'pages/terminals_screen.dart';
import 'pages/sectors_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: AppTheme.themeModeNotifier,
      builder: (context, currentMode, _) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'Meu App',
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: currentMode,
          initialRoute: '/login',
          routes: {
            // Login sem RootTemplate
            '/login': (context) => SignInScreen(),

            // Páginas com RootTemplate
            '/dashboard': (context) => const RootTemplate(child: HomeScreen()),
            '/setores': (context) => const RootTemplate(child: SectorsScreen()),
            '/terminais': (context) => const RootTemplate(child: TerminalsScreen()),
            '/aparelhos': (context) => const RootTemplate(child: AppliancesScreen()),
          },
        );
      },
    );
  }
}
