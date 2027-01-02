import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../config/theme.dart';
import '../../config/constants.dart';
import '../../providers/identification_provider.dart';
import '../../providers/species_provider.dart';
import '../sightings/add_sighting_screen.dart';
import '../species/species_detail_screen.dart';

class AiResultScreen extends StatelessWidget {
  const AiResultScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final id = context.watch<IdentificationProvider>();
    final speciesProv = context.watch<SpeciesProvider>();
    final label = id.topLabel;
    final conf = id.topConfidence ?? 0;
    final low = conf < AppConstants.lowConfidenceThreshold;
    final matched = label != null ? speciesProv.getByModelLabel(label) : null;

    return Scaffold(
      backgroundColor: AppTheme.black,
      appBar: AppBar(
        title: const Text('AI Result'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          if (id.lastImage != null)
            ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: Image.file(id.lastImage!, height: 220, fit: BoxFit.cover),
            ),
          const SizedBox(height: 20),
          Text('Top suggestion', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppTheme.navyLight,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: low ? AppTheme.warning : AppTheme.success.withOpacity(0.6),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  matched?['commonName'] as String? ?? label ?? 'Unknown',
                  style: const TextStyle(
                      color: AppTheme.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w600),
                ),
                if (matched != null)
                  Text(matched['scientificName'] ?? '',
                      style: const TextStyle(
                          color: AppTheme.silverDim, fontStyle: FontStyle.italic)),
                const SizedBox(height: 8),
                Text(
                  'Confidence: ${(conf * 100).toStringAsFixed(1)}%'
                      '${low ? ' (low — please verify)' : ''}',
                  style: TextStyle(
                    color: low ? AppTheme.warning : AppTheme.success,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Text('Top 5', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          ...id.topK.map((e) {
            final m = speciesProv.getByModelLabel(e.key);
            return ListTile(
              title: Text(m?['commonName'] as String? ?? e.key,
                  style: const TextStyle(color: AppTheme.silver)),
              subtitle: Text('${(e.value * 100).toStringAsFixed(1)}%',
                  style: const TextStyle(color: AppTheme.silverDim)),
              trailing: m != null
                  ? IconButton(
                icon: const Icon(Icons.info_outline, color: AppTheme.silver),
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => SpeciesDetailScreen(species: m),
                    ),
                  );
                },
              )
                  : null,
            );
          }),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton.icon(
                  onPressed: matched == null
                      ? null
                      : () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => AddSightingScreen(
                          preselectedSpecies: matched,
                          fromAi: true,
                          aiConfidence: conf,
                          aiSuggestedLabel: label,
                          initialPhoto: id.lastImage,
                        ),
                      ),
                    );
                  },
                  icon: const Icon(Icons.add_circle_outline),
                  label: const Text('Confirm & log sighting'),
                ),
              ),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: OutlinedButton(
                  onPressed: () {
                    id.clearResult();
                    Navigator.pop(context);
                  },
                  child: const Text('Try another photo'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}