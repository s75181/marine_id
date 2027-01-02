import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../../config/theme.dart';
import '../../providers/auth_provider.dart';
import '../../providers/identification_provider.dart';
import '../auth/login_screen.dart';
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
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<IdentificationProvider>().loadModel();
    });
  }

  @override
  Widget build(BuildContext context) {
    const titles = ['Home', 'Species Catalogue', 'AI Identify', 'My Sightings'];
    return Scaffold(
      appBar: AppBar(
        title: Text(
          titles[_index],
          style: GoogleFonts.fraunces(fontSize: 18, fontWeight: FontWeight.w600),
        ),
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
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return GoogleFonts.fraunces(
            fontSize: 12,
            fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
            color: selected ? const Color(0xFF38BDF8) : const Color(0xFF94A3B8),
          );
        }),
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

  TextStyle _item(Color color) => GoogleFonts.fraunces(
    color: color,
    fontSize: 16,
    fontWeight: FontWeight.w600,
  );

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
                Text(
                  'MarineID',
                  style: GoogleFonts.fraunces(
                    color: AppTheme.white,
                    fontSize: 22,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  auth.user?.name ?? 'Guest',
                  style: GoogleFonts.dmSans(color: AppTheme.silverDim, fontSize: 13),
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
            title: Text('Profile', style: _item(AppTheme.silver)),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(context, MaterialPageRoute(builder: (_) => const ProfileScreen()));
            },
          ),
          const Divider(color: AppTheme.navyAccent),
          ListTile(
            leading: const Icon(Icons.settings, color: AppTheme.silver),
            title: Text('Settings & About', style: _item(AppTheme.silver)),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(context, MaterialPageRoute(builder: (_) => const SettingsScreen()));
            },
          ),
          ListTile(
            leading: const Icon(Icons.logout, color: Colors.redAccent),
            title: Text('Logout', style: _item(Colors.redAccent)),
            onTap: () async {
              await context.read<AuthProvider>().logout();
              if (!context.mounted) return;
              Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(builder: (_) => const LoginScreen()),
                    (_) => false,
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _tile(IconData icon, String label, int index) {
    final selected = _index == index;
    final color = selected ? const Color(0xFF38BDF8) : AppTheme.silver;
    return ListTile(
      leading: Icon(icon, color: color),
      title: Text(label, style: _item(color)),
      selected: selected,
      selectedTileColor: const Color(0xFF123A5A),
      onTap: () {
        setState(() => _index = index);
        Navigator.pop(context);
      },
    );
  }
}