import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../../constants/app_colors.dart';
import '../../models/user_profile.dart';
import '../../services/location_service.dart';
import '../../services/profile_service.dart';

class ProviderLocationPickerScreen extends StatefulWidget {
  final UserProfile profile;

  const ProviderLocationPickerScreen({
    super.key,
    required this.profile,
  });

  @override
  State<ProviderLocationPickerScreen> createState() =>
      _ProviderLocationPickerScreenState();
}

class _ProviderLocationPickerScreenState
    extends State<ProviderLocationPickerScreen> {
  static const LatLng _sriLanka =
      LatLng(7.8731, 80.7718);

  final MapController _mapController = MapController();
  final ProfileService _profileService = ProfileService();
  final LocationService _locationService =
      const LocationService();

  LatLng? _selectedLocation;
  bool _loadingLocation = false;
  bool _saving = false;

  @override
  void initState() {
    super.initState();

    if (widget.profile.hasBusinessCoordinates) {
      _selectedLocation = LatLng(
        widget.profile.businessLatitude,
        widget.profile.businessLongitude,
      );
    }
  }

  Future<void> _useCurrentLocation() async {
    if (_loadingLocation) return;

    setState(() {
      _loadingLocation = true;
    });

    try {
      final LatLng location =
          await _locationService.getCurrentLocation();

      if (!mounted) return;

      setState(() {
        _selectedLocation = location;
      });

      _mapController.move(location, 15);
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

  Future<void> _saveLocation() async {
    final LatLng? location = _selectedLocation;

    if (location == null || _saving) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Tap the map to select your business location.',
          ),
        ),
      );
      return;
    }

    setState(() {
      _saving = true;
    });

    try {
      await _profileService.updateBusinessMapLocation(
        latitude: location.latitude,
        longitude: location.longitude,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Business map location saved.',
          ),
        ),
      );

      Navigator.pop(context);
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(error.toString()),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _saving = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final LatLng initialPoint =
        _selectedLocation ?? _sriLanka;

    return Scaffold(
      backgroundColor: AppColors.lightBg,
      appBar: AppBar(
        title: const Text('Set Business Location'),
        backgroundColor: AppColors.campGreen,
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            color: Colors.white,
            child: const Text(
              'Tap the exact location of your gear business on the map.',
              textAlign: TextAlign.center,
            ),
          ),
          Expanded(
            child: FlutterMap(
              mapController: _mapController,
              options: MapOptions(
                initialCenter: initialPoint,
                initialZoom:
                    _selectedLocation == null ? 7.4 : 15,
                minZoom: 5,
                maxZoom: 18,
                onTap: (tapPosition, point) {
                  setState(() {
                    _selectedLocation = point;
                  });
                },
              ),
              children: [
                TileLayer(
                  urlTemplate:
                      'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                  userAgentPackageName:
                      'com.example.campmate',
                ),
                if (_selectedLocation != null)
                  MarkerLayer(
                    markers: [
                      Marker(
                        point: _selectedLocation!,
                        width: 58,
                        height: 58,
                        child: const _ProviderMarker(),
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
          ),
          Container(
            padding: const EdgeInsets.fromLTRB(
              14,
              12,
              14,
              18,
            ),
            color: Colors.white,
            child: Column(
              children: [
                if (_selectedLocation != null)
                  Text(
                    'Latitude: ${_selectedLocation!.latitude.toStringAsFixed(6)}   '
                    'Longitude: ${_selectedLocation!.longitude.toStringAsFixed(6)}',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 12,
                      color: Colors.black54,
                    ),
                  ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _loadingLocation
                            ? null
                            : _useCurrentLocation,
                        icon: _loadingLocation
                            ? const SizedBox(
                                width: 17,
                                height: 17,
                                child:
                                    CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : const Icon(
                                Icons.my_location,
                              ),
                        label: const Text(
                          'Use My Location',
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed:
                            _saving ? null : _saveLocation,
                        icon: _saving
                            ? const SizedBox(
                                width: 17,
                                height: 17,
                                child:
                                    CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : const Icon(Icons.save_outlined),
                        label: const Text('Save'),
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
  }
}

class _ProviderMarker extends StatelessWidget {
  const _ProviderMarker();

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
        boxShadow: const [
          BoxShadow(
            color: Colors.black26,
            blurRadius: 5,
          ),
        ],
      ),
      child: const Icon(
        Icons.storefront,
        color: Colors.white,
        size: 28,
      ),
    );
  }
}
