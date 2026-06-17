import 'package:flutter/material.dart';

import '../../../constants/app_colors.dart';
import '../../../constants/gear_categories.dart';
import '../../../models/gear_item.dart';
import '../../../services/gear_service.dart';
import '../gear_details_screen.dart';

class GearMarketplacePage extends StatefulWidget {
  const GearMarketplacePage({super.key});

  @override
  State<GearMarketplacePage> createState() =>
      _GearMarketplacePageState();
}

class _GearMarketplacePageState
    extends State<GearMarketplacePage> {
  final GearService _gearService = GearService();

  final TextEditingController _searchController =
      TextEditingController();

  String _selectedCategory = 'All';
  String _searchText = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _openGearDetails(GearItem item) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => GearDetailsScreen(
          gearItem: item,
        ),
      ),
    );
  }

  void _clearSearch() {
    _searchController.clear();

    setState(() {
      _searchText = '';
    });
  }

  void _clearFilters() {
    _searchController.clear();

    setState(() {
      _searchText = '';
      _selectedCategory = 'All';
    });
  }

  List<GearItem> _filterItems(
    List<GearItem> items,
  ) {
    final String query =
        _searchText.trim().toLowerCase();

    return items.where((item) {
      final bool categoryMatches =
          _selectedCategory == 'All' ||
              item.category == _selectedCategory;

      final bool searchMatches =
          query.isEmpty ||
              item.name
                  .toLowerCase()
                  .contains(query) ||
              item.description
                  .toLowerCase()
                  .contains(query) ||
              item.location
                  .toLowerCase()
                  .contains(query) ||
              item.providerName
                  .toLowerCase()
                  .contains(query) ||
              item.category
                  .toLowerCase()
                  .contains(query);

      return item.isAvailable &&
          categoryMatches &&
          searchMatches;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<GearItem>>(
      stream: _gearService.getAvailableGear(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return _MarketplaceError(
            message: snapshot.error.toString(),
          );
        }

        if (snapshot.connectionState ==
            ConnectionState.waiting) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        }

        final List<GearItem> allItems =
            snapshot.data ?? [];

        final List<GearItem> filteredItems =
            _filterItems(allItems);

        return RefreshIndicator(
          onRefresh: () async {
            setState(() {});
          },
          child: CustomScrollView(
            physics:
                const AlwaysScrollableScrollPhysics(),
            slivers: [
              SliverToBoxAdapter(
                child: Padding(
                  padding:
                      const EdgeInsets.fromLTRB(
                    8,
                    14,
                    8,
                    8,
                  ),
                  child: Column(
                    crossAxisAlignment:
                        CrossAxisAlignment.start,
                    children: [
                      TextField(
                        controller:
                            _searchController,
                        onChanged: (value) {
                          setState(() {
                            _searchText = value;
                          });
                        },
                        decoration:
                            InputDecoration(
                          hintText:
                              'Search camping gear...',
                          prefixIcon:
                              const Icon(
                            Icons.search,
                          ),
                          suffixIcon:
                              _searchText
                                      .trim()
                                      .isEmpty
                                  ? const Icon(
                                      Icons
                                          .tune_outlined,
                                    )
                                  : IconButton(
                                      tooltip:
                                          'Clear search',
                                      onPressed:
                                          _clearSearch,
                                      icon:
                                          const Icon(
                                        Icons.close,
                                      ),
                                    ),
                        ),
                      ),

                      const SizedBox(height: 14),

                      SizedBox(
                        height: 42,
                        child:
                            ListView.separated(
                          scrollDirection:
                              Axis.horizontal,
                          itemCount:
                              GearCategories
                                  .filters.length,
                          separatorBuilder:
                              (context, index) {
                            return const SizedBox(
                              width: 8,
                            );
                          },
                          itemBuilder:
                              (context, index) {
                            final String
                                category =
                                GearCategories
                                    .filters[index];

                            final bool selected =
                                _selectedCategory ==
                                    category;

                            return ChoiceChip(
                              label:
                                  Text(category),
                              selected: selected,
                              showCheckmark:
                                  selected,
                              selectedColor:
                                  AppColors
                                      .campGreen,
                              backgroundColor:
                                  Colors.white,
                              checkmarkColor:
                                  Colors.white,
                              side: BorderSide(
                                color: selected
                                    ? AppColors
                                        .campGreen
                                    : AppColors
                                        .borderColor,
                              ),
                              labelStyle:
                                  TextStyle(
                                color: selected
                                    ? Colors.white
                                    : Colors
                                        .black87,
                                fontSize: 12,
                                fontWeight:
                                    selected
                                        ? FontWeight
                                            .bold
                                        : FontWeight
                                            .normal,
                              ),
                              onSelected: (_) {
                                setState(() {
                                  _selectedCategory =
                                      category;
                                });
                              },
                            );
                          },
                        ),
                      ),

                      const SizedBox(height: 14),

                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              '${filteredItems.length} item${filteredItems.length == 1 ? '' : 's'} found',
                              style:
                                  const TextStyle(
                                fontSize: 14,
                                fontWeight:
                                    FontWeight
                                        .bold,
                              ),
                            ),
                          ),
                          if (_selectedCategory !=
                                  'All' ||
                              _searchText
                                  .trim()
                                  .isNotEmpty)
                            TextButton.icon(
                              onPressed:
                                  _clearFilters,
                              icon: const Icon(
                                Icons
                                    .filter_alt_off_outlined,
                                size: 17,
                              ),
                              label:
                                  const Text(
                                'Clear',
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),

              if (filteredItems.isEmpty)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: _EmptyMarketplace(
                    hasAnyGear:
                        allItems.isNotEmpty,
                    onClear:
                        _clearFilters,
                  ),
                )
              else
                SliverPadding(
                  padding:
                      const EdgeInsets.fromLTRB(
                    6,
                    4,
                    6,
                    24,
                  ),
                  sliver:
                      SliverLayoutBuilder(
                    builder:
                        (context, constraints) {
                      final double width =
                          constraints
                              .crossAxisExtent;

                      int columns;
                      double cardHeight;

                      if (width >= 1200) {
                        columns = 4;
                        cardHeight = 350;
                      } else if (width >=
                          850) {
                        columns = 3;
                        cardHeight = 345;
                      } else if (width >=
                          500) {
                        columns = 2;
                        cardHeight = 340;
                      } else if (width >=
                          350) {
                        columns = 2;
                        cardHeight = 330;
                      } else {
                        columns = 1;
                        cardHeight = 390;
                      }

                      return SliverGrid(
                        delegate:
                            SliverChildBuilderDelegate(
                          (context, index) {
                            final GearItem item =
                                filteredItems[
                                    index];

                            return _RenterGearCard(
                              item: item,
                              onTap: () {
                                _openGearDetails(
                                  item,
                                );
                              },
                            );
                          },
                          childCount:
                              filteredItems.length,
                        ),
                        gridDelegate:
                            SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount:
                              columns,
                          mainAxisSpacing: 12,
                          crossAxisSpacing: 10,
                          mainAxisExtent:
                              cardHeight,
                        ),
                      );
                    },
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

class _RenterGearCard extends StatelessWidget {
  final GearItem item;
  final VoidCallback onTap;

  const _RenterGearCard({
    required this.item,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius:
          BorderRadius.circular(14),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius:
                BorderRadius.circular(14),
            border: Border.all(
              color:
                  AppColors.borderColor,
            ),
          ),
          child: Column(
            crossAxisAlignment:
                CrossAxisAlignment.start,
            children: [
              Expanded(
                flex: 5,
                child: _MarketplaceImage(
                  imageUrl: item.imageUrl,
                ),
              ),

              Expanded(
                flex: 5,
                child: Padding(
                  padding:
                      const EdgeInsets.fromLTRB(
                    9,
                    8,
                    9,
                    8,
                  ),
                  child: Column(
                    crossAxisAlignment:
                        CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.name,
                        maxLines: 1,
                        overflow:
                            TextOverflow
                                .ellipsis,
                        style:
                            const TextStyle(
                          fontSize: 14,
                          fontWeight:
                              FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 4),

                      Text(
                        item.providerName
                                .trim()
                                .isEmpty
                            ? 'CampMate Provider'
                            : item.providerName,
                        maxLines: 1,
                        overflow:
                            TextOverflow
                                .ellipsis,
                        style:
                            const TextStyle(
                          color:
                              Colors.black54,
                          fontSize: 10,
                        ),
                      ),

                      const SizedBox(height: 5),

                      Row(
                        children: [
                          const Icon(
                            Icons
                                .location_on_outlined,
                            size: 13,
                            color:
                                AppColors
                                    .campGreen,
                          ),
                          const SizedBox(width: 3),
                          Expanded(
                            child: Text(
                              item.location
                                      .trim()
                                      .isEmpty
                                  ? 'Location not provided'
                                  : item.location,
                              maxLines: 1,
                              overflow:
                                  TextOverflow
                                      .ellipsis,
                              style:
                                  const TextStyle(
                                color: Colors
                                    .black54,
                                fontSize: 10,
                              ),
                            ),
                          ),
                        ],
                      ),

                      const Spacer(),

                      Row(
                        crossAxisAlignment:
                            CrossAxisAlignment.end,
                        children: [
                          Expanded(
                            child: Text(
                              'Rs. ${item.pricePerDay.toStringAsFixed(2)}',
                              maxLines: 1,
                              overflow:
                                  TextOverflow
                                      .ellipsis,
                              style:
                                  const TextStyle(
                                color: AppColors
                                    .campGreen,
                                fontSize: 13,
                                fontWeight:
                                    FontWeight
                                        .bold,
                              ),
                            ),
                          ),
                          const Text(
                            '/ day',
                            style: TextStyle(
                              color:
                                  Colors.black54,
                              fontSize: 8,
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 7),

                      SizedBox(
                        width: double.infinity,
                        height: 32,
                        child:
                            ElevatedButton(
                          onPressed: onTap,
                          style:
                              ElevatedButton
                                  .styleFrom(
                            padding:
                                EdgeInsets.zero,
                            minimumSize:
                                const Size(
                              double.infinity,
                              32,
                            ),
                            tapTargetSize:
                                MaterialTapTargetSize
                                    .shrinkWrap,
                          ),
                          child: const Text(
                            'View Details',
                            style: TextStyle(
                              fontSize: 10,
                            ),
                          ),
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

class _MarketplaceImage extends StatelessWidget {
  final String imageUrl;

  const _MarketplaceImage({
    required this.imageUrl,
  });

  @override
  Widget build(BuildContext context) {
    final String cleanUrl =
        imageUrl.trim();

    if (cleanUrl.isEmpty) {
      return const ColoredBox(
        color: Color(0xFFF4F7F4),
        child: Center(
          child: Icon(
            Icons
                .inventory_2_outlined,
            size: 55,
            color:
                AppColors.campGreen,
          ),
        ),
      );
    }

    return Container(
      width: double.infinity,
      height: double.infinity,
      color: Colors.white,
      padding: const EdgeInsets.all(8),
      child: Image.network(
        cleanUrl,
        width: double.infinity,
        height: double.infinity,
        fit: BoxFit.contain,

        webHtmlElementStrategy:
            WebHtmlElementStrategy.prefer,

        loadingBuilder: (
          BuildContext context,
          Widget child,
          ImageChunkEvent?
              loadingProgress,
        ) {
          if (loadingProgress == null) {
            return child;
          }

          final int? expectedBytes =
              loadingProgress
                  .expectedTotalBytes;

          final int loadedBytes =
              loadingProgress
                  .cumulativeBytesLoaded;

          return Center(
            child:
                CircularProgressIndicator(
              strokeWidth: 2,
              value:
                  expectedBytes == null
                      ? null
                      : loadedBytes /
                          expectedBytes,
            ),
          );
        },

        errorBuilder: (
          BuildContext context,
          Object error,
          StackTrace? stackTrace,
        ) {
          debugPrint(
            'MARKETPLACE IMAGE URL: $cleanUrl',
          );

          debugPrint(
            'MARKETPLACE IMAGE ERROR: $error',
          );

          return const ColoredBox(
            color: Color(0xFFF4F7F4),
            child: Center(
              child: Icon(
                Icons
                    .broken_image_outlined,
                size: 48,
                color: AppColors
                    .campGreen,
              ),
            ),
          );
        },
      ),
    );
  }
}

class _EmptyMarketplace
    extends StatelessWidget {
  final bool hasAnyGear;
  final VoidCallback onClear;

  const _EmptyMarketplace({
    required this.hasAnyGear,
    required this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding:
            const EdgeInsets.all(28),
        child: Column(
          mainAxisAlignment:
              MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.backpack_outlined,
              size: 82,
              color:
                  AppColors.campGreen,
            ),

            const SizedBox(height: 16),

            Text(
              hasAnyGear
                  ? 'No matching gear'
                  : 'No gear available yet',
              textAlign:
                  TextAlign.center,
              style: const TextStyle(
                fontSize: 21,
                fontWeight:
                    FontWeight.bold,
                color:
                    AppColors.darkGreen,
              ),
            ),

            const SizedBox(height: 8),

            Text(
              hasAnyGear
                  ? 'Try changing the category or search text.'
                  : 'Available provider gear will appear here.',
              textAlign:
                  TextAlign.center,
              style: const TextStyle(
                color: Colors.black54,
              ),
            ),

            if (hasAnyGear) ...[
              const SizedBox(height: 18),
              OutlinedButton.icon(
                onPressed: onClear,
                icon: const Icon(
                  Icons
                      .filter_alt_off_outlined,
                ),
                label: const Text(
                  'Clear Filters',
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _MarketplaceError
    extends StatelessWidget {
  final String message;

  const _MarketplaceError({
    required this.message,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding:
            const EdgeInsets.all(28),
        child: Column(
          mainAxisAlignment:
              MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.error_outline,
              size: 70,
              color: Colors.red,
            ),

            const SizedBox(height: 14),

            const Text(
              'Unable to load gear',
              style: TextStyle(
                fontSize: 20,
                fontWeight:
                    FontWeight.bold,
              ),
            ),

            const SizedBox(height: 8),

            Text(
              message,
              textAlign:
                  TextAlign.center,
              style: const TextStyle(
                color: Colors.black54,
              ),
            ),
          ],
        ),
      ),
    );
  }
}