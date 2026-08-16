import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/hospital_provider.dart';
import '../../utils/app_theme.dart';
import '../../utils/constants.dart';

/// Hospital search screen — allows patients to search hospitals by location.
class HospitalSearchScreen extends ConsumerStatefulWidget {
  const HospitalSearchScreen({super.key});

  @override
  ConsumerState<HospitalSearchScreen> createState() =>
      _HospitalSearchScreenState();
}

class _HospitalSearchScreenState extends ConsumerState<HospitalSearchScreen> {
  final _searchController = TextEditingController();

  void _handleSearch() {
    final query = _searchController.text.trim();
    if (query.isNotEmpty) {
      ref.read(hospitalProvider.notifier).searchByLocation(query);
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final hospitalState = ref.watch(hospitalProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Search Hospitals')),
      body: Column(
        children: [
          // ── Search Bar ──
          Container(
            padding: const EdgeInsets.all(AppTheme.spacingMd),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: AppTheme.cardShadow,
            ),
            child: Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _searchController,
                    decoration: const InputDecoration(
                      hintText: 'Enter city or location...',
                      prefixIcon: Icon(Icons.search),
                    ),
                    onFieldSubmitted: (_) => _handleSearch(),
                  ),
                ),
                const SizedBox(width: AppTheme.spacingSm),
                ElevatedButton(
                  onPressed: _handleSearch,
                  child: const Text('Search'),
                ),
              ],
            ),
          ),

          // ── Results ──
          Expanded(
            child: hospitalState.isLoading
                ? const Center(child: CircularProgressIndicator())
                : hospitalState.errorMessage != null
                    ? Center(
                        child: Text(
                          hospitalState.errorMessage!,
                          style: const TextStyle(color: AppTheme.errorColor),
                        ),
                      )
                    : hospitalState.hospitals.isEmpty
                        ? Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.local_hospital,
                                    size: 64,
                                    color: Colors.grey.shade300),
                                const SizedBox(height: AppTheme.spacingMd),
                                Text(
                                  'Search for hospitals by location',
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodyMedium,
                                ),
                              ],
                            ),
                          )
                        : ListView.builder(
                            padding:
                                const EdgeInsets.all(AppTheme.spacingMd),
                            itemCount: hospitalState.hospitals.length,
                            itemBuilder: (context, index) {
                              final hospital =
                                  hospitalState.hospitals[index];
                              return Card(
                                child: InkWell(
                                  onTap: () {
                                    ref
                                        .read(hospitalProvider.notifier)
                                        .selectHospital(hospital);
                                    Navigator.pushNamed(context,
                                        AppConstants.routeHospitalDetail);
                                  },
                                  borderRadius: BorderRadius.circular(
                                      AppTheme.radiusMd),
                                  child: Padding(
                                    padding: const EdgeInsets.all(
                                        AppTheme.spacingMd),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            Container(
                                              width: 48,
                                              height: 48,
                                              decoration: BoxDecoration(
                                                color: AppTheme.primaryColor
                                                    .withValues(alpha: 0.1),
                                                borderRadius:
                                                    BorderRadius.circular(
                                                        AppTheme.radiusSm),
                                              ),
                                              child: const Icon(
                                                Icons.local_hospital,
                                                color:
                                                    AppTheme.primaryColor,
                                              ),
                                            ),
                                            const SizedBox(
                                                width:
                                                    AppTheme.spacingMd),
                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment
                                                        .start,
                                                children: [
                                                  Text(
                                                    hospital.name,
                                                    style:
                                                        const TextStyle(
                                                      fontWeight:
                                                          FontWeight.w600,
                                                      fontSize: 16,
                                                    ),
                                                  ),
                                                  Text(
                                                    '${hospital.city}, ${hospital.state}',
                                                    style: const TextStyle(
                                                      color: AppTheme
                                                          .textSecondary,
                                                      fontSize: 13,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                            Column(
                                              children: [
                                                Row(
                                                  children: [
                                                    const Icon(Icons.star,
                                                        color:
                                                            Colors.amber,
                                                        size: 16),
                                                    Text(
                                                      ' ${hospital.rating}',
                                                      style:
                                                          const TextStyle(
                                                        fontWeight:
                                                            FontWeight
                                                                .w600,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ],
                                            ),
                                          ],
                                        ),
                                        const SizedBox(
                                            height: AppTheme.spacingSm),
                                        // Bed Info
                                        Row(
                                          children: [
                                            Icon(Icons.bed,
                                                size: 16,
                                                color: hospital
                                                        .hasAvailableBeds
                                                    ? AppTheme
                                                        .successColor
                                                    : AppTheme
                                                        .errorColor),
                                            const SizedBox(width: 4),
                                            Text(
                                              '${hospital.availableBeds} / ${hospital.totalBeds} beds available',
                                              style: TextStyle(
                                                fontSize: 12,
                                                color: hospital
                                                        .hasAvailableBeds
                                                    ? AppTheme
                                                        .successColor
                                                    : AppTheme
                                                        .errorColor,
                                                fontWeight:
                                                    FontWeight.w500,
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(
                                            height: AppTheme.spacingSm),
                                        // Specializations
                                        Wrap(
                                          spacing: 4,
                                          runSpacing: 4,
                                          children: hospital
                                              .specializations
                                              .take(3)
                                              .map((s) => Chip(
                                                    label: Text(s),
                                                    padding:
                                                        EdgeInsets.zero,
                                                    materialTapTargetSize:
                                                        MaterialTapTargetSize
                                                            .shrinkWrap,
                                                    labelStyle:
                                                        const TextStyle(
                                                            fontSize:
                                                                10),
                                                  ))
                                              .toList(),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
          ),
        ],
      ),
    );
  }
}
