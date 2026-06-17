import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../../../constants/app_colors.dart';
import '../../../models/camping_spot.dart';
import '../../../models/user_profile.dart';
import '../../../services/camping_spot_service.dart';
import '../../../services/location_service.dart';
import '../../../services/profile_service.dart';
import '../camping_map_screen.dart';
import '../camping_spot_details_screen.dart';

enum _ExploreFilter {
  all,
  campingSpots,
  providers,
}

class ExplorePage extends StatefulWidget {
  const ExplorePage({super.key});

  @override
  State<ExplorePage> createState() =>
      _ExplorePageState();
}

class _ExplorePageState extends State<ExplorePage> {
  static const LatLng _sriLanka =
      LatLng(7.8731, 80.7718);

  final CampingSpotService _spotService =
      CampingSpotService();
  final ProfileService _profileService =
      ProfileService();
  final LocationService _locationService =
      const LocationService();
  final MapController _mapController =
      MapController();
  final TextEditingController _searchController =
      TextEditingController();

  _ExploreFilter _filter = _ExploreFilter.all;
  String _search = '';
  LatLng? _currentLocation;
  bool _loadingLocation = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  bool _spotHasCoordinates(CampingSpot spot) {
    return spot.latitude >= -90 &&
        spot.latitude <= 90 &&
        spot.longitude >= -180 &&
        spot.longitude <= 180 &&
        !(spot.latitude == 0 && spot.longitude == 0);
  }

  Future<void> _findMe() async {
    if (_loadingLocation) return;

    setState(() {
      _loadingLocation = true;
    });

    try {
      final LatLng location =
          await _locationService.getCurrentLocation();

      if (!mounted) return;

      setState(() {
        _currentLocation = location;
      });

      _mapController.move(location, 13);
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            error
                .toString()
                .replaceFirst('Bad state: ', ''),
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _loadingLocation = false;
        });
      }
    }
  }

  String _distanceText(
    double latitude,
    double longitude,
  ) {
    if (_currentLocation == null) {
      return 'Distance unavailable';
    }

    final double km = _locationService.distanceKm(
      from: _currentLocation!,
      to: LatLng(latitude, longitude),
    );

    if (km < 1) {
      return '${(km * 1000).round()} m away';
    }

    return '${km.toStringAsFixed(1)} km away';
  }

  void _openProvider(UserProfile provider) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              20,
              4,
              20,
              24,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    _ProviderAvatar(
                      provider: provider,
                      size: 62,
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment:
                            CrossAxisAlignment.start,
                        children: [
                          Text(
                            provider.businessName,
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight:
                                  FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            provider.businessLocation
                                    .trim()
                                    .isEmpty
                                ? 'Location not provided'
                                : provider
                                    .businessLocation,
                            style: const TextStyle(
                              color: Colors.black54,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                if (provider.businessDescription
                    .trim()
                    .isNotEmpty)
                  Text(provider.businessDescription),
                if (provider.businessDescription
                    .trim()
                    .isNotEmpty)
                  const SizedBox(height: 12),
                Row(
                  children: [
                    const Icon(
                      Icons.near_me_outlined,
                      color: AppColors.campGreen,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      _distanceText(
                        provider.businessLatitude,
                        provider.businessLongitude,
                      ),
                    ),
                  ],
                ),
                if (provider.phone.trim().isNotEmpty) ...[
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      const Icon(
                        Icons.phone_outlined,
                        color: AppColors.campGreen,
                      ),
                      const SizedBox(width: 8),
                      Text(provider.phone),
                    ],
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<CampingSpot>>(
      stream: _spotService.getActiveCampingSpots(),
      builder: (context, spotSnapshot) {
        if (spotSnapshot.hasError) {
          return Center(
            child: Text(spotSnapshot.error.toString()),
          );
        }

        if (!spotSnapshot.hasData) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        }

        return StreamBuilder<List<UserProfile>>(
          stream:
              _profileService.getProvidersWithLocations(),
          builder: (context, providerSnapshot) {
            if (providerSnapshot.hasError) {
              return Center(
                child: Text(
                  providerSnapshot.error.toString(),
                ),
              );
            }

            if (!providerSnapshot.hasData) {
              return const Center(
                child: CircularProgressIndicator(),
              );
            }

            final String query =
                _search.trim().toLowerCase();

            final List<CampingSpot> allSpots =
                spotSnapshot.data!;
            final List<UserProfile> allProviders =
                providerSnapshot.data!;

            final List<CampingSpot> spots = allSpots
                .where((spot) {
                  return query.isEmpty ||
                      spot.name
                          .toLowerCase()
                          .contains(query) ||
                      spot.location
                          .toLowerCase()
                          .contains(query) ||
                      spot.description
                          .toLowerCase()
                          .contains(query);
                })
                .toList();

            final List<UserProfile> providers =
                allProviders.where((provider) {
              return query.isEmpty ||
                  provider.businessName
                      .toLowerCase()
                      .contains(query) ||
                  provider.businessLocation
                      .toLowerCase()
                      .contains(query) ||
                  provider.businessDescription
                      .toLowerCase()
                      .contains(query);
            }).toList();

            if (_currentLocation != null) {
              spots.sort((a, b) {
                final double aDistance =
                    _locationService.distanceKm(
                  from: _currentLocation!,
                  to: LatLng(
                    a.latitude,
                    a.longitude,
                  ),
                );

                final double bDistance =
                    _locationService.distanceKm(
                  from: _currentLocation!,
                  to: LatLng(
                    b.latitude,
                    b.longitude,
                  ),
                );

                return aDistance.compareTo(bDistance);
              });

              providers.sort((a, b) {
                final double aDistance =
                    _locationService.distanceKm(
                  from: _currentLocation!,
                  to: LatLng(
                    a.businessLatitude,
                    a.businessLongitude,
                  ),
                );

                final double bDistance =
                    _locationService.distanceKm(
                  from: _currentLocation!,
                  to: LatLng(
                    b.businessLatitude,
                    b.businessLongitude,
                  ),
                );

                return aDistance.compareTo(bDistance);
              });
            }

            return ListView(
              padding: const EdgeInsets.fromLTRB(
                14,
                14,
                14,
                28,
              ),
              children: [
                TextField(
                  controller: _searchController,
                  onChanged: (value) {
                    setState(() {
                      _search = value;
                    });
                  },
                  decoration: InputDecoration(
                    hintText:
                        'Search spots or gear providers',
                    prefixIcon:
                        const Icon(Icons.search),
                    suffixIcon: _search.trim().isEmpty
                        ? const Icon(Icons.tune_outlined)
                        : IconButton(
                            onPressed: () {
                              _searchController.clear();

                              setState(() {
                                _search = '';
                              });
                            },
                            icon:
                                const Icon(Icons.close),
                          ),
                  ),
                ),

                const SizedBox(height: 12),

                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _FilterChip(
                        label: 'All',
                        icon: Icons.explore_outlined,
                        selected:
                            _filter == _ExploreFilter.all,
                        onTap: () {
                          setState(() {
                            _filter =
                                _ExploreFilter.all;
                          });
                        },
                      ),
                      const SizedBox(width: 8),
                      _FilterChip(
                        label: 'Camping Spots',
                        icon: Icons.landscape_outlined,
                        selected: _filter ==
                            _ExploreFilter.campingSpots,
                        onTap: () {
                          setState(() {
                            _filter = _ExploreFilter
                                .campingSpots;
                          });
                        },
                      ),
                      const SizedBox(width: 8),
                      _FilterChip(
                        label: 'Gear Providers',
                        icon: Icons.storefront_outlined,
                        selected: _filter ==
                            _ExploreFilter.providers,
                        onTap: () {
                          setState(() {
                            _filter =
                                _ExploreFilter.providers;
                          });
                        },
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 14),

                ClipRRect(
                  borderRadius: BorderRadius.circular(18),
                  child: SizedBox(
                    height: 260,
                    child: Stack(
                      children: [
                        FlutterMap(
                          mapController: _mapController,
                          options: const MapOptions(
                            initialCenter: _sriLanka,
                            initialZoom: 7.2,
                            minZoom: 5,
                            maxZoom: 18,
                            interactionOptions:
                                InteractionOptions(
                              flags:
                                  InteractiveFlag.all,
                            ),
                          ),
                          children: [
                            TileLayer(
                              urlTemplate:
                                  'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                              userAgentPackageName:
                                  'com.example.campmate',
                            ),
                            MarkerLayer(
                              markers: [
                                if (_filter !=
                                    _ExploreFilter.providers)
                                  ...spots
                                      .where(
                                        _spotHasCoordinates,
                                      )
                                      .map(
                                        (spot) => Marker(
                                          point: LatLng(
                                            spot.latitude,
                                            spot.longitude,
                                          ),
                                          width: 46,
                                          height: 46,
                                          child:
                                              GestureDetector(
                                            onTap: () {
                                              Navigator.push(
                                                context,
                                                MaterialPageRoute(
                                                  builder:
                                                      (context) =>
                                                          CampingSpotDetailsScreen(
                                                    campingSpot:
                                                        spot,
                                                  ),
                                                ),
                                              );
                                            },
                                            child:
                                                const _SpotMarker(),
                                          ),
                                        ),
                                      ),
                                if (_filter !=
                                    _ExploreFilter
                                        .campingSpots)
                                  ...providers.map(
                                    (provider) => Marker(
                                      point: LatLng(
                                        provider
                                            .businessLatitude,
                                        provider
                                            .businessLongitude,
                                      ),
                                      width: 46,
                                      height: 46,
                                      child:
                                          GestureDetector(
                                        onTap: () {
                                          _openProvider(
                                            provider,
                                          );
                                        },
                                        child:
                                            const _ProviderMapMarker(),
                                      ),
                                    ),
                                  ),
                                if (_currentLocation != null)
                                  Marker(
                                    point:
                                        _currentLocation!,
                                    width: 46,
                                    height: 46,
                                    child:
                                        const _CurrentLocationMarker(),
                                  ),
                              ],
                            ),
                            RichAttributionWidget(
                              attributions: const [
                                TextSourceAttribution(
                                  'OpenStreetMap contributors',
                                ),
                              ],
                            ),
                          ],
                        ),
                        Positioned(
                          top: 10,
                          right: 10,
                          child: Column(
                            children: [
                              FloatingActionButton.small(
                                heroTag:
                                    'explore_my_location',
                                onPressed: _loadingLocation
                                    ? null
                                    : _findMe,
                                backgroundColor:
                                    Colors.white,
                                foregroundColor:
                                    AppColors.campGreen,
                                child: _loadingLocation
                                    ? const Padding(
                                        padding:
                                            EdgeInsets.all(
                                          10,
                                        ),
                                        child:
                                            CircularProgressIndicator(
                                          strokeWidth: 2,
                                        ),
                                      )
                                    : const Icon(
                                        Icons.my_location,
                                      ),
                              ),
                              const SizedBox(height: 8),
                              FloatingActionButton.small(
                                heroTag:
                                    'explore_full_map',
                                onPressed: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) =>
                                          const CampingMapScreen(),
                                    ),
                                  );
                                },
                                backgroundColor:
                                    Colors.white,
                                foregroundColor:
                                    AppColors.campGreen,
                                child: const Icon(
                                  Icons.fullscreen,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Positioned(
                          left: 10,
                          bottom: 10,
                          child: Container(
                            padding:
                                const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 7,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white
                                  .withOpacity(0.94),
                              borderRadius:
                                  BorderRadius.circular(
                                12,
                              ),
                            ),
                            child: const Row(
                              mainAxisSize:
                                  MainAxisSize.min,
                              children: [
                                _LegendDot(
                                  color: AppColors
                                      .campGreen,
                                ),
                                SizedBox(width: 5),
                                Text(
                                  'Spots',
                                  style: TextStyle(
                                    fontSize: 11,
                                  ),
                                ),
                                SizedBox(width: 10),
                                _LegendDot(
                                  color: Colors.orange,
                                ),
                                SizedBox(width: 5),
                                Text(
                                  'Providers',
                                  style: TextStyle(
                                    fontSize: 11,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                if (_filter !=
                    _ExploreFilter.providers) ...[
                  const SizedBox(height: 22),
                  _SectionHeader(
                    title: _currentLocation == null
                        ? 'Camping Spots'
                        : 'Nearby Camping Spots',
                    count: spots.length,
                  ),
                  const SizedBox(height: 10),
                  if (spots.isEmpty)
                    const _EmptySection(
                      message:
                          'No camping spots match your search.',
                    )
                  else
                    SizedBox(
                      height: 220,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount:
                            spots.length > 6 ? 6 : spots.length,
                        separatorBuilder:
                            (context, index) {
                          return const SizedBox(width: 10);
                        },
                        itemBuilder: (context, index) {
                          final CampingSpot spot =
                              spots[index];

                          return _CampingSpotCard(
                            spot: spot,
                            distance: _spotHasCoordinates(
                              spot,
                            )
                                ? _distanceText(
                                    spot.latitude,
                                    spot.longitude,
                                  )
                                : 'Map location unavailable',
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) =>
                                      CampingSpotDetailsScreen(
                                    campingSpot: spot,
                                  ),
                                ),
                              );
                            },
                          );
                        },
                      ),
                    ),
                ],

                if (_filter !=
                    _ExploreFilter.campingSpots) ...[
                  const SizedBox(height: 22),
                  _SectionHeader(
                    title: _currentLocation == null
                        ? 'Gear Providers'
                        : 'Nearby Gear Providers',
                    count: providers.length,
                  ),
                  const SizedBox(height: 10),
                  if (providers.isEmpty)
                    const _EmptySection(
                      message:
                          'No providers with map locations were found.',
                    )
                  else
                    SizedBox(
                      height: 170,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: providers.length > 6
                            ? 6
                            : providers.length,
                        separatorBuilder:
                            (context, index) {
                          return const SizedBox(width: 10);
                        },
                        itemBuilder: (context, index) {
                          final UserProfile provider =
                              providers[index];

                          return _ProviderCard(
                            provider: provider,
                            distance: _distanceText(
                              provider.businessLatitude,
                              provider.businessLongitude,
                            ),
                            onTap: () {
                              _openProvider(provider);
                            },
                          );
                        },
                      ),
                    ),
                ],
              ],
            );
          },
        );
      },
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  const _FilterChip({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      selected: selected,
      onSelected: (_) => onTap(),
      avatar: Icon(
        icon,
        size: 17,
        color: selected
            ? Colors.white
            : AppColors.campGreen,
      ),
      label: Text(label),
      selectedColor: AppColors.campGreen,
      backgroundColor: Colors.white,
      checkmarkColor: Colors.white,
      side: BorderSide(
        color: selected
            ? AppColors.campGreen
            : AppColors.borderColor,
      ),
      labelStyle: TextStyle(
        color: selected
            ? Colors.white
            : Colors.black87,
        fontWeight:
            selected ? FontWeight.bold : FontWeight.normal,
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  final int count;

  const _SectionHeader({
    required this.title,
    required this.count,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: const TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.bold,
              color: AppColors.darkGreen,
            ),
          ),
        ),
        Text(
          '$count found',
          style: const TextStyle(
            color: Colors.black54,
            fontSize: 12,
          ),
        ),
      ],
    );
  }
}

class _CampingSpotCard extends StatelessWidget {
  final CampingSpot spot;
  final String distance;
  final VoidCallback onTap;

  const _CampingSpotCard({
    required this.spot,
    required this.distance,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 230,
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Container(
            decoration: BoxDecoration(
              border: Border.all(
                color: AppColors.borderColor,
              ),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: double.infinity,
                  height: 115,
                  child: spot.imageUrl.trim().isEmpty
                      ? const ColoredBox(
                          color: Color(0xFFDCEFE2),
                          child: Icon(
                            Icons.landscape_outlined,
                            size: 42,
                            color: AppColors.campGreen,
                          ),
                        )
                      : Image.network(
                          spot.imageUrl.trim(),
                          fit: BoxFit.cover,
                          webHtmlElementStrategy:
                              WebHtmlElementStrategy.prefer,
                          errorBuilder: (
                            context,
                            error,
                            stackTrace,
                          ) {
                            return const ColoredBox(
                              color: Color(0xFFDCEFE2),
                              child: Icon(
                                Icons.landscape_outlined,
                                color:
                                    AppColors.campGreen,
                              ),
                            );
                          },
                        ),
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(10),
                    child: Column(
                      crossAxisAlignment:
                          CrossAxisAlignment.start,
                      children: [
                        Text(
                          spot.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          spot.location,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 11,
                            color: Colors.black54,
                          ),
                        ),
                        const Spacer(),
                        Row(
                          children: [
                            const Icon(
                              Icons.near_me_outlined,
                              size: 14,
                              color: AppColors.campGreen,
                            ),
                            const SizedBox(width: 4),
                            Expanded(
                              child: Text(
                                distance,
                                maxLines: 1,
                                overflow:
                                    TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 11,
                                  color:
                                      AppColors.campGreen,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ProviderCard extends StatelessWidget {
  final UserProfile provider;
  final String distance;
  final VoidCallback onTap;

  const _ProviderCard({
    required this.provider,
    required this.distance,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 230,
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              border: Border.all(
                color: AppColors.borderColor,
              ),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    _ProviderAvatar(
                      provider: provider,
                      size: 48,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        provider.businessName,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  provider.businessLocation.trim().isEmpty
                      ? 'Location not provided'
                      : provider.businessLocation,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 11,
                    color: Colors.black54,
                  ),
                ),
                const Spacer(),
                Row(
                  children: [
                    const Icon(
                      Icons.near_me_outlined,
                      size: 14,
                      color: Colors.orange,
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        distance,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 11,
                          color: Colors.orange,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ProviderAvatar extends StatelessWidget {
  final UserProfile provider;
  final double size;

  const _ProviderAvatar({
    required this.provider,
    required this.size,
  });

  @override
  Widget build(BuildContext context) {
    final String imageUrl =
        provider.profileImageUrl.trim();

    return Container(
      width: size,
      height: size,
      clipBehavior: Clip.antiAlias,
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        color: Color(0xFFFFE8C6),
      ),
      child: imageUrl.isEmpty
          ? const Icon(
              Icons.storefront,
              color: Colors.orange,
            )
          : Image.network(
              imageUrl,
              fit: BoxFit.cover,
              webHtmlElementStrategy:
                  WebHtmlElementStrategy.prefer,
              errorBuilder: (
                context,
                error,
                stackTrace,
              ) {
                return const Icon(
                  Icons.storefront,
                  color: Colors.orange,
                );
              },
            ),
    );
  }
}

class _SpotMarker extends StatelessWidget {
  const _SpotMarker();

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.campGreen,
        shape: BoxShape.circle,
        border: Border.all(
          color: Colors.white,
          width: 3,
        ),
      ),
      child: const Icon(
        Icons.landscape_outlined,
        color: Colors.white,
        size: 23,
      ),
    );
  }
}

class _ProviderMapMarker extends StatelessWidget {
  const _ProviderMapMarker();

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.orange,
        shape: BoxShape.circle,
        border: Border.all(
          color: Colors.white,
          width: 3,
        ),
      ),
      child: const Icon(
        Icons.storefront,
        color: Colors.white,
        size: 22,
      ),
    );
  }
}

class _CurrentLocationMarker extends StatelessWidget {
  const _CurrentLocationMarker();

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.blue,
        shape: BoxShape.circle,
        border: Border.all(
          color: Colors.white,
          width: 3,
        ),
      ),
      child: const Icon(
        Icons.person_pin_circle,
        color: Colors.white,
        size: 23,
      ),
    );
  }
}

class _LegendDot extends StatelessWidget {
  final Color color;

  const _LegendDot({
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 9,
      height: 9,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
      ),
    );
  }
}

class _EmptySection extends StatelessWidget {
  final String message;

  const _EmptySection({
    required this.message,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: AppColors.borderColor,
        ),
      ),
      child: Text(
        message,
        textAlign: TextAlign.center,
        style: const TextStyle(
          color: Colors.black54,
        ),
      ),
    );
  }
}
