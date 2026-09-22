import 'package:flutter/material.dart';

import '../services/api.dart';
import '../widgets/navigation.dart';

class RootTemplate extends StatelessWidget {
  final Widget child;

  const RootTemplate({super.key, required this.child});

  Future<bool> _checkAuth() async {
    final token = await ApiClient().storage.read(key: 'auth_token');
    return token != null && token.isNotEmpty;
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<bool>(
      future: _checkAuth(),
      builder: (context, snapshot) {
        // Enquanto verifica o token no armazenamento
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(),
            ),
          );
        }

        final isAuthenticated = snapshot.data ?? false;

        // Se NÃO estiver autenticado, bloqueia e redireciona imediatamente para o login
        if (!isAuthenticated) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false);
          });
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(),
            ),
          );
        }

        // Se estiver autenticado, exibe a página protegida
        return ResponsiveNavBarPage(child: child);
      },
    );
  }
}
