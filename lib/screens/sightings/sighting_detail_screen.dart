import 'dart:io';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../config/theme.dart';
import '../../providers/auth_provider.dart';
import '../../providers/sighting_provider.dart';
import 'edit_sighting_screen.dart';

class SightingDetailScreen extends StatelessWidget {
  final String sightingId;

  const SightingDetailScreen({super.key, required this.sightingId});

  @override
  Widget build(BuildContext context) {
    final s = context.watch<SightingProvider>().getById(sightingId);
    if (s == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Sighting')),
        body: const Center(child: Text('Sighting not found')),
      );
    }

    return Scaffold(
      backgroundColor: AppTheme.black,
      appBar: AppBar(
        title: const Text('Sighting Detail'),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_outlined),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => EditSightingScreen(sightingId: sightingId),
                ),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline, color: AppTheme.error),
            onPressed: () async {
              final confirm = await showDialog<bool>(
                context: context,
                builder: (ctx) => AlertDialog(
                  title: const Text('Delete sighting?'),
                  content: const Text('This cannot be undone.'),
                  actions: [
                    TextButton(
                        onPressed: () => Navigator.pop(ctx, false),
                        child: const Text('Cancel')),
                    ElevatedButton(
                      onPressed: () => Navigator.pop(ctx, true),
                      child: const Text('Delete'),
                    ),
                  ],
                ),
              );
              if (confirm != true || !context.mounted) return;
              final uid = context.read<AuthProvider>().firebaseUser?.uid;
              if (uid == null) return;
              final ok = await context
                  .read<SightingProvider>()
                  .deleteSighting(sightingId, uid);
              if (!context.mounted) return;
              if (ok) Navigator.pop(context);
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          if (s.localPhotoPath != null && File(s.localPhotoPath!).existsSync())
            ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: Image.file(File(s.localPhotoPath!), height: 220, fit: BoxFit.cover),
            )
          else if (s.photoUrl != null && s.photoUrl!.isNotEmpty)
            ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: Image.network(s.photoUrl!, height: 220, fit: BoxFit.cover),
            ),
          const SizedBox(height: 16),
          Text(s.speciesCommonName,
              style: Theme.of(context).textTheme.headlineMedium),
          Text(s.speciesScientificName,
              style: const TextStyle(
                  color: AppTheme.silverDim, fontStyle: FontStyle.italic)),
          const SizedBox(height: 16),
          _row('Date', DateFormat.yMMMd().add_jm().format(s.sightingDate)),
          _row('Location', s.locationName ??
              (s.latitude != null
                  ? '${s.latitude!.toStringAsFixed(5)}, ${s.longitude!.toStringAsFixed(5)}'
                  : '—')),
          _row('Notes', s.notes.isEmpty ? '—' : s.notes),
          if (s.fromAi)
            _row(
              'AI',
              'Suggestion${s.aiConfidence != null ? ' ${(s.aiConfidence! * 100).toStringAsFixed(1)}%' : ''}',
            ),
        ],
      ),
    );
  }

  Widget _row(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 90,
            child: Text(label,
                style: const TextStyle(color: AppTheme.silverDim)),
          ),
          Expanded(
            child: Text(value, style: const TextStyle(color: AppTheme.silver)),
          ),
        ],
      ),
    );
  }
}
