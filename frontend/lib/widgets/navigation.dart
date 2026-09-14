import 'package:flutter/material.dart';
import '../app_theme.dart';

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

      // =========================
      // APP BAR
      // =========================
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

      // =========================
      // DRAWER MOBILE
      // =========================
      drawer: isLargeScreen ? null : _drawer(context),

      // =========================
      // PÁGINA ATUAL
      // =========================
      body: child,
    );
  }

  // =========================
  // DRAWER
  // =========================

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
        ],
      ),
    );
  }

  // =========================
  // NAVBAR DESKTOP
  // =========================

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

// =========================
// MENU ITEM
// =========================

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

// =========================
// ROTAS DO MENU
// =========================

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

// =========================
// PROFILE
// =========================

enum Menu { account, themeToggle, signOut }

class _ProfileIcon extends StatelessWidget {
  const _ProfileIcon();

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return PopupMenuButton<Menu>(
      icon: const Icon(Icons.person),
      offset: const Offset(0, 40),
      onSelected: (Menu item) {
        switch (item) {
          case Menu.account:
            Navigator.pushNamed(context, '/account');
            break;
          case Menu.themeToggle:
            AppTheme.toggleTheme(context);
            break;
          case Menu.signOut:
            Navigator.pushReplacementNamed(context, '/login');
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
          const PopupMenuItem<Menu>(value: Menu.signOut, child: Text('Sair')),
        ];
      },
    );
  }
}
