import 'package:flutter/material.dart';
import '../controllers/auth_controller.dart';
import '../widgets/navigation.dart';

class RootTemplate extends StatelessWidget {
  final Widget child;

  const RootTemplate({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final authController = AuthController.instance;

    return ListenableBuilder(
      listenable: authController,
      builder: (context, _) {
        if (authController.isCheckingAuth) {
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(),
            ),
          );
        }

        if (!authController.isAuthenticated) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (context.mounted) {
              Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false);
            }
          });
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(),
            ),
          );
        }

        return ResponsiveNavBarPage(child: child);
      },
    );
  }
}
