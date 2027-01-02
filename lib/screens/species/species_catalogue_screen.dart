import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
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
            style: GoogleFonts.dmSans(color: AppTheme.text(context), fontSize: 15),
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
        SizedBox(
          height: 46,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            children: [
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: FilterChip(
                  label: Text('All', style: GoogleFonts.fraunces(fontSize: 13, fontWeight: FontWeight.w600)),
                  selected: provider.selectedCategory == null,
                  onSelected: (_) => provider.setCategory(null),
                  showCheckmark: true,
                  selectedColor: const Color(0xFF38BDF8),
                  checkmarkColor: const Color(0xFF0B1F44),
                  backgroundColor: AppTheme.card(context),
                  side: BorderSide(
                    color: provider.selectedCategory == null
                        ? const Color(0xFF38BDF8)
                        : AppTheme.border(context),
                  ),
                  color: WidgetStateProperty.resolveWith((states) {
                    if (states.contains(WidgetState.selected)) {
                      return const Color(0xFF38BDF8);
                    }
                    return AppTheme.card(context);
                  }),
                  labelStyle: GoogleFonts.fraunces(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: provider.selectedCategory == null
                        ? const Color(0xFF0B1F44)
                        : AppTheme.text(context),
                  ),
                ),
              ),
              ...provider.categories.map(
                    (c) => Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: FilterChip(
                    label: Text(c, style: GoogleFonts.fraunces(fontSize: 13, fontWeight: FontWeight.w600)),
                    selected: provider.selectedCategory == c,
                    onSelected: (_) => provider.setCategory(
                      provider.selectedCategory == c ? null : c,
                    ),
                    showCheckmark: true,
                    selectedColor: const Color(0xFF38BDF8),
                    checkmarkColor: const Color(0xFF0B1F44),
                    backgroundColor: AppTheme.card(context),
                    side: BorderSide(
                      color: provider.selectedCategory == c
                          ? const Color(0xFF38BDF8)
                          : AppTheme.border(context),
                    ),
                    color: WidgetStateProperty.resolveWith((states) {
                      if (states.contains(WidgetState.selected)) {
                        return const Color(0xFF38BDF8);
                      }
                      return AppTheme.card(context);
                    }),
                    labelStyle: GoogleFonts.fraunces(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: provider.selectedCategory == c
                          ? const Color(0xFF0B1F44)
                          : AppTheme.text(context),
                    ),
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
              ? const Center(child: Text('No species found'))
              : RefreshIndicator(
            onRefresh: () => provider.loadSpecies(),
            color: AppTheme.silver,
            child: GridView.builder(
              padding: const EdgeInsets.all(16),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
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
                  statusColor: _statusColor(s['conservationStatus'] as String?),
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => SpeciesDetailScreen(species: s),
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
            border: Border.all(color: AppTheme.border(context).withOpacity(0.6)),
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
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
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
                      style: GoogleFonts.fraunces(
                        color: AppTheme.white,
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                      ),
                    ),
                    Text(
                      species['scientificName'] ?? '',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.dmSans(
                        color: AppTheme.silver,
                        fontSize: 11,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: statusColor.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(4),
                        border: Border.all(color: statusColor.withOpacity(0.5)),
                      ),
                      child: Text(
                        species['conservationStatus'] ?? '',
                        style: GoogleFonts.dmSans(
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