import 'package:flutter/material.dart';

import '../../../constants/app_colors.dart';
import '../../../models/camping_spot.dart';
import '../../../services/camping_spot_service.dart';
import '../camping_map_screen.dart';
import '../camping_spot_details_screen.dart';

class ExplorePage extends StatefulWidget {
  const ExplorePage({super.key});

  @override
  State<ExplorePage> createState() =>
      _ExplorePageState();
}

class _ExplorePageState
    extends State<ExplorePage> {
  final CampingSpotService _service =
      CampingSpotService();

  final TextEditingController
      _searchController =
      TextEditingController();

  String _search = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<
        List<CampingSpot>>(
      stream:
          _service.getActiveCampingSpots(),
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

        final String query =
            _search.trim().toLowerCase();

        final List<CampingSpot> spots =
            snapshot.data!.where((spot) {
          return query.isEmpty ||
              spot.name
                  .toLowerCase()
                  .contains(query) ||
              spot.location
                  .toLowerCase()
                  .contains(query) ||
              spot.description
                  .toLowerCase()
                  .contains(query) ||
              spot.facilities.any(
                (facility) => facility
                    .toLowerCase()
                    .contains(query),
              );
        }).toList();

        return Column(
          children: [
            Padding(
              padding:
                  const EdgeInsets.all(
                16,
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      const Expanded(
                        child: Column(
                          crossAxisAlignment:
                              CrossAxisAlignment
                                  .start,
                          children: [
                            Text(
                              'Discover Camping Spots',
                              style:
                                  TextStyle(
                                fontSize: 23,
                                fontWeight:
                                    FontWeight
                                        .bold,
                                color:
                                    AppColors
                                        .darkGreen,
                              ),
                            ),
                            SizedBox(
                              height: 4,
                            ),
                            Text(
                              'Find locations and facilities.',
                              style:
                                  TextStyle(
                                color: Colors
                                    .black54,
                              ),
                            ),
                          ],
                        ),
                      ),
                      FilledButton.icon(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder:
                                  (context) =>
                                      const CampingMapScreen(),
                            ),
                          );
                        },
                        icon: const Icon(
                          Icons.map_outlined,
                        ),
                        label: const Text(
                          'Map',
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(
                    height: 14,
                  ),
                  TextField(
                    controller:
                        _searchController,
                    onChanged: (value) {
                      setState(() {
                        _search = value;
                      });
                    },
                    decoration:
                        InputDecoration(
                      hintText:
                          'Search camping spots',
                      prefixIcon:
                          const Icon(
                        Icons.search,
                      ),
                      suffixIcon: _search
                              .trim()
                              .isEmpty
                          ? null
                          : IconButton(
                              onPressed: () {
                                _searchController
                                    .clear();
                                setState(() {
                                  _search =
                                      '';
                                });
                              },
                              icon:
                                  const Icon(
                                Icons.close,
                              ),
                            ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: spots.isEmpty
                  ? const Center(
                      child: Text(
                        'No camping spots found.',
                      ),
                    )
                  : ListView.separated(
                      padding:
                          const EdgeInsets
                              .fromLTRB(
                        12,
                        0,
                        12,
                        24,
                      ),
                      itemCount:
                          spots.length,
                      separatorBuilder:
                          (context,
                              index) {
                        return const SizedBox(
                          height: 10,
                        );
                      },
                      itemBuilder:
                          (context,
                              index) {
                        final CampingSpot
                            spot =
                            spots[index];

                        return Card(
                          clipBehavior:
                              Clip.antiAlias,
                          child: InkWell(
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
                            child: Row(
                              children: [
                                SizedBox(
                                  width: 120,
                                  height: 110,
                                  child: spot
                                          .imageUrl
                                          .trim()
                                          .isEmpty
                                      ? const ColoredBox(
                                          color:
                                              Color(
                                            0xFFDCEFE2,
                                          ),
                                          child:
                                              Icon(
                                            Icons
                                                .landscape_outlined,
                                            color:
                                                AppColors.campGreen,
                                          ),
                                        )
                                      : Image.network(
                                          spot.imageUrl
                                              .trim(),
                                          fit:
                                              BoxFit.cover,
                                          webHtmlElementStrategy:
                                              WebHtmlElementStrategy.prefer,
                                          errorBuilder:
                                              (
                                            context,
                                            error,
                                            stackTrace,
                                          ) {
                                            return const ColoredBox(
                                              color:
                                                  Color(
                                                0xFFDCEFE2,
                                              ),
                                              child:
                                                  Icon(
                                                Icons.broken_image_outlined,
                                              ),
                                            );
                                          },
                                        ),
                                ),
                                Expanded(
                                  child:
                                      Padding(
                                    padding:
                                        const EdgeInsets.all(
                                      12,
                                    ),
                                    child:
                                        Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          spot.name,
                                          maxLines:
                                              1,
                                          overflow:
                                              TextOverflow.ellipsis,
                                          style:
                                              const TextStyle(
                                            fontWeight:
                                                FontWeight.bold,
                                            fontSize:
                                                16,
                                          ),
                                        ),
                                        const SizedBox(
                                          height:
                                              6,
                                        ),
                                        Text(
                                          spot.location,
                                          maxLines:
                                              1,
                                          overflow:
                                              TextOverflow.ellipsis,
                                          style:
                                              const TextStyle(
                                            color:
                                                Colors.black54,
                                          ),
                                        ),
                                        const SizedBox(
                                          height:
                                              8,
                                        ),
                                        Text(
                                          spot.entryFee <=
                                                  0
                                              ? 'Free'
                                              : 'Rs. ${spot.entryFee.toStringAsFixed(0)}',
                                          style:
                                              const TextStyle(
                                            color:
                                                AppColors.campGreen,
                                            fontWeight:
                                                FontWeight.bold,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                const Padding(
                                  padding:
                                      EdgeInsets.only(
                                    right:
                                        12,
                                  ),
                                  child: Icon(
                                    Icons
                                        .arrow_forward_ios,
                                    size: 18,
                                  ),
                                ),
                              ],
                            ),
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
