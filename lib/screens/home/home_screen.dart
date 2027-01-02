import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../../config/theme.dart';
import '../../config/constants.dart';
import '../../providers/auth_provider.dart';
import '../../providers/species_provider.dart';
import '../../providers/sighting_provider.dart';
import '../species/species_catalogue_screen.dart';
import '../identify/ai_identify_screen.dart';
import '../sightings/add_sighting_screen.dart';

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
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 120),
      children: [
        Text(
          'Welcome, $name',
          style: GoogleFonts.fraunces(
            color: AppTheme.text(context),
            fontSize: 22,
            fontWeight: FontWeight.w600,
            height: 1.2,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          AppConstants.sdgInfo,
          style: GoogleFonts.dmSans(
            color: AppTheme.textDim(context),
            fontSize: 14,
            height: 1.4,
          ),
        ),
        const SizedBox(height: 20),
        Row(
          children: [
            Expanded(
              child: _StatCard(
                icon: Icons.list_alt,
                label: 'My Sightings',
                value: '${sightings.sightings.length}',
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _StatCard(
                icon: Icons.grid_view,
                label: 'Species Recorded',
                value: '${species.allSpecies.length}',
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        _ActionTile(
          icon: Icons.camera_alt_outlined,
          title: 'Identify with AI',
          subtitle: 'Use on-device AI with your camera or gallery',
          onTap: () {
            Navigator.push(context, MaterialPageRoute(builder: (_) => const AiIdentifyScreen()));
          },
        ),
        _ActionTile(
          icon: Icons.menu_book_outlined,
          title: 'Browse Species',
          subtitle: '45 Malaysian marine species',
          onTap: () {
            Navigator.push(context, MaterialPageRoute(builder: (_) => const SpeciesCatalogueScreen()));
          },
        ),
        _ActionTile(
          icon: Icons.add_circle_outline,
          title: 'Add Sighting',
          subtitle: 'Record location, photo and notes',
          onTap: () {
            Navigator.push(context, MaterialPageRoute(builder: (_) => const AddSightingScreen()));
          },
        ),
        const SizedBox(height: 16),
        Text(
          'Recent Sightings',
          style: GoogleFonts.fraunces(
            color: AppTheme.text(context),
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 12),
        if (sightings.sightings.isEmpty)
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppTheme.card(context),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppTheme.border(context).withOpacity(0.5)),
            ),
            child: Text(
              'No sightings yet. Log your first one below.',
              style: GoogleFonts.dmSans(color: AppTheme.textDim(context), fontSize: 14),
            ),
          )
        else
          ...sightings.sightings.take(3).map((s) => Card(
            margin: const EdgeInsets.only(bottom: 8),
            child: ListTile(
              leading: Icon(Icons.visibility, color: AppTheme.accent(context)),
              title: Text(
                s.speciesCommonName,
                style: GoogleFonts.fraunces(
                  color: AppTheme.text(context),
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
              subtitle: Text(
                s.sightingDate.toString().split(' ').first,
                style: GoogleFonts.dmSans(color: AppTheme.textDim(context), fontSize: 12),
              ),
              trailing: Icon(Icons.chevron_right, color: AppTheme.textDim(context)),
            ),
          )),
        const SizedBox(height: 8),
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
        color: AppTheme.card(context),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppTheme.border(context).withOpacity(0.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: const Color(0xFF38BDF8), size: 22),
          const SizedBox(height: 12),
          Text(
            value,
            style: GoogleFonts.fraunces(
              color: AppTheme.text(context),
              fontSize: 22,
              fontWeight: FontWeight.w600,
            ),
          ),
          Text(
            label,
            style: GoogleFonts.dmSans(color: AppTheme.textDim(context), fontSize: 12),
          ),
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
        leading: Icon(icon, color: const Color(0xFF38BDF8)),
        title: Text(
          title,
          style: GoogleFonts.fraunces(
            color: AppTheme.text(context),
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
        subtitle: Text(
          subtitle,
          style: GoogleFonts.dmSans(color: AppTheme.textDim(context), fontSize: 12, height: 1.3),
        ),
        trailing: Icon(Icons.chevron_right, color: AppTheme.textDim(context)),
        onTap: onTap,
      ),
    );
  }
}