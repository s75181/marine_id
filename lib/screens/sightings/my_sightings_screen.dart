import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../config/theme.dart';
import '../../providers/auth_provider.dart';
import '../../providers/sighting_provider.dart';
import 'add_sighting_screen.dart';
import 'sighting_detail_screen.dart';

class MySightingsScreen extends StatefulWidget {
  const MySightingsScreen({super.key});

  @override
  State<MySightingsScreen> createState() => _MySightingsScreenState();
}

class _MySightingsScreenState extends State<MySightingsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final uid = context.read<AuthProvider>().firebaseUser?.uid;
      if (uid != null) {
        context.read<SightingProvider>().loadSightings(uid);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<SightingProvider>();

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppTheme.navy,
        onPressed: () async {
          final ok = await Navigator.of(context).push<bool>(
            MaterialPageRoute(builder: (_) => const AddSightingScreen()),
          );
          if (ok == true && mounted) {
            final uid = context.read<AuthProvider>().firebaseUser?.uid;
            if (uid != null) {
              context.read<SightingProvider>().loadSightings(uid);
            }
          }
        },
        child: const Icon(Icons.add, color: AppTheme.white),
      ),
      body: provider.isLoading
          ? const Center(child: CircularProgressIndicator())
          : provider.sightings.isEmpty
          ? Center(
        child: Text('No sightings yet.\nTap + to add one.',
            textAlign: TextAlign.center,
            style: TextStyle(color: AppTheme.textDim(context))),
      )
          : RefreshIndicator(
        onRefresh: () async {
          final uid =
              context.read<AuthProvider>().firebaseUser?.uid;
          if (uid != null) {
            await context
                .read<SightingProvider>()
                .loadSightings(uid);
          }
        },
        child: ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: provider.sightings.length,
          itemBuilder: (_, i) {
            final s = provider.sightings[i];
            return Card(
              child: ListTile(
                leading: s.photoUrl != null
                    ? ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.network(
                    s.photoUrl!,
                    width: 48,
                    height: 48,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => const Icon(
                        Icons.image,
                        color: AppTheme.silverDim),
                  ),
                )
                    : const Icon(Icons.image_not_supported,
                    color: AppTheme.silverDim),
                title: Text(s.speciesCommonName,
                    style: TextStyle(color: AppTheme.text(context))),
                subtitle: Text(
                  '${DateFormat.yMMMd().format(s.sightingDate)}'
                      '${s.locationName != null ? ' · ${s.locationName}' : ''}'
                      '${s.fromAi ? ' · AI' : ''}',
                  style: TextStyle(
                      color: AppTheme.textDim(context), fontSize: 12),
                ),
                trailing: Icon(Icons.chevron_right,
                    color: AppTheme.textDim(context)),
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) =>
                          SightingDetailScreen(sightingId: s.id),
                    ),
                  );
                },
              ),
            );
          },
        ),
      ),
    );
  }
}
