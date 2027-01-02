import 'dart:io';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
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

  Widget _thumb(dynamic s) {
    final path = s.localPhotoPath as String?;
    if (path != null && File(path).existsSync()) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: Image.file(File(path), width: 48, height: 48, fit: BoxFit.cover),
      );
    }
    if (s.photoUrl != null && (s.photoUrl as String).isNotEmpty) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: Image.network(s.photoUrl!, width: 48, height: 48, fit: BoxFit.cover),
      );
    }
    return const Icon(Icons.image_not_supported, color: AppTheme.silverDim);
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
        child: Text(
          'No sightings yet.\nTap + to add one.',
          textAlign: TextAlign.center,
          style: GoogleFonts.dmSans(color: AppTheme.textDim(context), fontSize: 14),
        ),
      )
          : RefreshIndicator(
        onRefresh: () async {
          final uid = context.read<AuthProvider>().firebaseUser?.uid;
          if (uid != null) {
            await context.read<SightingProvider>().loadSightings(uid);
          }
        },
        child: ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: provider.sightings.length,
          itemBuilder: (_, i) {
            final s = provider.sightings[i];
            return Card(
              child: ListTile(
                leading: _thumb(s),
                title: Text(
                  s.speciesCommonName,
                  style: GoogleFonts.fraunces(
                    color: AppTheme.text(context),
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                subtitle: Text(
                  '${DateFormat.yMMMd().format(s.sightingDate)}'
                      '${s.locationName != null ? ' · ${s.locationName}' : ''}'
                      '${s.fromAi ? ' · AI' : ''}',
                  style: GoogleFonts.dmSans(
                    color: AppTheme.textDim(context),
                    fontSize: 12,
                  ),
                ),
                trailing: Icon(Icons.chevron_right, color: AppTheme.textDim(context)),
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => SightingDetailScreen(sightingId: s.id),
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