import 'package:flutter/material.dart';

import '../../constants/app_colors.dart';
import '../../models/camping_spot.dart';

class CampingSpotDetailsScreen extends StatelessWidget {
  final CampingSpot campingSpot;

  const CampingSpotDetailsScreen({
    super.key,
    required this.campingSpot,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.lightBg,
      appBar: AppBar(
        title: const Text('Camping Spot Details'),
        backgroundColor: AppColors.campGreen,
        foregroundColor: Colors.white,
      ),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 24),
        children: [
          _SpotImage(
            imageUrl: campingSpot.imageUrl,
            height: 280,
          ),

          Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  campingSpot.name,
                  style: const TextStyle(
                    fontSize: 25,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 10),

                Row(
                  children: [
                    const Icon(
                      Icons.location_on_outlined,
                      color: AppColors.campGreen,
                    ),
                    const SizedBox(width: 7),
                    Expanded(
                      child: Text(
                        campingSpot.location,
                        style: const TextStyle(
                          color: Colors.black54,
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 18),

                _InformationCard(
                  children: [
                    _InformationRow(
                      icon: Icons.payments_outlined,
                      title: 'Entry fee',
                      value: campingSpot.entryFee <= 0
                          ? 'Free / Not specified'
                          : 'Rs. ${campingSpot.entryFee.toStringAsFixed(2)}',
                    ),
                    _InformationRow(
                      icon: Icons.phone_outlined,
                      title: 'Contact',
                      value:
                          campingSpot.contactNumber.trim().isEmpty
                              ? 'Not provided'
                              : campingSpot.contactNumber,
                    ),
                    _InformationRow(
                      icon: Icons.home_outlined,
                      title: 'Address',
                      value: campingSpot.address.trim().isEmpty
                          ? campingSpot.location
                          : campingSpot.address,
                    ),
                    _InformationRow(
                      icon: Icons.star,
                      title: 'Rating',
                      value: campingSpot.reviewCount == 0
                          ? 'No ratings yet'
                          : '${campingSpot.rating.toStringAsFixed(1)} (${campingSpot.reviewCount})',
                    ),
                  ],
                ),

                const SizedBox(height: 22),

                const Text(
                  'About this place',
                  style: TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 8),

                Text(
                  campingSpot.description.trim().isEmpty
                      ? 'No description available.'
                      : campingSpot.description,
                  style: const TextStyle(
                    height: 1.5,
                  ),
                ),

                const SizedBox(height: 22),

                const Text(
                  'Facilities',
                  style: TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 10),

                if (campingSpot.facilities.isEmpty)
                  const Text(
                    'No facilities listed.',
                    style: TextStyle(
                      color: Colors.black54,
                    ),
                  )
                else
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: campingSpot.facilities
                        .map(
                          (facility) => Chip(
                            avatar: const Icon(
                              Icons.check_circle_outline,
                              size: 18,
                              color: AppColors.campGreen,
                            ),
                            label: Text(facility),
                          ),
                        )
                        .toList(),
                  ),

                const SizedBox(height: 22),

                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEAF5ED),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.map_outlined,
                        color: AppColors.campGreen,
                      ),
                      SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Map navigation and distance will be added in Stage 11.',
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _InformationCard extends StatelessWidget {
  final List<Widget> children;

  const _InformationCard({
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: AppColors.borderColor,
        ),
      ),
      child: Column(
        children: children,
      ),
    );
  }
}

class _InformationRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;

  const _InformationRow({
    required this.icon,
    required this.title,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            icon,
            size: 20,
            color: AppColors.campGreen,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              title,
              style: const TextStyle(
                color: Colors.black54,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: const TextStyle(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SpotImage extends StatelessWidget {
  final String imageUrl;
  final double height;

  const _SpotImage({
    required this.imageUrl,
    required this.height,
  });

  @override
  Widget build(BuildContext context) {
    final String cleanUrl = imageUrl.trim();

    return SizedBox(
      width: double.infinity,
      height: height,
      child: cleanUrl.isEmpty
          ? const ColoredBox(
              color: Color(0xFFDCEFE2),
              child: Center(
                child: Icon(
                  Icons.landscape_outlined,
                  size: 80,
                  color: AppColors.campGreen,
                ),
              ),
            )
          : Image.network(
              cleanUrl,
              width: double.infinity,
              height: height,
              fit: BoxFit.cover,
              webHtmlElementStrategy:
                  WebHtmlElementStrategy.prefer,
              loadingBuilder: (
                context,
                child,
                progress,
              ) {
                if (progress == null) {
                  return child;
                }

                return const ColoredBox(
                  color: Color(0xFFDCEFE2),
                  child: Center(
                    child: CircularProgressIndicator(),
                  ),
                );
              },
              errorBuilder: (
                context,
                error,
                stackTrace,
              ) {
                return const ColoredBox(
                  color: Color(0xFFDCEFE2),
                  child: Center(
                    child: Icon(
                      Icons.broken_image_outlined,
                      size: 70,
                      color: AppColors.campGreen,
                    ),
                  ),
                );
              },
            ),
    );
  }
}
