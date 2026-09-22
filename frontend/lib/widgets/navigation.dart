import 'package:flutter/material.dart';
import '../app_theme.dart';
import '../services/user_service.dart';

class ResponsiveNavBarPage extends StatelessWidget {
  final Widget child;

  ResponsiveNavBarPage({super.key, required this.child});

  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final bool isLargeScreen = width > 800;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      key: _scaffoldKey,

      appBar: AppBar(
        titleSpacing: 0,
        leading: isLargeScreen
            ? null
            : IconButton(
                icon: const Icon(Icons.menu),
                onPressed: () {
                  _scaffoldKey.currentState?.openDrawer();
                },
              ),

        title: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'Logo',
                style: TextStyle(
                  color: Theme.of(context).colorScheme.primary,
                  fontWeight: FontWeight.bold,
                  fontSize: 22,
                ),
              ),
              if (isLargeScreen) Expanded(child: _navBarItems(context)),
            ],
          ),
        ),

        actions: [
          // Botão para alternar tema Light / Dark
          IconButton(
            tooltip: isDark ? 'Mudar para tema claro' : 'Mudar para tema escuro',
            icon: Icon(
              isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
            ),
            onPressed: () {
              AppTheme.toggleTheme(context);
            },
          ),
          const Padding(
            padding: EdgeInsets.only(right: 16, left: 8),
            child: CircleAvatar(child: _ProfileIcon()),
          ),
        ],
      ),

      drawer: isLargeScreen ? null : _drawer(context),

      body: child,
    );
  }


  Widget _drawer(BuildContext context) {
    final primaryColor = Theme.of(context).colorScheme.primary;

    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          DrawerHeader(
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surfaceContainerHighest,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'Logo',
                  style: TextStyle(
                    color: primaryColor,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Monitoramento de Energia',
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),

          ..._menuItems.map(
            (item) => ListTile(
              leading: Icon(item.icon),
              title: Text(item.title),
              onTap: () {
                _scaffoldKey.currentState?.closeDrawer();
                Navigator.pushReplacementNamed(context, item.route);
              },
            ),
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.logout, color: Colors.redAccent),
            title: const Text('Sair', style: TextStyle(color: Colors.redAccent)),
            onTap: () async {
              _scaffoldKey.currentState?.closeDrawer();
              final userService = UserService();
              try {
                await userService.logout();
              } catch (_) {}
              if (context.mounted) {
                Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false);
              }
            },
          ),
        ],
      ),
    );
  }


  Widget _navBarItems(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: _menuItems.map((item) {
        return InkWell(
          onTap: () {
            Navigator.pushReplacementNamed(context, item.route);
          },
          borderRadius: BorderRadius.circular(8),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
            child: Text(
              item.title,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
            ),
          ),
        );
      }).toList(),
    );
  }
}


class _MenuItem {
  final String title;
  final String route;
  final IconData icon;

  const _MenuItem({
    required this.title,
    required this.route,
    required this.icon,
  });
}


const List<_MenuItem> _menuItems = [
  _MenuItem(
    title: 'Dashboard',
    route: '/dashboard',
    icon: Icons.dashboard_outlined,
  ),
  _MenuItem(
    title: 'Setores',
    route: '/setores',
    icon: Icons.business_outlined,
  ),
  _MenuItem(
    title: 'Terminais',
    route: '/terminais',
    icon: Icons.devices_outlined,
  ),
  _MenuItem(
    title: 'Aparelhos',
    route: '/aparelhos',
    icon: Icons.devices_other_outlined,
  ),
];


enum Menu { account, themeToggle, signOut }

class _ProfileIcon extends StatelessWidget {
  const _ProfileIcon();

  Future<void> _handleLogout(BuildContext context) async {
    final userService = UserService();
    try {
      await userService.logout();
    } catch (_) {
      // Mesmo com erro de rede, o token local é removido pelo UserService
    }
    if (context.mounted) {
      Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return PopupMenuButton<Menu>(
      icon: const Icon(Icons.person),
      offset: const Offset(0, 40),
      onSelected: (Menu item) async {
        switch (item) {
          case Menu.account:
            Navigator.pushNamed(context, '/account');
            break;
          case Menu.themeToggle:
            AppTheme.toggleTheme(context);
            break;
          case Menu.signOut:
            await _handleLogout(context);
            break;
        }
      },
      itemBuilder: (BuildContext context) {
        return [
          const PopupMenuItem<Menu>(value: Menu.account, child: Text('Minha Conta')),
          PopupMenuItem<Menu>(
            value: Menu.themeToggle,
            child: Text(isDark ? 'Tema Claro' : 'Tema Escuro'),
          ),
          const PopupMenuItem<Menu>(
            value: Menu.signOut,
            child: Row(
              children: [
                Icon(Icons.logout, size: 18, color: Colors.redAccent),
                SizedBox(width: 8),
                Text('Sair', style: TextStyle(color: Colors.redAccent)),
              ],
            ),
          ),
        ];
      },
    );
  }
}
