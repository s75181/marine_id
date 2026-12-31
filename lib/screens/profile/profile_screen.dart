import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../config/theme.dart';
import '../../providers/auth_provider.dart';
import '../../providers/sighting_provider.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _nameCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    final auth = context.read<AuthProvider>();
    _nameCtrl.text = auth.user?.name ?? auth.firebaseUser?.displayName ?? '';
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final sightings = context.watch<SightingProvider>();

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const Center(
          child: CircleAvatar(
            radius: 40,
            backgroundColor: AppTheme.navyLight,
            child: Icon(Icons.person, size: 40, color: AppTheme.silver),
          ),
        ),
        const SizedBox(height: 16),
        Text(
          auth.user?.name ?? auth.firebaseUser?.displayName ?? 'User',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.headlineMedium,
        ),
        Text(
          auth.firebaseUser?.email ?? '',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        const SizedBox(height: 24),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppTheme.navyLight,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              Column(
                children: [
                  Text('${sightings.sightings.length}',
                      style: const TextStyle(
                          color: AppTheme.white,
                          fontSize: 22,
                          fontWeight: FontWeight.w700)),
                  const Text('Sightings',
                      style: TextStyle(color: AppTheme.silverDim)),
                ],
              ),
              Column(
                children: [
                  Text('${auth.user?.sightingCount ?? sightings.sightings.length}',
                      style: const TextStyle(
                          color: AppTheme.white,
                          fontSize: 22,
                          fontWeight: FontWeight.w700)),
                  const Text('Recorded',
                      style: TextStyle(color: AppTheme.silverDim)),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        TextField(
          controller: _nameCtrl,
          style: const TextStyle(color: AppTheme.silver),
          decoration: const InputDecoration(labelText: 'Display name'),
        ),
        const SizedBox(height: 12),
        ElevatedButton(
          onPressed: () async {
            await context
                .read<AuthProvider>()
                .updateProfileName(_nameCtrl.text);
            if (!mounted) return;
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Profile updated')),
            );
          },
          child: const Text('Update profile'),
        ),
      ],
    );
  }
}
