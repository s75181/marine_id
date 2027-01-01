import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../config/theme.dart';
import '../../providers/auth_provider.dart';
import '../species/species_catalogue_screen.dart';
import '../identify/ai_identify_screen.dart';
import '../sightings/my_sightings_screen.dart';
import '../profile/profile_screen.dart';
import '../settings/settings_screen.dart';
import 'home_screen.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _index = 0;

  final _pages = const [
    HomeScreen(),
    SpeciesCatalogueScreen(),
    AiIdentifyScreen(),
    MySightingsScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    const titles = ['Home', 'Species Catalogue', 'AI Identify', 'My Sightings'];
    return Scaffold(
      appBar: AppBar(
        title: Text(titles[_index]),
        leading: Builder(
          builder: (ctx) => IconButton(
            icon: const Icon(Icons.menu),
            onPressed: () => Scaffold.of(ctx).openDrawer(),
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () {
              Navigator.push(context, MaterialPageRoute(builder: (_) => const SettingsScreen()));
            },
          ),
        ],
      ),
      body: IndexedStack(index: _index, children: _pages),
      drawer: _buildDrawer(context),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        backgroundColor: const Color(0xFF0D1B2E),
        indicatorColor: const Color(0xFF38BDF8),
        surfaceTintColor: Colors.transparent,
        elevation: 3,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home, color: Color(0xFF0B1F44)),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.grid_view_outlined),
            selectedIcon: Icon(Icons.grid_view, color: Color(0xFF0B1F44)),
            label: 'Species',
          ),
          NavigationDestination(
            icon: Icon(Icons.camera_alt_outlined),
            selectedIcon: Icon(Icons.camera_alt, color: Color(0xFF0B1F44)),
            label: 'Identify',
          ),
          NavigationDestination(
            icon: Icon(Icons.list_alt_outlined),
            selectedIcon: Icon(Icons.list_alt, color: Color(0xFF0B1F44)),
            label: 'Sightings',
          ),
        ],
      ),
    );
  }

  Widget _buildDrawer(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    return Drawer(
      backgroundColor: AppTheme.navy,
      child: ListView(
        children: [
          DrawerHeader(
            decoration: const BoxDecoration(color: AppTheme.navy),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Image.asset(
                  'assets/icons/logo.png',
                  width: 48,
                  height: 48,
                  fit: BoxFit.contain,
                ),
                const SizedBox(height: 8),
                const Text(
                  'MarineID',
                  style: TextStyle(
                    color: AppTheme.silver,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  auth.user?.name ?? 'Guest',
                  style: const TextStyle(color: AppTheme.silverDim),
                ),
              ],
            ),
          ),
          _tile(Icons.home, 'Home', 0),
          _tile(Icons.grid_view, 'Species Catalogue', 1),
          _tile(Icons.camera_alt, 'AI Identify', 2),
          _tile(Icons.list_alt, 'My Sightings', 3),
          ListTile(
            leading: const Icon(Icons.person, color: AppTheme.silver),
            title: const Text('Profile', style: TextStyle(color: AppTheme.silver)),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(context, MaterialPageRoute(builder: (_) => const ProfileScreen()));
            },
          ),
          const Divider(color: AppTheme.navyAccent),
          ListTile(
            leading: const Icon(Icons.settings, color: AppTheme.silver),
            title: const Text('Settings & About', style: TextStyle(color: AppTheme.silver)),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(context, MaterialPageRoute(builder: (_) => const SettingsScreen()));
            },
          ),
          ListTile(
            leading: const Icon(Icons.logout, color: Colors.redAccent),
            title: const Text('Logout', style: TextStyle(color: Colors.redAccent)),
            onTap: () async {
              await context.read<AuthProvider>().logout();
              if (context.mounted) {
                Navigator.pop(context);
              }
            },
          ),
        ],
      ),
    );
  }

  Widget _tile(IconData icon, String label, int index) {
    return ListTile(
      leading: Icon(icon, color: AppTheme.silver),
      title: Text(label, style: const TextStyle(color: AppTheme.silver)),
      selected: _index == index,
      selectedTileColor: AppTheme.navyLight,
      onTap: () {
        setState(() => _index = index);
        Navigator.pop(context);
      },
    );
  }
}
