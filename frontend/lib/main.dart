import 'package:flutter/material.dart';

import 'app_theme.dart';
import 'controllers/auth_controller.dart';
import 'pages/appliances_screen.dart';
import 'pages/home_screen.dart';
import 'pages/profile_screen.dart';
import 'pages/sectors_screen.dart';
import 'pages/sign_in_screen.dart';
import 'pages/terminal_dashboard_screen.dart';
import 'pages/terminals_screen.dart';
import 'templates/root_template.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Inicializa verificação de sessão
  await AuthController.instance.checkAuth();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: AppTheme.themeModeNotifier,
      builder: (context, currentMode, _) {
        final auth = AuthController.instance;

        return MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'Pulse Energy',
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: currentMode,
          initialRoute: auth.isAuthenticated ? '/dashboard' : '/login',
          routes: {
            // Login público
            '/login': (context) => const SignInScreen(),

            // Páginas protegidas com Shell Template
            '/dashboard': (context) => const RootTemplate(child: HomeScreen()),
            '/setores': (context) => const RootTemplate(child: SectorsScreen()),
            '/terminais': (context) => const RootTemplate(child: TerminalsScreen()),
            '/terminais/dashboard': (context) => const RootTemplate(child: TerminalDashboardScreen()),
            '/aparelhos': (context) => const RootTemplate(child: AppliancesScreen()),
            '/perfil': (context) => const RootTemplate(child: ProfileScreen()),
          },
        );
      },
    );
  }
}
