import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../../config/theme.dart';
import '../../config/constants.dart';
import '../../providers/species_provider.dart';
import '../../providers/theme_provider.dart';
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
        title: Text('Import Species Data',
            style: GoogleFonts.fraunces(color: AppTheme.white, fontSize: 18, fontWeight: FontWeight.w600)),
        content: Text(
          'This will upload the curated Malaysian marine species list into Firestore. Existing species (same scientific name) will be skipped. Continue?',
          style: GoogleFonts.dmSans(color: AppTheme.text(context), fontSize: 14),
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
      await context.read<SpeciesProvider>().loadSpecies();
      if (!mounted) return;
      final err = (result['errors'] as List).isNotEmpty ? '\nErrors: ${result['errors']}' : '';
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
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text('Settings & About', style: GoogleFonts.fraunces(fontSize: 18, fontWeight: FontWeight.w600)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ListTile(
            leading: Icon(
              context.watch<ThemeProvider>().isDark ? Icons.dark_mode : Icons.light_mode,
              color: const Color(0xFF38BDF8),
            ),
            title: Text('Theme', style: GoogleFonts.fraunces(color: AppTheme.text(context), fontSize: 16, fontWeight: FontWeight.w600)),
            subtitle: Text(
              context.watch<ThemeProvider>().isDark ? 'Dark mode' : 'Light mode',
              style: GoogleFonts.dmSans(color: AppTheme.textDim(context), fontSize: 12),
            ),
            trailing: Switch(
              value: context.watch<ThemeProvider>().isDark,
              onChanged: (_) => context.read<ThemeProvider>().toggle(),
              thumbColor: WidgetStateProperty.resolveWith((states) {
                if (states.contains(WidgetState.selected)) {
                  return const Color(0xFF0B1F44);
                }
                return const Color(0xFF94A3B8);
              }),
              trackColor: WidgetStateProperty.resolveWith((states) {
                if (states.contains(WidgetState.selected)) {
                  return const Color(0xFF38BDF8);
                }
                return const Color(0xFF1E3A5F);
              }),
            ),
          ),
          const Divider(),
          ListTile(
            leading: _importing
                ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 2))
                : Icon(Icons.cloud_upload_outlined, color: AppTheme.accent(context)),
            title: Text('Import Species Catalogue',
                style: GoogleFonts.fraunces(color: AppTheme.text(context), fontSize: 16, fontWeight: FontWeight.w600)),
            subtitle: Text(
              'One-time upload of curated Malaysian species to Firestore',
              style: GoogleFonts.dmSans(color: AppTheme.textDim(context), fontSize: 12),
            ),
            onTap: _importing ? null : _runImport,
          ),
          const Divider(),
          ListTile(
            leading: Icon(Icons.delete_outline, color: AppTheme.accent(context)),
            title: Text('Clear local data',
                style: GoogleFonts.fraunces(color: AppTheme.text(context), fontSize: 16, fontWeight: FontWeight.w600)),
            onTap: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Local data cleared (placeholder)')),
              );
            },
          ),
          const Divider(),
          ListTile(
            leading: Icon(Icons.info_outline, color: AppTheme.accent(context)),
            title: Text('SDG 14 Information',
                style: GoogleFonts.fraunces(color: AppTheme.text(context), fontSize: 16, fontWeight: FontWeight.w600)),
            subtitle: Text(
              AppConstants.sdgInfo,
              style: GoogleFonts.dmSans(color: AppTheme.textDim(context), fontSize: 12, height: 1.3),
            ),
          ),
          const Divider(),
          ListTile(
            leading: Icon(Icons.warning_amber_outlined, color: AppTheme.warning),
            title: Text('AI Disclaimer',
                style: GoogleFonts.fraunces(color: AppTheme.text(context), fontSize: 16, fontWeight: FontWeight.w600)),
            subtitle: Text(
              'AI identification results are suggestions only and are not scientifically verified. Always confirm the species before saving a sighting.',
              style: GoogleFonts.dmSans(color: AppTheme.textDim(context), fontSize: 12, height: 1.3),
            ),
          ),
          const Divider(),
          ListTile(
            leading: Icon(Icons.apps, color: AppTheme.accent(context)),
            title: Text('Version',
                style: GoogleFonts.fraunces(color: AppTheme.text(context), fontSize: 16, fontWeight: FontWeight.w600)),
            subtitle: Text('1.0.0', style: GoogleFonts.dmSans(color: AppTheme.textDim(context), fontSize: 12)),
          ),
          const Divider(),
          ListTile(
            leading: Icon(Icons.copyright, color: AppTheme.accent(context)),
            title: Text('Credits',
                style: GoogleFonts.fraunces(color: AppTheme.text(context), fontSize: 16, fontWeight: FontWeight.w600)),
            subtitle: Text(
              'Species data curated from Malaysian reef checklists, OBIS Malaysia context, MyBIS and IUCN Red List. Model: MobileNetV2 transfer learning. Built with Flutter & Firebase.',
              style: GoogleFonts.dmSans(color: AppTheme.textDim(context), fontSize: 12, height: 1.3),
            ),
          ),
        ],
      ),
    );
  }
}