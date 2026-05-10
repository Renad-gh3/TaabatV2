// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:frontend/core/user_session.dart';
import '../../services/api_service.dart';
import '../../l10n/app_localizations.dart';
import 'package:geolocator/geolocator.dart';
import 'package:frontend/screens/shopper/statistics_screen.dart';

class FarmsPage extends StatefulWidget {
  const FarmsPage({super.key});
  @override
  State<FarmsPage> createState() => _FermsPageState();
}

class _FermsPageState extends State<FarmsPage> {
  List farms = [];
  bool loading = true;

  final TextEditingController _farmSearchController = TextEditingController();

  final Set<String> _selectedFruitFilters = {};

  String _distanceSort = 'none'; // none / nearest / farthest

  bool _showFilters = false;

  @override
  void initState() {
    super.initState();
    loadFarms();
  }

  Future<void> loadFarms() async {
    try {
      final data = await ApiService.getAllFarms();

      if (!mounted) return;

      setState(() {
        farms = data.where((f) => f['is_open'] == true).toList();
        loading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() => loading = false);
    }
  }

  @override
  void dispose() {
    _farmSearchController.dispose();
    super.dispose();
  }

  // ===================  FILTERED FARMS ====================

  List get _filteredFarms {
    final query = _farmSearchController.text.trim().toLowerCase();

    List result = farms.where((farm) {
      final name = (farm['name'] ?? '').toString().toLowerCase();
      final location = (farm['location'] ?? '').toString().toLowerCase();

      final fruits =
          (farm['fruits'] as List?)?.map((e) => e.toString()).toList() ?? [];

      final matchesSearch =
          query.isEmpty || name.contains(query) || location.contains(query);

      final matchesFruits =
          _selectedFruitFilters.isEmpty ||
          fruits.any((fruit) => _selectedFruitFilters.contains(fruit));

      return matchesSearch && matchesFruits;
    }).toList();

    if (_distanceSort == 'nearest') {
      result.sort((a, b) => _distanceKmValue(a).compareTo(_distanceKmValue(b)));
    } else if (_distanceSort == 'farthest') {
      result.sort((a, b) => _distanceKmValue(b).compareTo(_distanceKmValue(a)));
    }

    return result;
  }

  List<String> get _availableFruits {
    final Set<String> result = {};

    for (final farm in farms) {
      final fruits =
          (farm['fruits'] as List?)?.map((e) => e.toString()).toList() ?? [];
      result.addAll(fruits);
    }

    return result.toList()..sort();
  }

  double _distanceKmValue(dynamic farm) {
    if (UserSession.user['latitude'] == null ||
        UserSession.user['longitude'] == null ||
        farm['latitude'] == null ||
        farm['longitude'] == null) {
      return 0.0;
    }

    final userLat = (UserSession.user['latitude'] as num).toDouble();
    final userLng = (UserSession.user['longitude'] as num).toDouble();
    final farmLat = (farm['latitude'] as num).toDouble();
    final farmLng = (farm['longitude'] as num).toDouble();

    return Geolocator.distanceBetween(userLat, userLng, farmLat, farmLng) /
        1000;
  }

  Widget _buildFarmFilters() {
    final tr = AppLocalizations.of(context)!;

    final fruits = _availableFruits;

    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _farmSearchController,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  hintText: tr.searchFarms,
                  hintStyle: TextStyle(color: Colors.grey.shade500),
                  prefixIcon: Icon(Icons.search, color: Colors.green[700]),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 14,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(
                      color: const Color.fromARGB(
                        255,
                        50,
                        125,
                        52,
                      ).withOpacity(0.2),
                      width: 1.2,
                    ),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide(
                      color: Colors.green.withOpacity(0.2),
                      width: 1.2,
                    ),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide(
                      color: Colors.orange.shade400,
                      width: 1.5,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            IconButton(
              onPressed: () {
                setState(() {
                  _showFilters = !_showFilters;
                });
              },
              icon: Icon(Icons.tune, color: Colors.green[800]),
            ),
          ],
        ),

        if (_showFilters) ...[
          const SizedBox(height: 14),

          // Distance filter
          Align(
            alignment: Alignment.centerLeft,
            child: Text(
              tr.sortByDistance,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: Colors.green[900],
              ),
            ),
          ),
          const SizedBox(height: 8),

          Wrap(
            spacing: 8,
            children: [
              ChoiceChip(
                label: Text(tr.none),
                selected: _distanceSort == 'none',
                selectedColor: Colors.green[100],
                onSelected: (_) {
                  setState(() => _distanceSort = 'none');
                },
              ),
              ChoiceChip(
                label: Text(tr.nearestFirst),
                selected: _distanceSort == 'nearest',
                selectedColor: Colors.green[100],
                onSelected: (_) {
                  setState(() => _distanceSort = 'nearest');
                },
              ),
              ChoiceChip(
                label: Text(tr.farthestFirst),
                selected: _distanceSort == 'farthest',
                selectedColor: Colors.green[100],
                onSelected: (_) {
                  setState(() => _distanceSort = 'farthest');
                },
              ),
            ],
          ),

          const SizedBox(height: 16),

          // Fruit filter
          Align(
            alignment: Alignment.centerLeft,
            child: Text(
              tr.filterByAvailableFruits,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: Colors.green[900],
              ),
            ),
          ),
          const SizedBox(height: 8),

          Align(
            alignment: Alignment.centerLeft,
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                ChoiceChip(
                  label: Text(tr.all),
                  selected: _selectedFruitFilters.isEmpty,
                  selectedColor: Colors.green[100],
                  onSelected: (_) {
                    setState(() => _selectedFruitFilters.clear());
                  },
                ),
                ...fruits.map((fruit) {
                  final selected = _selectedFruitFilters.contains(fruit);

                  return FilterChip(
                    label: Text(fruit),
                    selected: selected,
                    selectedColor: Colors.green[100],
                    checkmarkColor: Colors.green[900],
                    onSelected: (value) {
                      setState(() {
                        if (value) {
                          _selectedFruitFilters.add(fruit);
                        } else {
                          _selectedFruitFilters.remove(fruit);
                        }
                      });
                    },
                  );
                }),
              ],
            ),
          ),
        ],
      ],
    );
  }

  //tr.exploreFarms
  @override
  Widget build(BuildContext context) {
    final tr = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: const Color(0xFFF0F0F0),

      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(80),
        child: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFFFFD700), Color(0xFFFF8C00)],
            ),
          ),
          child: AppBar(
            toolbarHeight: 80,
            backgroundColor: Colors.transparent,
            elevation: 0,
            centerTitle: true,
            title: Text(
              tr.exploreFarms,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
      ),

      body: loading
          ? const Center(child: CircularProgressIndicator())
          : farms.isEmpty
          ? Center(
              child: Text(tr.noFarmsAvailable, style: TextStyle(fontSize: 16)),
            )
          : Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: _buildFarmFilters(),
                ),

                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: _filteredFarms.length,
                    itemBuilder: (context, index) {
                      final farm = _filteredFarms[index];

                      return Container(
                        margin: const EdgeInsets.only(bottom: 14),
                        padding: const EdgeInsets.all(14),

                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),

                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.1),
                              blurRadius: 8,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            /// FARM IMAGE
                            Container(
                              width: 58,
                              height: 58,

                              decoration: BoxDecoration(
                                color: Colors.green.withOpacity(0.08),
                                borderRadius: BorderRadius.circular(16),
                              ),

                              child: Icon(
                                Icons.agriculture_rounded,
                                color: Colors.green[700],
                                size: 28,
                              ),
                            ),

                            const SizedBox(width: 14),

                            /// FARM INFO
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  /// NAME + DISTANCE
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          farm['name'] ?? tr.unnamedFarm,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            fontSize: 15,
                                            fontWeight: FontWeight.w700,
                                            color: Colors.green[900],
                                          ),
                                        ),
                                      ),

                                      const SizedBox(width: 8),

                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 10,
                                          vertical: 5,
                                        ),

                                        decoration: BoxDecoration(
                                          color: Colors.orange.withOpacity(
                                            0.08,
                                          ),
                                          borderRadius: BorderRadius.circular(
                                            20,
                                          ),
                                        ),

                                        child: Text(
                                          "${_distanceKmValue(farm).toStringAsFixed(1)} km",
                                          style: TextStyle(
                                            fontSize: 11,
                                            fontWeight: FontWeight.w700,
                                            color: Colors.orange[800],
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),

                                  const SizedBox(height: 5),

                                  /// LOCATION
                                  Row(
                                    children: [
                                      Icon(
                                        Icons.location_on_outlined,
                                        size: 14,
                                        color: Colors.grey[600],
                                      ),

                                      const SizedBox(width: 4),

                                      Expanded(
                                        child: Text(
                                          farm['location'] ?? tr.noLocation,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            fontSize: 11.5,
                                            color: Colors.grey[700],
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),

                                  const SizedBox(height: 10),

                                  /// FRUITS + DASHBOARD
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Wrap(
                                          spacing: 6,
                                          runSpacing: 6,
                                          children: (farm['fruits'] ?? [])
                                              .take(3)
                                              .map<Widget>((fruit) {
                                                return Container(
                                                  padding:
                                                      const EdgeInsets.symmetric(
                                                        horizontal: 10,
                                                        vertical: 5,
                                                      ),

                                                  decoration: BoxDecoration(
                                                    color: Colors.green
                                                        .withOpacity(0.08),
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                          20,
                                                        ),
                                                  ),

                                                  child: Text(
                                                    fruit.toString(),
                                                    style: TextStyle(
                                                      fontSize: 10.5,
                                                      fontWeight:
                                                          FontWeight.w600,
                                                      color: Colors.green[800],
                                                    ),
                                                  ),
                                                );
                                              })
                                              .toList(),
                                        ),
                                      ),

                                      const SizedBox(width: 8),

                                      Material(
                                        color: Colors.orange.withOpacity(0.08),
                                        borderRadius: BorderRadius.circular(12),

                                        child: InkWell(
                                          borderRadius: BorderRadius.circular(
                                            12,
                                          ),

                                          onTap: () {
                                            Navigator.push(
                                              context,
                                              MaterialPageRoute(
                                                builder: (_) =>
                                                    StatisticsScreen(
                                                      farmId:
                                                          farm['farm_id'] ??
                                                          farm['id'],
                                                    ),
                                              ),
                                            );
                                          },

                                          child: Padding(
                                            padding: const EdgeInsets.all(10),

                                            child: Icon(
                                              Icons.dashboard_rounded,
                                              size: 20,
                                              color: Colors.orange[800],
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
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
