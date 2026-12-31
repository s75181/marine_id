import 'package:flutter/material.dart';

import '../../config/theme.dart';

class SpeciesDetailScreen extends StatelessWidget {
  final Map<String, dynamic> species;

  const SpeciesDetailScreen({super.key, required this.species});

  Color _statusColor(String? status) {
    switch (status) {
      case 'Critically Endangered':
        return AppTheme.error;
      case 'Endangered':
        return const Color(0xFFE67E22);
      case 'Vulnerable':
        return AppTheme.warning;
      case 'Near Threatened':
        return const Color(0xFFF1C40F);
      case 'Least Concern':
        return AppTheme.success;
      default:
        return AppTheme.silverDim;
    }
  }

  @override
  Widget build(BuildContext context) {
    final status = species['conservationStatus'] as String? ?? '';
    final statusColor = _statusColor(status);
    final ai = species['aiSupported'] == true;

    return Scaffold(
      backgroundColor: AppTheme.black,
      appBar: AppBar(
        title: Text(species['commonName'] ?? 'Species'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image placeholder
            Container(
              width: double.infinity,
              height: 200,
              decoration: BoxDecoration(
                color: AppTheme.navyLight,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppTheme.navyAccent.withOpacity(0.5)),
              ),
              child: const Center(
                child: Icon(Icons.image, size: 64, color: AppTheme.silverDim),
              ),
            ),
            const SizedBox(height: 20),

            // Names
            Text(
              species['commonName'] ?? '',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 4),
            Text(
              species['scientificName'] ?? '',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontStyle: FontStyle.italic,
                color: AppTheme.silver,
              ),
            ),
            const SizedBox(height: 12),

            // Badges
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                Container(
                  padding:
                  const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: statusColor.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: statusColor.withOpacity(0.6)),
                  ),
                  child: Text(
                    status,
                    style: TextStyle(
                      color: statusColor,
                      fontWeight: FontWeight.w600,
                      fontSize: 12,
                    ),
                  ),
                ),
                if (ai)
                  Container(
                    padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppTheme.aiBadge.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                          color: AppTheme.aiBadge.withOpacity(0.6)),
                    ),
                    child: const Text(
                      'AI Supported',
                      style: TextStyle(
                        color: AppTheme.aiBadge,
                        fontWeight: FontWeight.w600,
                        fontSize: 12,
                      ),
                    ),
                  ),
                Container(
                  padding:
                  const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppTheme.navyAccent,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    species['category'] ?? '',
                    style: const TextStyle(
                      color: AppTheme.silver,
                      fontWeight: FontWeight.w500,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            _InfoRow(label: 'Habitat', value: species['habitat'] ?? '—'),
            _InfoRow(label: 'Size', value: species['size'] ?? '—'),
            _InfoRow(label: 'Diet', value: species['diet'] ?? '—'),
            const SizedBox(height: 16),

            Text('Description', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 8),
            Text(
              species['description'] ?? 'No description available.',
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            const SizedBox(height: 28),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text(
                          'Add Sighting will open the form with this species pre-selected'),
                    ),
                  );
                  // Later: Navigator to AddSightingScreen(preselectedSpecies: species)
                },
                icon: const Icon(Icons.add_circle_outline),
                label: const Text('Add Sighting'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;

  const _InfoRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 90,
            child: Text(
              label,
              style: const TextStyle(
                color: AppTheme.silverDim,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(color: AppTheme.silver),
            ),
          ),
        ],
      ),
    );
  }
}
