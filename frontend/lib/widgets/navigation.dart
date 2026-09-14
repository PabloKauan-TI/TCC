import 'package:flutter/material.dart';

class ResponsiveNavBarPage extends StatelessWidget {
  final Widget child;

  ResponsiveNavBarPage({super.key, required this.child});

  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final bool isLargeScreen = width > 800;

    return Theme(
      data: ThemeData.dark(),
      child: Scaffold(
        key: _scaffoldKey,

        // =========================
        // APP BAR
        // =========================
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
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
                const Text(
                  'Logo',
                  style: TextStyle(
                    color: Colors.green,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                if (isLargeScreen) Expanded(child: _navBarItems(context)),
              ],
            ),
          ),

          actions: const [
            Padding(
              padding: EdgeInsets.only(right: 16),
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
      ),
    );
  }

  // =========================
  // DRAWER
  // =========================

  Widget _drawer(BuildContext context) {
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          const DrawerHeader(
            child: Text(
              'Logo',
              style: TextStyle(
                color: Colors.green,
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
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
            padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
            child: Text(item.title, style: const TextStyle(fontSize: 18)),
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
    icon: Icons.devices_outlined,
  ),
  _MenuItem(
    title: 'Settings',
    route: '/settings',
    icon: Icons.settings_outlined,
  ),
];

// =========================
// PROFILE
// =========================

enum Menu { account, settings, signOut }

class _ProfileIcon extends StatelessWidget {
  const _ProfileIcon();

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<Menu>(
      icon: const Icon(Icons.person),
      offset: const Offset(0, 40),

      onSelected: (Menu item) {
        switch (item) {
          case Menu.account:
            Navigator.pushNamed(context, '/account');
            break;

          case Menu.settings:
            Navigator.pushReplacementNamed(context, '/settings');
            break;

          case Menu.signOut:
            Navigator.pushReplacementNamed(context, '/login');
            break;
        }
      },

      itemBuilder: (BuildContext context) {
        return const [
          PopupMenuItem<Menu>(value: Menu.account, child: Text('Account')),
          PopupMenuItem<Menu>(value: Menu.settings, child: Text('Settings')),
          PopupMenuItem<Menu>(value: Menu.signOut, child: Text('Sign Out')),
        ];
      },
    );
  }
}
