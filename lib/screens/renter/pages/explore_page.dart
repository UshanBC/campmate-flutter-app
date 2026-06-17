import 'package:flutter/material.dart';

import '../../../constants/app_colors.dart';
import '../../../models/camping_spot.dart';
import '../../../services/camping_spot_service.dart';
import '../camping_spot_details_screen.dart';

class ExplorePage extends StatefulWidget {
  const ExplorePage({super.key});

  @override
  State<ExplorePage> createState() => _ExplorePageState();
}

class _ExplorePageState extends State<ExplorePage> {
  final CampingSpotService _spotService = CampingSpotService();

  final TextEditingController _searchController = TextEditingController();

  String _searchText = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _openDetails(CampingSpot spot) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => CampingSpotDetailsScreen(campingSpot: spot),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<CampingSpot>>(
      stream: _spotService.getActiveCampingSpots(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return _ExploreError(message: snapshot.error.toString());
        }

        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        final List<CampingSpot> allSpots = snapshot.data ?? [];

        final String query = _searchText.trim().toLowerCase();

        final List<CampingSpot> spots = allSpots.where((spot) {
          return query.isEmpty ||
              spot.name.toLowerCase().contains(query) ||
              spot.location.toLowerCase().contains(query) ||
              spot.description.toLowerCase().contains(query) ||
              spot.facilities.any(
                (facility) => facility.toLowerCase().contains(query),
              );
        }).toList();

        return CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Discover Camping Spots',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: AppColors.darkGreen,
                      ),
                    ),

                    const SizedBox(height: 6),

                    const Text(
                      'Find camping locations and view their facilities.',
                      style: TextStyle(color: Colors.black54),
                    ),

                    const SizedBox(height: 16),

                    TextField(
                      controller: _searchController,
                      onChanged: (value) {
                        setState(() {
                          _searchText = value;
                        });
                      },
                      decoration: InputDecoration(
                        hintText: 'Search by name, location or facility',
                        prefixIcon: const Icon(Icons.search),
                        suffixIcon: _searchText.trim().isEmpty
                            ? null
                            : IconButton(
                                onPressed: () {
                                  _searchController.clear();

                                  setState(() {
                                    _searchText = '';
                                  });
                                },
                                icon: const Icon(Icons.close),
                              ),
                      ),
                    ),

                    const SizedBox(height: 18),

                    Text(
                      '${spots.length} camping spot${spots.length == 1 ? '' : 's'}',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            if (spots.isEmpty)
              SliverFillRemaining(
                hasScrollBody: false,
                child: _EmptyExplore(hasAnySpot: allSpots.isNotEmpty),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(12, 4, 12, 24),
                sliver: SliverLayoutBuilder(
                  builder: (context, constraints) {
                    final double width = constraints.crossAxisExtent;

                    int columns = 1;

                    if (width >= 1100) {
                      columns = 4;
                    } else if (width >= 750) {
                      columns = 3;
                    } else if (width >= 520) {
                      columns = 2;
                    }

                    return SliverGrid(
                      delegate: SliverChildBuilderDelegate((context, index) {
                        final CampingSpot spot = spots[index];

                        return _CampingSpotCard(
                          spot: spot,
                          onTap: () {
                            _openDetails(spot);
                          },
                        );
                      }, childCount: spots.length),
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: columns,
                        mainAxisSpacing: 12,
                        crossAxisSpacing: 12,
                        childAspectRatio: columns == 1 ? 1.45 : 0.82,
                      ),
                    );
                  },
                ),
              ),
          ],
        );
      },
    );
  }
}

class _CampingSpotCard extends StatelessWidget {
  final CampingSpot spot;
  final VoidCallback onTap;

  const _CampingSpotCard({required this.spot, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.borderColor),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(flex: 5, child: _CardImage(imageUrl: spot.imageUrl)),

              Expanded(
                flex: 4,
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        spot.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 7),

                      Row(
                        children: [
                          const Icon(
                            Icons.location_on_outlined,
                            size: 16,
                            color: AppColors.campGreen,
                          ),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              spot.location,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 12,
                                color: Colors.black54,
                              ),
                            ),
                          ),
                        ],
                      ),

                      const Spacer(),

                      Row(
                        children: [
                          const Icon(Icons.star, size: 17, color: Colors.amber),
                          const SizedBox(width: 4),
                          Text(
                            spot.reviewCount == 0
                                ? 'No ratings'
                                : spot.rating.toStringAsFixed(1),
                            style: const TextStyle(fontSize: 12),
                          ),
                          const Spacer(),
                          Text(
                            spot.entryFee <= 0
                                ? 'Free'
                                : 'Rs. ${spot.entryFee.toStringAsFixed(0)}',
                            style: const TextStyle(
                              color: AppColors.campGreen,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 8),

                      SizedBox(
                        width: double.infinity,
                        height: 36,
                        child: ElevatedButton(
                          onPressed: onTap,
                          child: const Text('View Details'),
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
    );
  }
}

class _CardImage extends StatelessWidget {
  final String imageUrl;

  const _CardImage({required this.imageUrl});

  @override
  Widget build(BuildContext context) {
    final String cleanUrl = imageUrl.trim();

    if (cleanUrl.isEmpty) {
      return const ColoredBox(
        color: Color(0xFFDCEFE2),
        child: Center(
          child: Icon(
            Icons.landscape_outlined,
            size: 60,
            color: AppColors.campGreen,
          ),
        ),
      );
    }

    return Image.network(
      cleanUrl,
      width: double.infinity,
      height: double.infinity,
      fit: BoxFit.cover,
      webHtmlElementStrategy: WebHtmlElementStrategy.prefer,
      errorBuilder: (context, error, stackTrace) {
        return const ColoredBox(
          color: Color(0xFFDCEFE2),
          child: Center(
            child: Icon(
              Icons.broken_image_outlined,
              size: 50,
              color: AppColors.campGreen,
            ),
          ),
        );
      },
    );
  }
}

class _EmptyExplore extends StatelessWidget {
  final bool hasAnySpot;

  const _EmptyExplore({required this.hasAnySpot});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.landscape_outlined,
              size: 90,
              color: AppColors.campGreen,
            ),
            const SizedBox(height: 16),
            Text(
              hasAnySpot
                  ? 'No matching camping spots'
                  : 'No camping spots available yet',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 21,
                fontWeight: FontWeight.bold,
                color: AppColors.darkGreen,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              hasAnySpot
                  ? 'Try a different search.'
                  : 'Camping spots added by the administrator will appear here.',
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.black54),
            ),
          ],
        ),
      ),
    );
  }
}

class _ExploreError extends StatelessWidget {
  final String message;

  const _ExploreError({required this.message});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 70, color: Colors.red),
            const SizedBox(height: 14),
            const Text(
              'Unable to load camping spots',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.black54),
            ),
          ],
        ),
      ),
    );
  }
}
