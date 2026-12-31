import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../config/theme.dart';
import '../../config/constants.dart';
import '../../providers/auth_provider.dart';
import '../../providers/species_provider.dart';
import '../../providers/sighting_provider.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final auth = context.read<AuthProvider>();
      context.read<SpeciesProvider>().loadSpecies();
      if (auth.firebaseUser != null) {
        context.read<SightingProvider>().loadSightings(auth.firebaseUser!.uid);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final species = context.watch<SpeciesProvider>();
    final sightings = context.watch<SightingProvider>();
    final name = auth.user?.name ?? auth.firebaseUser?.displayName ?? 'Explorer';

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Text('Welcome, $name',
            style: Theme.of(context).textTheme.headlineMedium),
        const SizedBox(height: 6),
        Text(AppConstants.sdgInfo,
            style: Theme.of(context).textTheme.bodyMedium),
        const SizedBox(height: 24),
        Row(
          children: [
            Expanded(
              child: _StatCard(
                icon: Icons.grid_view,
                label: 'Species',
                value: '${species.allSpecies.length}',
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _StatCard(
                icon: Icons.list_alt,
                label: 'My Sightings',
                value: '${sightings.sightings.length}',
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _StatCard(
                icon: Icons.smart_toy_outlined,
                label: 'AI Species',
                value: '${species.aiSupportedSpecies.length}',
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _StatCard(
                icon: Icons.public,
                label: 'SDG',
                value: '14',
              ),
            ),
          ],
        ),
        const SizedBox(height: 28),
        Text('Quick actions', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 12),
        _ActionTile(
          icon: Icons.camera_alt_outlined,
          title: 'Identify a species',
          subtitle: 'Use on-device AI with your camera or gallery',
          onTap: () {
            // Switch tab via parent is complex; user can use bottom nav
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Open the Identify tab below')),
            );
          },
        ),
        _ActionTile(
          icon: Icons.add_circle_outline,
          title: 'Log a sighting',
          subtitle: 'Record location, photo and notes',
          onTap: () {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Open My Sightings → Add')),
            );
          },
        ),
        _ActionTile(
          icon: Icons.menu_book_outlined,
          title: 'Browse catalogue',
          subtitle: '45 Malaysian marine species',
          onTap: () {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Open the Species tab below')),
            );
          },
        ),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _StatCard({required this.icon, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.navyLight,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppTheme.navyAccent.withOpacity(0.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: AppTheme.silver, size: 22),
          const SizedBox(height: 12),
          Text(value,
              style: const TextStyle(
                  color: AppTheme.white,
                  fontSize: 22,
                  fontWeight: FontWeight.w700)),
          Text(label, style: const TextStyle(color: AppTheme.silverDim, fontSize: 12)),
        ],
      ),
    );
  }
}

class _ActionTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _ActionTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        leading: Icon(icon, color: AppTheme.silver),
        title: Text(title, style: const TextStyle(color: AppTheme.white)),
        subtitle: Text(subtitle, style: const TextStyle(color: AppTheme.silverDim)),
        trailing: const Icon(Icons.chevron_right, color: AppTheme.silverDim),
        onTap: onTap,
      ),
    );
  }
}

