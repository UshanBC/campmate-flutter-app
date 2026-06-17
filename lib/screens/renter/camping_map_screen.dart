import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../../constants/app_colors.dart';
import '../../models/camping_spot.dart';
import '../../services/camping_spot_service.dart';
import '../../services/location_service.dart';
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

  final MapController _mapController =
      MapController();

  final CampingSpotService _spotService =
      CampingSpotService();

  final LocationService _locationService =
      const LocationService();

  LatLng? _currentLocation;
  CampingSpot? _selectedSpot;
  bool _loadingLocation = false;

  bool _hasCoordinates(CampingSpot spot) {
    return spot.latitude >= -90 &&
        spot.latitude <= 90 &&
        spot.longitude >= -180 &&
        spot.longitude <= 180 &&
        !(spot.latitude == 0 &&
            spot.longitude == 0);
  }

  Future<void> _findMe() async {
    if (_loadingLocation) return;

    setState(() {
      _loadingLocation = true;
    });

    try {
      final LatLng location =
          await _locationService
              .getCurrentLocation();

      if (!mounted) return;

      setState(() {
        _currentLocation = location;
        _selectedSpot = null;
      });

      _mapController.move(location, 14);
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(
        SnackBar(
          content: Text(
            error
                .toString()
                .replaceFirst(
                  'Bad state: ',
                  '',
                ),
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

  String _distance(CampingSpot spot) {
    if (_currentLocation == null) {
      return 'Press My Location to calculate distance';
    }

    final double km =
        _locationService.distanceKm(
      from: _currentLocation!,
      to: LatLng(
        spot.latitude,
        spot.longitude,
      ),
    );

    if (km < 1) {
      return '${(km * 1000).round()} m away';
    }

    return '${km.toStringAsFixed(1)} km away';
  }

  void _selectSpot(CampingSpot spot) {
    setState(() {
      _selectedSpot = spot;
    });

    _mapController.move(
      LatLng(
        spot.latitude,
        spot.longitude,
      ),
      14,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor:
          AppColors.lightBg,
      appBar: AppBar(
        title: const Text(
          'Camping Spot Map',
        ),
        backgroundColor:
            AppColors.campGreen,
        foregroundColor:
            Colors.white,
        actions: [
          IconButton(
            tooltip: 'My Location',
            onPressed: _findMe,
            icon: _loadingLocation
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child:
                        CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : const Icon(
                    Icons.my_location,
                  ),
          ),
        ],
      ),
      body: StreamBuilder<
          List<CampingSpot>>(
        stream:
            _spotService.getActiveCampingSpots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
              child: Text(
                snapshot.error.toString(),
              ),
            );
          }

          if (!snapshot.hasData) {
            return const Center(
              child:
                  CircularProgressIndicator(),
            );
          }

          final List<CampingSpot> spots =
              snapshot.data!
                  .where(_hasCoordinates)
                  .toList();

          return Stack(
            children: [
              FlutterMap(
                mapController:
                    _mapController,
                options:
                    const MapOptions(
                  initialCenter:
                      _sriLanka,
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
                          child:
                              GestureDetector(
                            onTap: () {
                              _selectSpot(
                                spot,
                              );
                            },
                            child: Container(
                              decoration:
                                  BoxDecoration(
                                color: _selectedSpot
                                            ?.id ==
                                        spot.id
                                    ? Colors
                                        .orange
                                    : AppColors
                                        .campGreen,
                                shape:
                                    BoxShape.circle,
                                border:
                                    Border.all(
                                  color:
                                      Colors.white,
                                  width: 3,
                                ),
                              ),
                              child:
                                  const Icon(
                                Icons
                                    .landscape_outlined,
                                color:
                                    Colors.white,
                              ),
                            ),
                          ),
                        ),
                      ),
                      if (_currentLocation !=
                          null)
                        Marker(
                          point:
                              _currentLocation!,
                          width: 48,
                          height: 48,
                          child: Container(
                            decoration:
                                BoxDecoration(
                              color:
                                  Colors.blue,
                              shape:
                                  BoxShape.circle,
                              border:
                                  Border.all(
                                color:
                                    Colors.white,
                                width: 3,
                              ),
                            ),
                            child: const Icon(
                              Icons
                                  .person_pin_circle,
                              color:
                                  Colors.white,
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
                      BorderRadius.circular(
                    12,
                  ),
                  child: Padding(
                    padding:
                        const EdgeInsets
                            .symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    child: Text(
                      '${spots.length} camping spot${spots.length == 1 ? '' : 's'} on map',
                      style:
                          const TextStyle(
                        fontWeight:
                            FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ),

              if (_selectedSpot != null)
                Positioned(
                  left: 12,
                  right: 12,
                  bottom: 16,
                  child: _SelectedSpotCard(
                    spot: _selectedSpot!,
                    distance:
                        _distance(
                      _selectedSpot!,
                    ),
                    onClose: () {
                      setState(() {
                        _selectedSpot =
                            null;
                      });
                    },
                    onDetails: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder:
                              (context) =>
                                  CampingSpotDetailsScreen(
                            campingSpot:
                                _selectedSpot!,
                          ),
                        ),
                      );
                    },
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _SelectedSpotCard
    extends StatelessWidget {
  final CampingSpot spot;
  final String distance;
  final VoidCallback onClose;
  final VoidCallback onDetails;

  const _SelectedSpotCard({
    required this.spot,
    required this.distance,
    required this.onClose,
    required this.onDetails,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      elevation: 7,
      borderRadius:
          BorderRadius.circular(16),
      child: Padding(
        padding:
            const EdgeInsets.all(12),
        child: Row(
          children: [
            ClipRRect(
              borderRadius:
                  BorderRadius.circular(
                12,
              ),
              child: SizedBox(
                width: 90,
                height: 90,
                child: spot.imageUrl
                        .trim()
                        .isEmpty
                    ? const ColoredBox(
                        color: Color(
                          0xFFDCEFE2,
                        ),
                        child: Icon(
                          Icons
                              .landscape_outlined,
                          color: AppColors
                              .campGreen,
                        ),
                      )
                    : Image.network(
                        spot.imageUrl
                            .trim(),
                        fit: BoxFit.cover,
                        webHtmlElementStrategy:
                            WebHtmlElementStrategy
                                .prefer,
                        errorBuilder: (
                          context,
                          error,
                          stackTrace,
                        ) {
                          return const ColoredBox(
                            color: Color(
                              0xFFDCEFE2,
                            ),
                            child: Icon(
                              Icons
                                  .broken_image_outlined,
                            ),
                          );
                        },
                      ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment:
                    CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          spot.name,
                          maxLines: 1,
                          overflow:
                              TextOverflow
                                  .ellipsis,
                          style:
                              const TextStyle(
                            fontSize: 16,
                            fontWeight:
                                FontWeight
                                    .bold,
                          ),
                        ),
                      ),
                      IconButton(
                        onPressed: onClose,
                        icon:
                            const Icon(
                          Icons.close,
                          size: 20,
                        ),
                      ),
                    ],
                  ),
                  Text(
                    spot.location,
                    maxLines: 1,
                    overflow:
                        TextOverflow.ellipsis,
                    style: const TextStyle(
                      color:
                          Colors.black54,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    distance,
                    style: const TextStyle(
                      color:
                          AppColors.campGreen,
                      fontWeight:
                          FontWeight.w600,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    width:
                        double.infinity,
                    height: 34,
                    child:
                        ElevatedButton(
                      onPressed: onDetails,
                      child: const Text(
                        'View Details',
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
