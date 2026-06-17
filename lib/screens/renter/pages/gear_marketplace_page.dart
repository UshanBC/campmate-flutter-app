import 'package:flutter/material.dart';

import '../../../constants/app_colors.dart';
import '../../../constants/gear_categories.dart';
import '../../../models/gear_item.dart';
import '../../../services/gear_service.dart';
import '../gear_details_screen.dart';

class GearMarketplacePage extends StatefulWidget {
  const GearMarketplacePage({super.key});

  @override
  State<GearMarketplacePage> createState() => _GearMarketplacePageState();
}

class _GearMarketplacePageState extends State<GearMarketplacePage> {
  final GearService _gearService = GearService();
  final TextEditingController _searchController = TextEditingController();

  String _selectedCategory = 'All';
  String _searchText = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _openDetails(GearItem item) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => GearDetailsScreen(gearItem: item),
      ),
    );
  }

  void _clearFilters() {
    _searchController.clear();
    setState(() {
      _selectedCategory = 'All';
      _searchText = '';
    });
  }

  List<GearItem> _filterItems(List<GearItem> items) {
    final String query = _searchText.trim().toLowerCase();

    return items.where((item) {
      final bool categoryMatches = _selectedCategory == 'All' ||
          item.category == _selectedCategory;

      final bool searchMatches = query.isEmpty ||
          item.name.toLowerCase().contains(query) ||
          item.description.toLowerCase().contains(query) ||
          item.location.toLowerCase().contains(query) ||
          item.providerName.toLowerCase().contains(query) ||
          item.category.toLowerCase().contains(query);

      return item.isAvailable && categoryMatches && searchMatches;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<GearItem>>(
      stream: _gearService.getAvailableGear(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return _MarketplaceError(message: snapshot.error.toString());
        }

        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        final List<GearItem> allItems = snapshot.data ?? [];
        final List<GearItem> filteredItems = _filterItems(allItems);

        return CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TextField(
                      controller: _searchController,
                      onChanged: (value) {
                        setState(() {
                          _searchText = value;
                        });
                      },
                      decoration: InputDecoration(
                        hintText: 'Search camping gear...',
                        prefixIcon: const Icon(Icons.search),
                        suffixIcon: _searchText.trim().isEmpty
                            ? const Icon(Icons.tune)
                            : IconButton(
                          tooltip: 'Clear search',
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
                    const SizedBox(height: 16),
                    SizedBox(
                      height: 42,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: GearCategories.filters.length,
                        separatorBuilder: (_, __) =>
                        const SizedBox(width: 8),
                        itemBuilder: (context, index) {
                          final String category =
                          GearCategories.filters[index];
                          final bool selected =
                              _selectedCategory == category;

                          return ChoiceChip(
                            label: Text(category),
                            selected: selected,
                            selectedColor: AppColors.campGreen,
                            backgroundColor: Colors.white,
                            side: BorderSide(
                              color: selected
                                  ? AppColors.campGreen
                                  : AppColors.borderColor,
                            ),
                            labelStyle: TextStyle(
                              color: selected ? Colors.white : Colors.black87,
                              fontWeight:
                              selected ? FontWeight.bold : FontWeight.normal,
                            ),
                            onSelected: (_) {
                              setState(() {
                                _selectedCategory = category;
                              });
                            },
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 18),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            '${filteredItems.length} item${filteredItems.length == 1 ? '' : 's'} found',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        if (_selectedCategory != 'All' ||
                            _searchText.trim().isNotEmpty)
                          TextButton.icon(
                            onPressed: _clearFilters,
                            icon: const Icon(
                              Icons.filter_alt_off_outlined,
                              size: 18,
                            ),
                            label: const Text('Clear'),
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
                  hasAnyGear: allItems.isNotEmpty,
                  onClear: _clearFilters,
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(12, 4, 12, 24),
                sliver: SliverLayoutBuilder(
                  builder: (context, constraints) {
                    final double width = constraints.crossAxisExtent;
                    int columns = 2;

                    if (width >= 1100) {
                      columns = 4;
                    } else if (width >= 750) {
                      columns = 3;
                    } else if (width < 360) {
                      columns = 1;
                    }

                    return SliverGrid(
                      delegate: SliverChildBuilderDelegate(
                            (context, index) {
                          final GearItem item = filteredItems[index];
                          return _RenterGearCard(
                            item: item,
                            onTap: () => _openDetails(item),
                          );
                        },
                        childCount: filteredItems.length,
                      ),
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: columns,
                        mainAxisSpacing: 12,
                        crossAxisSpacing: 12,
                        childAspectRatio: columns == 1 ? 1.55 : 0.70,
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
              Expanded(
                flex: 5,
                child: _MarketplaceImage(imageUrl: item.imageUrl),
              ),
              Expanded(
                flex: 5,
                child: Padding(
                  padding: const EdgeInsets.all(10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        item.providerName.trim().isEmpty
                            ? 'CampMate Provider'
                            : item.providerName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.black54,
                          fontSize: 11,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Row(
                        children: [
                          const Icon(
                            Icons.location_on_outlined,
                            size: 14,
                            color: AppColors.campGreen,
                          ),
                          const SizedBox(width: 3),
                          Expanded(
                            child: Text(
                              item.location,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 11,
                                color: Colors.black54,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const Spacer(),
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              'Rs. ${item.pricePerDay.toStringAsFixed(2)}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: AppColors.campGreen,
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          const Text(
                            '/ day',
                            style: TextStyle(
                              fontSize: 10,
                              color: Colors.black54,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 7),
                      SizedBox(
                        width: double.infinity,
                        height: 34,
                        child: ElevatedButton(
                          onPressed: onTap,
                          style: ElevatedButton.styleFrom(
                            minimumSize: const Size(double.infinity, 34),
                            padding: EdgeInsets.zero,
                          ),
                          child: const Text(
                            'View Details',
                            style: TextStyle(fontSize: 12),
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

  const _MarketplaceImage({required this.imageUrl});

  @override
  Widget build(BuildContext context) {
    final String cleanUrl = imageUrl.trim();

    if (cleanUrl.isEmpty) {
      return const ColoredBox(
        color: Color(0xFFDCEFE2),
        child: Center(
          child: Icon(
            Icons.inventory_2_outlined,
            size: 55,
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
      loadingBuilder: (context, child, progress) {
        if (progress == null) return child;
        return const ColoredBox(
          color: Color(0xFFDCEFE2),
          child: Center(child: CircularProgressIndicator()),
        );
      },
      errorBuilder: (context, error, stackTrace) {
        debugPrint('MARKETPLACE IMAGE ERROR: $error');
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

class _EmptyMarketplace extends StatelessWidget {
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
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.backpack_outlined,
              size: 85,
              color: AppColors.campGreen,
            ),
            const SizedBox(height: 16),
            Text(
              hasAnyGear ? 'No matching gear' : 'No gear available yet',
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: AppColors.darkGreen,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              hasAnyGear
                  ? 'Try changing the search text or category.'
                  : 'Provider gear will appear here when it becomes available.',
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.black54),
            ),
            if (hasAnyGear) ...[
              const SizedBox(height: 18),
              OutlinedButton.icon(
                onPressed: onClear,
                icon: const Icon(Icons.filter_alt_off_outlined),
                label: const Text('Clear filters'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _MarketplaceError extends StatelessWidget {
  final String message;

  const _MarketplaceError({required this.message});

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
              'Unable to load gear',
              style: TextStyle(fontSize: 21, fontWeight: FontWeight.bold),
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

