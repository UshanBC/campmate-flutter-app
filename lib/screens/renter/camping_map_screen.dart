import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../../constants/app_colors.dart';
import '../../models/camping_spot.dart';
import '../../models/user_profile.dart';
import '../../services/camping_spot_service.dart';
import '../../services/location_service.dart';
import '../../services/profile_service.dart';
import 'camping_spot_details_screen.dart';

class CampingMapScreen extends StatefulWidget {
  const CampingMapScreen({super.key});

  @override
  State<CampingMapScreen> createState() =>
      _CampingMapScreenState();
}

class _CampingMapScreenState
    extends State<CampingMapScreen> {
  static const LatLng _sriLanka =
      LatLng(7.8731, 80.7718);

  final MapController _mapController = MapController();
  final CampingSpotService _spotService =
      CampingSpotService();
  final ProfileService _profileService =
      ProfileService();
  final LocationService _locationService =
      const LocationService();

  LatLng? _currentLocation;
  CampingSpot? _selectedSpot;
  UserProfile? _selectedProvider;
  bool _loadingLocation = false;

  bool _hasCoordinates(CampingSpot spot) {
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
        _selectedSpot = null;
        _selectedProvider = null;
      });

      _mapController.move(location, 14);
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

  String _distance(
    double latitude,
    double longitude,
  ) {
    if (_currentLocation == null) {
      return 'Use My Location to calculate distance';
    }

    final double km = _locationService.distanceKm(
      from: _currentLocation!,
      to: LatLng(latitude, longitude),
    );

    return km < 1
        ? '${(km * 1000).round()} m away'
        : '${km.toStringAsFixed(1)} km away';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.lightBg,
      appBar: AppBar(
        title: const Text('CampMate Map'),
        backgroundColor: AppColors.campGreen,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            tooltip: 'My Location',
            onPressed:
                _loadingLocation ? null : _findMe,
            icon: _loadingLocation
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : const Icon(Icons.my_location),
          ),
        ],
      ),
      body: StreamBuilder<List<CampingSpot>>(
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

              final List<CampingSpot> spots =
                  spotSnapshot.data!
                      .where(_hasCoordinates)
                      .toList();

              final List<UserProfile> providers =
                  providerSnapshot.data!;

              return Stack(
                children: [
                  FlutterMap(
                    mapController: _mapController,
                    options: const MapOptions(
                      initialCenter: _sriLanka,
                      initialZoom: 7.4,
                      minZoom: 5,
                      maxZoom: 18,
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
                          ...spots.map(
                            (spot) => Marker(
                              point: LatLng(
                                spot.latitude,
                                spot.longitude,
                              ),
                              width: 52,
                              height: 52,
                              child: GestureDetector(
                                onTap: () {
                                  setState(() {
                                    _selectedSpot = spot;
                                    _selectedProvider =
                                        null;
                                  });
                                },
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: _selectedSpot?.id ==
                                            spot.id
                                        ? AppColors.darkGreen
                                        : AppColors
                                            .campGreen,
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: Colors.white,
                                      width: 3,
                                    ),
                                  ),
                                  child: const Icon(
                                    Icons
                                        .landscape_outlined,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          ...providers.map(
                            (provider) => Marker(
                              point: LatLng(
                                provider.businessLatitude,
                                provider.businessLongitude,
                              ),
                              width: 52,
                              height: 52,
                              child: GestureDetector(
                                onTap: () {
                                  setState(() {
                                    _selectedProvider =
                                        provider;
                                    _selectedSpot = null;
                                  });
                                },
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: _selectedProvider
                                                ?.uid ==
                                            provider.uid
                                        ? Colors.deepOrange
                                        : Colors.orange,
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: Colors.white,
                                      width: 3,
                                    ),
                                  ),
                                  child: const Icon(
                                    Icons.storefront,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          if (_currentLocation != null)
                            Marker(
                              point: _currentLocation!,
                              width: 50,
                              height: 50,
                              child: Container(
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
                                ),
                              ),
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
                    top: 12,
                    left: 12,
                    right: 12,
                    child: Material(
                      elevation: 3,
                      borderRadius:
                          BorderRadius.circular(12),
                      child: Padding(
                        padding:
                            const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 10,
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                '${spots.length} spots • '
                                '${providers.length} providers',
                                style: const TextStyle(
                                  fontWeight:
                                      FontWeight.bold,
                                ),
                              ),
                            ),
                            const _MapLegend(
                              color:
                                  AppColors.campGreen,
                              text: 'Spot',
                            ),
                            const SizedBox(width: 8),
                            const _MapLegend(
                              color: Colors.orange,
                              text: 'Provider',
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  if (_selectedSpot != null)
                    Positioned(
                      left: 12,
                      right: 12,
                      bottom: 16,
                      child: _MapInfoCard(
                        icon: Icons.landscape_outlined,
                        iconColor:
                            AppColors.campGreen,
                        title: _selectedSpot!.name,
                        subtitle:
                            _selectedSpot!.location,
                        distance: _distance(
                          _selectedSpot!.latitude,
                          _selectedSpot!.longitude,
                        ),
                        buttonText: 'View Spot',
                        onClose: () {
                          setState(() {
                            _selectedSpot = null;
                          });
                        },
                        onAction: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) =>
                                  CampingSpotDetailsScreen(
                                campingSpot:
                                    _selectedSpot!,
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  if (_selectedProvider != null)
                    Positioned(
                      left: 12,
                      right: 12,
                      bottom: 16,
                      child: _MapInfoCard(
                        icon: Icons.storefront,
                        iconColor: Colors.orange,
                        title: _selectedProvider!
                            .businessName,
                        subtitle: _selectedProvider!
                                .businessLocation
                                .trim()
                                .isEmpty
                            ? 'Location not provided'
                            : _selectedProvider!
                                .businessLocation,
                        distance: _distance(
                          _selectedProvider!
                              .businessLatitude,
                          _selectedProvider!
                              .businessLongitude,
                        ),
                        buttonText: 'Close',
                        onClose: () {
                          setState(() {
                            _selectedProvider = null;
                          });
                        },
                        onAction: () {
                          setState(() {
                            _selectedProvider = null;
                          });
                        },
                      ),
                    ),
                ],
              );
            },
          );
        },
      ),
    );
  }
}

class _MapInfoCard extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final String subtitle;
  final String distance;
  final String buttonText;
  final VoidCallback onClose;
  final VoidCallback onAction;

  const _MapInfoCard({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.distance,
    required this.buttonText,
    required this.onClose,
    required this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      elevation: 6,
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            CircleAvatar(
              backgroundColor:
                  iconColor.withOpacity(0.12),
              child: Icon(
                icon,
                color: iconColor,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment:
                    CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.black54,
                      fontSize: 12,
                    ),
                  ),
                  Text(
                    distance,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: iconColor,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            TextButton(
              onPressed: onAction,
              child: Text(buttonText),
            ),
            IconButton(
              onPressed: onClose,
              icon: const Icon(Icons.close),
            ),
          ],
        ),
      ),
    );
  }
}

class _MapLegend extends StatelessWidget {
  final Color color;
  final String text;

  const _MapLegend({
    required this.color,
    required this.text,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 9,
          height: 9,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 4),
        Text(
          text,
          style: const TextStyle(fontSize: 10),
        ),
      ],
    );
  }
}
