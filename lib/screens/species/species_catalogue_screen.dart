import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:provider/provider.dart';

import '../../config/theme.dart';
import '../../providers/species_provider.dart';
import 'species_detail_screen.dart';

class SpeciesCatalogueScreen extends StatefulWidget {
  const SpeciesCatalogueScreen({super.key});

  @override
  State<SpeciesCatalogueScreen> createState() => _SpeciesCatalogueScreenState();
}

class _SpeciesCatalogueScreenState extends State<SpeciesCatalogueScreen> {
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<SpeciesProvider>().loadSpecies();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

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
    final provider = context.watch<SpeciesProvider>();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: TextField(
            controller: _searchController,
            style: TextStyle(color: AppTheme.text(context)),
            decoration: InputDecoration(
              hintText: 'Search species...',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: _searchController.text.isNotEmpty
                  ? IconButton(
                icon: const Icon(Icons.clear),
                onPressed: () {
                  _searchController.clear();
                  provider.setSearchQuery('');
                  setState(() {});
                },
              )
                  : null,
            ),
            onChanged: (v) {
              provider.setSearchQuery(v);
              setState(() {});
            },
          ),
        ),

        // Category chips
        SizedBox(
          height: 42,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            children: [
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: FilterChip(
                  label: const Text('All'),
                  selected: provider.selectedCategory == null,
                  onSelected: (_) => provider.setCategory(null),
                  selectedColor: AppTheme.navy,
                  checkmarkColor: AppTheme.silver,
                  labelStyle: TextStyle(
                    color: provider.selectedCategory == null
                        ? AppTheme.white
                        : AppTheme.silver,
                  ),
                  backgroundColor: AppTheme.navyLight,
                ),
              ),
              ...provider.categories.map(
                    (c) => Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: FilterChip(
                    label: Text(c),
                    selected: provider.selectedCategory == c,
                    onSelected: (_) => provider.setCategory(
                      provider.selectedCategory == c ? null : c,
                    ),
                    selectedColor: AppTheme.navy,
                    checkmarkColor: AppTheme.silver,
                    labelStyle: TextStyle(
                      color: provider.selectedCategory == c
                          ? AppTheme.white
                          : AppTheme.silver,
                    ),
                    backgroundColor: AppTheme.navyLight,
                  ),
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 8),

        Expanded(
          child: provider.isLoading
              ? const Center(child: CircularProgressIndicator())
              : provider.error != null
              ? Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Text(
                provider.error!,
                textAlign: TextAlign.center,
                style: const TextStyle(color: AppTheme.error),
              ),
            ),
          )
              : provider.species.isEmpty
              ? Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.water,
                    size: 48, color: AppTheme.silverDim),
                const SizedBox(height: 12),
                Text(
                  'No species found',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: 4),
                Text(
                  'Import species data from Settings if the catalogue is empty.',
                  textAlign: TextAlign.center,
                  style: Theme.of(context)
                      .textTheme
                      .bodyMedium
                      ?.copyWith(fontSize: 12),
                ),
              ],
            ),
          )
              : RefreshIndicator(
            onRefresh: () => provider.loadSpecies(),
            color: AppTheme.silver,
            child: GridView.builder(
              padding: const EdgeInsets.all(16),
              gridDelegate:
              const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: 0.72,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
              ),
              itemCount: provider.species.length,
              itemBuilder: (context, index) {
                final s = provider.species[index];
                return _SpeciesCard(
                  species: s,
                  statusColor: _statusColor(
                      s['conservationStatus'] as String?),
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) =>
                            SpeciesDetailScreen(species: s),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ),
      ],
    );
  }
}

class _SpeciesCard extends StatelessWidget {
  final Map<String, dynamic> species;
  final Color statusColor;
  final VoidCallback onTap;

  const _SpeciesCard({
    required this.species,
    required this.statusColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final ai = species['aiSupported'] == true;

    return Material(
      color: AppTheme.navyLight,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppTheme.navyAccent.withOpacity(0.5)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Container(
                  width: double.infinity,
                  decoration: const BoxDecoration(
                    color: AppTheme.navyAccent,
                    borderRadius: BorderRadius.vertical(top: Radius.circular(14)),
                  ),
                  child: Stack(
                    children: [
                      _buildSpeciesImage(species),
                      if (ai)
                        Positioned(
                          top: 8,
                          right: 8,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: AppTheme.aiBadge,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: const Text(
                              'AI',
                              style: TextStyle(
                                color: AppTheme.white,
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      species['commonName'] ?? '',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: AppTheme.text(context),
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                      ),
                    ),
                    Text(
                      species['scientificName'] ?? '',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: AppTheme.textDim(context),
                        fontSize: 11,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: statusColor.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(4),
                        border: Border.all(color: statusColor.withOpacity(0.5)),
                      ),
                      child: Text(
                        species['conservationStatus'] ?? '',
                        style: TextStyle(
                          color: statusColor,
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

Widget _buildSpeciesImage(Map<String, dynamic> species) {
  final local = species['localImage'] as String?;
  if (local != null && local.isNotEmpty) {
    return Image.asset(
      local,
      fit: BoxFit.cover,
      width: double.infinity,
      height: double.infinity,
      errorBuilder: (_, __, ___) => const Center(
        child: Icon(Icons.image, size: 40, color: AppTheme.silverDim),
      ),
    );
  }
  return const Center(
    child: Icon(Icons.image, size: 40, color: AppTheme.silverDim),
  );
}
