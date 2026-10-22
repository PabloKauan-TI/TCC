import 'package:flutter/material.dart';
import '../app_theme.dart';
import '../controllers/auth_controller.dart';

class ResponsiveNavBarPage extends StatefulWidget {
  final Widget child;

  const ResponsiveNavBarPage({super.key, required this.child});

  @override
  State<ResponsiveNavBarPage> createState() => _ResponsiveNavBarPageState();
}

class _ResponsiveNavBarPageState extends State<ResponsiveNavBarPage> {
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
        automaticallyImplyLeading: false,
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
                'Pulse',
                style: TextStyle(
                  color: Theme.of(context).colorScheme.primary,
                  fontWeight: FontWeight.bold,
                  fontSize: 22,
                  letterSpacing: 0.5,
                ),
              ),
              if (isLargeScreen) Expanded(child: _navBarItems(context)),
            ],
          ),
        ),
        actions: [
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
      body: widget.child,
    );
  }

  Widget _drawer(BuildContext context) {
    final theme = Theme.of(context);
    final primaryColor = theme.colorScheme.primary;
    final currentRoute = ModalRoute.of(context)?.settings.name;
    final user = AuthController.instance.currentUser;

    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          InkWell(
            onTap: () {
              _scaffoldKey.currentState?.closeDrawer();
              if (currentRoute != '/perfil') {
                Navigator.pushReplacementNamed(context, '/perfil');
              }
            },
            child: DrawerHeader(
              decoration: BoxDecoration(
                color: theme.colorScheme.surfaceContainerHighest,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Pulse',
                        style: TextStyle(
                          color: primaryColor,
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Icon(
                        Icons.account_circle_outlined,
                        color: primaryColor,
                        size: 28,
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    user?.name.isNotEmpty == true ? 'Olá, ${user!.name}' : 'Monitoramento de Energia',
                    style: TextStyle(
                      color: theme.colorScheme.onSurfaceVariant,
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Gerenciar perfil →',
                    style: TextStyle(
                      color: primaryColor,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
          ..._menuItems.map(
            (item) {
              final isSelected = currentRoute == item.route;
              return ListTile(
                leading: Icon(
                  item.icon,
                  color: isSelected ? primaryColor : null,
                ),
                title: Text(
                  item.title,
                  style: TextStyle(
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                    color: isSelected ? primaryColor : null,
                  ),
                ),
                selected: isSelected,
                onTap: () {
                  _scaffoldKey.currentState?.closeDrawer();
                  if (currentRoute != item.route) {
                    Navigator.pushReplacementNamed(context, item.route);
                  }
                },
              );
            },
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.logout, color: Colors.redAccent),
            title: const Text('Sair', style: TextStyle(color: Colors.redAccent)),
            onTap: () async {
              _scaffoldKey.currentState?.closeDrawer();
              await AuthController.instance.logout();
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
    final currentRoute = ModalRoute.of(context)?.settings.name;
    final primaryColor = Theme.of(context).colorScheme.primary;

    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: _menuItems.map((item) {
        final isSelected = currentRoute == item.route;
        return InkWell(
          onTap: () {
            if (currentRoute != item.route) {
              Navigator.pushReplacementNamed(context, item.route);
            }
          },
          borderRadius: BorderRadius.circular(8),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
            child: Text(
              item.title,
              style: TextStyle(
                fontSize: 16,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                color: isSelected ? primaryColor : null,
              ),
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
  )
];

enum Menu { profile, themeToggle, signOut }

class _ProfileIcon extends StatelessWidget {
  const _ProfileIcon();

  Future<void> _handleLogout(BuildContext context) async {
    await AuthController.instance.logout();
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
          case Menu.profile:
            final currentRoute = ModalRoute.of(context)?.settings.name;
            if (currentRoute != '/perfil') {
              Navigator.pushReplacementNamed(context, '/perfil');
            }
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
          const PopupMenuItem<Menu>(
            value: Menu.profile,
            child: Row(
              children: [
                Icon(Icons.person_outline, size: 18),
                SizedBox(width: 8),
                Text('Meu Perfil'),
              ],
            ),
          ),
          PopupMenuItem<Menu>(
            value: Menu.themeToggle,
            child: Row(
              children: [
                Icon(
                  isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
                  size: 18,
                ),
                SizedBox(width: 8),
                Text(isDark ? 'Tema Claro' : 'Tema Escuro'),
              ],
            ),
          ),
          const PopupMenuDivider(),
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
