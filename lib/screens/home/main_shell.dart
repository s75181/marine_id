import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../config/theme.dart';
import '../../config/constants.dart';
import '../../providers/auth_provider.dart';
import '../../providers/identification_provider.dart';
import '../auth/login_screen.dart';
import '../identify/ai_identify_screen.dart';
import '../profile/profile_screen.dart';
import '../settings/settings_screen.dart';
import '../sightings/my_sightings_screen.dart';
import '../species/species_catalogue_screen.dart';
import 'home_screen.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _index = 0;

  final _pages = [
    const HomeScreen(),
    const SpeciesCatalogueScreen(),
    const AiIdentifyScreen(),
    const MySightingsScreen(),
    const ProfileScreen(),
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<IdentificationProvider>().loadModel();
    });
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    if (!auth.isAuthenticated) {
      return const LoginScreen();
    }

    return Scaffold(
      backgroundColor: AppTheme.black,
      appBar: AppBar(
        title: Text(_titleFor(_index)),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const SettingsScreen()),
              );
            },
          ),
        ],
      ),
      drawer: Drawer(
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              DrawerHeader(
                decoration: const BoxDecoration(color: AppTheme.navy),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.water, size: 40, color: AppTheme.silver),
                    const SizedBox(height: 12),
                    Text(AppConstants.appName,
                        style: const TextStyle(
                            color: AppTheme.white,
                            fontSize: 20,
                            fontWeight: FontWeight.w700)),
                    Text(auth.user?.name ?? auth.firebaseUser?.email ?? '',
                        style: const TextStyle(color: AppTheme.silverDim)),
                  ],
                ),
              ),
              _drawerItem(Icons.home_outlined, 'Home', 0),
              _drawerItem(Icons.grid_view_outlined, 'Species Catalogue', 1),
              _drawerItem(Icons.camera_alt_outlined, 'AI Identify', 2),
              _drawerItem(Icons.list_alt_outlined, 'My Sightings', 3),
              _drawerItem(Icons.person_outline, 'Profile', 4),
              const Divider(),
              ListTile(
                leading: const Icon(Icons.settings_outlined, color: AppTheme.silver),
                title: const Text('Settings & About',
                    style: TextStyle(color: AppTheme.silver)),
                onTap: () {
                  Navigator.pop(context);
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const SettingsScreen()),
                  );
                },
              ),
              const Spacer(),
              ListTile(
                leading: const Icon(Icons.logout, color: AppTheme.error),
                title: const Text('Logout', style: TextStyle(color: AppTheme.error)),
                onTap: () async {
                  await context.read<AuthProvider>().logout();
                  if (!mounted) return;
                  Navigator.of(context).pushAndRemoveUntil(
                    MaterialPageRoute(builder: (_) => const LoginScreen()),
                        (_) => false,
                  );
                },
              ),
            ],
          ),
        ),
      ),
      body: IndexedStack(index: _index, children: _pages),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _index,
        onTap: (i) => setState(() => _index = i),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home_outlined), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.grid_view), label: 'Species'),
          BottomNavigationBarItem(icon: Icon(Icons.camera_alt_outlined), label: 'Identify'),
          BottomNavigationBarItem(icon: Icon(Icons.list_alt), label: 'Sightings'),
          BottomNavigationBarItem(icon: Icon(Icons.person_outline), label: 'Profile'),
        ],
      ),
    );
  }

  String _titleFor(int i) {
    switch (i) {
      case 0:
        return 'MarineID';
      case 1:
        return 'Species Catalogue';
      case 2:
        return 'AI Identify';
      case 3:
        return 'My Sightings';
      case 4:
        return 'Profile';
      default:
        return 'MarineID';
    }
  }

  Widget _drawerItem(IconData icon, String label, int index) {
    final selected = _index == index;
    return ListTile(
      leading: Icon(icon, color: selected ? AppTheme.white : AppTheme.silver),
      title: Text(label,
          style: TextStyle(
              color: selected ? AppTheme.white : AppTheme.silver,
              fontWeight: selected ? FontWeight.w600 : FontWeight.w400)),
      selected: selected,
      selectedTileColor: AppTheme.navyAccent.withOpacity(0.4),
      onTap: () {
        setState(() => _index = index);
        Navigator.pop(context);
      },
    );
  }
}

