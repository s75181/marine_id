import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../config/theme.dart';
import '../../config/constants.dart';
import '../../providers/species_provider.dart';
import '../../services/species_import_service.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _importing = false;

  Future<void> _runImport() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppTheme.navyLight,
        title: const Text('Import Species Data',
            style: TextStyle(color: AppTheme.white)),
        content: const Text(
          'This will upload the curated Malaysian marine species list into Firestore. Existing species (same scientific name) will be skipped. Continue?',
          style: TextStyle(color: AppTheme.silver),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Import'),
          ),
        ],
      ),
    );

    if (confirm != true || !mounted) return;

    setState(() => _importing = true);
    try {
      final result = await SpeciesImportService().importFromAsset();
      if (!mounted) return;

      // Reload catalogue
      await context.read<SpeciesProvider>().loadSpecies();

      if (!mounted) return;
      final err = (result['errors'] as List).isNotEmpty
          ? '\nErrors: ${result['errors']}'
          : '';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Imported ${result['imported']} · Skipped ${result['skipped']} · Total ${result['total']}$err',
          ),
          duration: const Duration(seconds: 5),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Import failed: $e')),
      );
    } finally {
      if (mounted) setState(() => _importing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.black,
      appBar: AppBar(
        title: const Text('Settings & About'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ListTile(
            leading: const Icon(Icons.dark_mode, color: AppTheme.silver),
            title: const Text('Theme', style: TextStyle(color: AppTheme.silver)),
            subtitle: const Text('Dark mode only',
                style: TextStyle(color: AppTheme.silverDim)),
            trailing: Switch(
              value: true,
              onChanged: null,
              activeColor: AppTheme.silver,
            ),
          ),
          const Divider(),

          // ONE-TIME IMPORT
          ListTile(
            leading: _importing
                ? const SizedBox(
              width: 24,
              height: 24,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
                : const Icon(Icons.cloud_upload_outlined,
                color: AppTheme.silver),
            title: const Text('Import Species Catalogue',
                style: TextStyle(color: AppTheme.silver)),
            subtitle: const Text(
              'One-time upload of curated Malaysian species to Firestore',
              style: TextStyle(color: AppTheme.silverDim, fontSize: 12),
            ),
            onTap: _importing ? null : _runImport,
          ),
          const Divider(),

          ListTile(
            leading: const Icon(Icons.delete_outline, color: AppTheme.silver),
            title: const Text('Clear local data',
                style: TextStyle(color: AppTheme.silver)),
            onTap: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                    content: Text('Local data cleared (placeholder)')),
              );
            },
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.info_outline, color: AppTheme.silver),
            title: const Text('SDG 14 Information',
                style: TextStyle(color: AppTheme.silver)),
            subtitle: Text(
              AppConstants.sdgInfo,
              style: const TextStyle(color: AppTheme.silverDim, fontSize: 12),
            ),
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.warning_amber_outlined,
                color: AppTheme.warning),
            title: const Text('AI Disclaimer',
                style: TextStyle(color: AppTheme.silver)),
            subtitle: const Text(
              'AI identification results are suggestions only and are not scientifically verified. Always confirm the species before saving a sighting.',
              style: TextStyle(color: AppTheme.silverDim, fontSize: 12),
            ),
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.apps, color: AppTheme.silver),
            title:
            const Text('Version', style: TextStyle(color: AppTheme.silver)),
            subtitle: const Text('1.0.0',
                style: TextStyle(color: AppTheme.silverDim)),
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.copyright, color: AppTheme.silver),
            title:
            const Text('Credits', style: TextStyle(color: AppTheme.silver)),
            subtitle: const Text(
              'Species data curated from Malaysian reef checklists, OBIS Malaysia context, MyBIS and IUCN Red List. Model: MobileNetV2 transfer learning. Built with Flutter & Firebase.',
              style: TextStyle(color: AppTheme.silverDim, fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }
}

