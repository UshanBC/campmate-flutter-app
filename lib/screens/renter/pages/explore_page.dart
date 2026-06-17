import 'package:flutter/material.dart';

import '../../../constants/app_colors.dart';

class ExplorePage extends StatefulWidget {
  const ExplorePage({super.key});

  @override
  State<ExplorePage> createState() => _ExplorePageState();
}

class _ExplorePageState extends State<ExplorePage> {
  String _selectedFilter = 'all';

  @override
  Widget build(BuildContext context) {
    final bool showCampingSpots =
        _selectedFilter == 'all' || _selectedFilter == 'spots';
    final bool showProviders =
        _selectedFilter == 'all' || _selectedFilter == 'providers';

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextField(
            readOnly: true,
            decoration: InputDecoration(
              hintText: 'Search camping spots or gear...',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: IconButton(
                onPressed: () {},
                icon: const Icon(Icons.tune),
              ),
            ),
          ),

          const SizedBox(height: 16),

          Row(
            children: [
              _filterButton(
                label: 'All',
                value: 'all',
              ),
              const SizedBox(width: 8),
              _filterButton(
                label: 'Camping Spots',
                value: 'spots',
              ),
              const SizedBox(width: 8),
              _filterButton(
                label: 'Gear Providers',
                value: 'providers',
              ),
            ],
          ),

          const SizedBox(height: 20),

          Container(
            height: 260,
            width: double.infinity,
            decoration: BoxDecoration(
              color: const Color(0xFFDCEFE2),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: AppColors.borderColor,
              ),
            ),
            child: const Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.map_outlined,
                  size: 70,
                  color: AppColors.campGreen,
                ),
                SizedBox(height: 12),
                Text(
                  'Explore Map',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: AppColors.darkGreen,
                  ),
                ),
                SizedBox(height: 6),
                Text(
                  'Google Maps will be added in a later stage.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.black54,
                  ),
                ),
              ],
            ),
          ),

          if (showCampingSpots) ...[
            const SizedBox(height: 24),
            _sectionTitle(
              title: 'Nearby Camping Spots',
              onSeeAll: () {},
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 190,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: const [
                  _CampingSpotCard(
                    name: 'Hanthana Camping',
                    location: 'Kandy',
                    rating: '4.6',
                    imagePath: 'assets/images/camping_login.png',
                  ),
                  SizedBox(width: 12),
                  _CampingSpotCard(
                    name: 'Knuckles Camp',
                    location: 'Matale',
                    rating: '4.8',
                    imagePath: 'assets/images/camping_login.png',
                  ),
                  SizedBox(width: 12),
                  _CampingSpotCard(
                    name: 'Meemure Camp',
                    location: 'Kandy',
                    rating: '4.7',
                    imagePath: 'assets/images/camping_login.png',
                  ),
                ],
              ),
            ),
          ],

          if (showProviders) ...[
            const SizedBox(height: 24),
            _sectionTitle(
              title: 'Nearby Gear Providers',
              onSeeAll: () {},
            ),
            const SizedBox(height: 12),
            const _ProviderCard(
              name: 'Outdoor Hub Kandy',
              distance: '2.4 km away',
              rating: '4.7',
            ),
            const SizedBox(height: 10),
            const _ProviderCard(
              name: 'Camp Gear LK',
              distance: '3.1 km away',
              rating: '4.5',
            ),
          ],
        ],
      ),
    );
  }

  Widget _filterButton({
    required String label,
    required String value,
  }) {
    final bool selected = _selectedFilter == value;

    return Expanded(
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () {
          setState(() {
            _selectedFilter = value;
          });
        },
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: 8,
            vertical: 12,
          ),
          decoration: BoxDecoration(
            color: selected ? AppColors.campGreen : Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color:
                  selected ? AppColors.campGreen : AppColors.borderColor,
            ),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: selected ? Colors.white : Colors.black87,
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }

  Widget _sectionTitle({
    required String title,
    required VoidCallback onSeeAll,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        TextButton(
          onPressed: onSeeAll,
          child: const Text(
            'See All',
            style: TextStyle(
              color: AppColors.campGreen,
            ),
          ),
        ),
      ],
    );
  }
}

class _CampingSpotCard extends StatelessWidget {
  final String name;
  final String location;
  final String rating;
  final String imagePath;

  const _CampingSpotCard({
    required this.name,
    required this.location,
    required this.rating,
    required this.imagePath,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 155,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppColors.borderColor,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            height: 95,
            width: double.infinity,
            child: Image.asset(
              imagePath,
              fit: BoxFit.cover,
              errorBuilder: (
                BuildContext context,
                Object error,
                StackTrace? stackTrace,
              ) {
                return const ColoredBox(
                  color: Color(0xFFDCEFE2),
                  child: Center(
                    child: Icon(
                      Icons.landscape,
                      size: 50,
                      color: AppColors.campGreen,
                    ),
                  ),
                );
              },
            ),
          ),

          Expanded(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                10,
                8,
                10,
                6,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),

                  const SizedBox(height: 3),

                  Text(
                    location,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.black54,
                      fontSize: 12,
                    ),
                  ),

                  const Spacer(),

                  Row(
                    children: [
                      const Icon(
                        Icons.star,
                        size: 15,
                        color: Colors.amber,
                      ),
                      const SizedBox(width: 3),
                      Text(
                        rating,
                        style: const TextStyle(
                          fontSize: 12,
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
    );
  }
}

class _ProviderCard extends StatelessWidget {
  final String name;
  final String distance;
  final String rating;

  const _ProviderCard({
    required this.name,
    required this.distance,
    required this.rating,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: AppColors.borderColor,
        ),
      ),
      child: Row(
        children: [
          const CircleAvatar(
            radius: 27,
            backgroundColor: Color(0xFFDCEFE2),
            child: Icon(
              Icons.storefront_outlined,
              color: AppColors.campGreen,
            ),
          ),

          const SizedBox(width: 12),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 4),

                Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 8,
                  children: [
                    Text(
                      distance,
                      style: const TextStyle(
                        color: Colors.black54,
                        fontSize: 12,
                      ),
                    ),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.star,
                          color: Colors.amber,
                          size: 15,
                        ),
                        const SizedBox(width: 2),
                        Text(rating),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(width: 8),

          SizedBox(
            width: 76,
            height: 40,
            child: ElevatedButton(
              onPressed: () {},
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(76, 40),
                padding: EdgeInsets.zero,
              ),
              child: const Text('View'),
            ),
          ),
        ],
      ),
    );
  }
}
