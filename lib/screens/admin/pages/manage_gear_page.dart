import 'package:flutter/material.dart';

import '../../../constants/app_colors.dart';
import '../../../services/admin_service.dart';

enum GearAdminFilter {
  all,
  available,
  unavailable,
}

class ManageGearPage extends StatefulWidget {
  const ManageGearPage({super.key});

  @override
  State<ManageGearPage> createState() =>
      _ManageGearPageState();
}

class _ManageGearPageState extends State<ManageGearPage> {
  final AdminService _adminService = AdminService();

  final TextEditingController _searchController =
      TextEditingController();

  GearAdminFilter _selectedFilter =
      GearAdminFilter.all;

  String _searchText = '';
  String? _deletingGearId;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<Map<String, dynamic>>>(
      stream: _adminService.getAllGear(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return _ErrorView(
            message: snapshot.error.toString(),
          );
        }

        if (snapshot.connectionState ==
            ConnectionState.waiting) {
          return const Center(
            child: CircularProgressIndicator(
              color: AppColors.campGreen,
            ),
          );
        }

        final List<Map<String, dynamic>> allGear =
            snapshot.data ?? [];

        final List<Map<String, dynamic>> visibleGear =
            _filterGear(allGear);

        final int availableCount = allGear
            .where(_isAvailable)
            .length;

        final int unavailableCount =
            allGear.length - availableCount;

        return Column(
          children: [
            Container(
              width: double.infinity,
              color: AppColors.lightBg,
              padding: const EdgeInsets.fromLTRB(
                14,
                14,
                14,
                10,
              ),
              child: Column(
                crossAxisAlignment:
                    CrossAxisAlignment.start,
                children: [
                  _GearSummary(
                    total: allGear.length,
                    available: availableCount,
                    unavailable: unavailableCount,
                  ),

                  const SizedBox(height: 14),

                  TextField(
                    controller: _searchController,
                    onChanged: (value) {
                      setState(() {
                        _searchText = value;
                      });
                    },
                    decoration: InputDecoration(
                      hintText:
                          'Search gear, provider or category',
                      prefixIcon: const Icon(
                        Icons.search,
                        color: AppColors.campGreen,
                      ),
                      suffixIcon:
                          _searchText.trim().isEmpty
                              ? const Icon(
                                  Icons.tune_outlined,
                                  color: Colors.black45,
                                )
                              : IconButton(
                                  tooltip: 'Clear search',
                                  onPressed: _clearSearch,
                                  icon: const Icon(
                                    Icons.close,
                                  ),
                                ),
                      filled: true,
                      fillColor: Colors.white,
                      contentPadding:
                          const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 14,
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius:
                            BorderRadius.circular(14),
                        borderSide: const BorderSide(
                          color: AppColors.borderColor,
                        ),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius:
                            BorderRadius.circular(14),
                        borderSide: const BorderSide(
                          color: AppColors.campGreen,
                          width: 1.5,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 12),

                  SizedBox(
                    height: 40,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      children: [
                        _buildFilterChip(
                          label: 'All',
                          filter: GearAdminFilter.all,
                        ),
                        _buildFilterChip(
                          label: 'Available',
                          filter:
                              GearAdminFilter.available,
                        ),
                        _buildFilterChip(
                          label: 'Unavailable',
                          filter:
                              GearAdminFilter.unavailable,
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 10),

                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          '${visibleGear.length} '
                          '${visibleGear.length == 1 ? 'listing' : 'listings'} found',
                          style: const TextStyle(
                            color: AppColors.darkGreen,
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                      ),
                      if (_selectedFilter !=
                              GearAdminFilter.all ||
                          _searchText
                              .trim()
                              .isNotEmpty)
                        TextButton.icon(
                          onPressed: _clearFilters,
                          style: TextButton.styleFrom(
                            foregroundColor:
                                AppColors.campGreen,
                          ),
                          icon: const Icon(
                            Icons.filter_alt_off_outlined,
                            size: 17,
                          ),
                          label: const Text('Clear'),
                        ),
                    ],
                  ),
                ],
              ),
            ),

            Expanded(
              child: visibleGear.isEmpty
                  ? _EmptyGearView(
                      onClear: _clearFilters,
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(
                        14,
                        4,
                        14,
                        24,
                      ),
                      itemCount: visibleGear.length,
                      separatorBuilder:
                          (context, index) {
                        return const SizedBox(
                          height: 10,
                        );
                      },
                      itemBuilder: (context, index) {
                        final Map<String, dynamic> item =
                            visibleGear[index];

                        final String gearId =
                            item['id']?.toString() ?? '';

                        return _AdminGearCard(
                          item: item,
                          isDeleting:
                              _deletingGearId == gearId,
                          onViewDetails: () {
                            _showGearDetails(item);
                          },
                          onDelete: () {
                            _confirmDelete(item);
                          },
                        );
                      },
                    ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildFilterChip({
    required String label,
    required GearAdminFilter filter,
  }) {
    final bool selected =
        _selectedFilter == filter;

    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: selected,
        showCheckmark: false,
        selectedColor: AppColors.campGreen,
        backgroundColor: Colors.white,
        side: BorderSide(
          color: selected
              ? AppColors.campGreen
              : AppColors.borderColor,
        ),
        labelStyle: TextStyle(
          color: selected
              ? Colors.white
              : Colors.black87,
          fontSize: 12,
          fontWeight: selected
              ? FontWeight.bold
              : FontWeight.w500,
        ),
        onSelected: (_) {
          setState(() {
            _selectedFilter = filter;
          });
        },
      ),
    );
  }

  List<Map<String, dynamic>> _filterGear(
    List<Map<String, dynamic>> items,
  ) {
    final String query =
        _searchText.trim().toLowerCase();

    return items.where((item) {
      final String name =
          _gearName(item).toLowerCase();

      final String provider =
          _providerName(item).toLowerCase();

      final String category =
          (item['category'] ?? '')
              .toString()
              .toLowerCase();

      final String location =
          (item['location'] ?? '')
              .toString()
              .toLowerCase();

      final bool searchMatches =
          query.isEmpty ||
              name.contains(query) ||
              provider.contains(query) ||
              category.contains(query) ||
              location.contains(query);

      bool filterMatches;

      switch (_selectedFilter) {
        case GearAdminFilter.available:
          filterMatches = _isAvailable(item);
          break;

        case GearAdminFilter.unavailable:
          filterMatches = !_isAvailable(item);
          break;

        case GearAdminFilter.all:
          filterMatches = true;
          break;
      }

      return searchMatches && filterMatches;
    }).toList();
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
      _selectedFilter = GearAdminFilter.all;
    });
  }

  Future<void> _confirmDelete(
    Map<String, dynamic> item,
  ) async {
    final String gearId =
        item['id']?.toString() ?? '';

    if (gearId.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Unable to identify this gear listing.',
          ),
        ),
      );

      return;
    }

    final String gearName = _gearName(item);

    final bool? confirmed =
        await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: Colors.white,
          title: const Text(
            'Delete gear listing?',
            style: TextStyle(
              color: AppColors.darkGreen,
              fontWeight: FontWeight.bold,
            ),
          ),
          content: Text(
            'Are you sure you want to permanently delete "$gearName"?\n\n'
            'This action cannot be undone.',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(
                  dialogContext,
                  false,
                );
              },
              style: TextButton.styleFrom(
                foregroundColor: Colors.black54,
              ),
              child: const Text('Cancel'),
            ),
            ElevatedButton.icon(
              onPressed: () {
                Navigator.pop(
                  dialogContext,
                  true,
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
              icon: const Icon(
                Icons.delete_outline,
              ),
              label: const Text('Delete'),
            ),
          ],
        );
      },
    );

    if (confirmed != true) {
      return;
    }

    setState(() {
      _deletingGearId = gearId;
    });

    try {
      await _adminService.deleteGear(gearId);

      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: AppColors.darkGreen,
          content: Text(
            '"$gearName" has been deleted.',
          ),
        ),
      );
    } catch (error) {
      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Unable to delete listing: $error',
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _deletingGearId = null;
        });
      }
    }
  }

  void _showGearDetails(
    Map<String, dynamic> item,
  ) {
    final String description =
        (item['description'] ?? '')
            .toString()
            .trim();

    final String category =
        (item['category'] ?? '')
            .toString()
            .trim();

    final String location =
        (item['location'] ?? '')
            .toString()
            .trim();

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(24),
        ),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(
              20,
              12,
              20,
              20 +
                  MediaQuery.of(sheetContext)
                      .viewInsets
                      .bottom,
            ),
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 42,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.black12,
                      borderRadius:
                          BorderRadius.circular(10),
                    ),
                  ),
                ),

                const SizedBox(height: 18),

                ClipRRect(
                  borderRadius:
                      BorderRadius.circular(16),
                  child: SizedBox(
                    width: double.infinity,
                    height: 210,
                    child: _GearImage(
                      imageUrl:
                          (item['imageUrl'] ?? '')
                              .toString(),
                    ),
                  ),
                ),

                const SizedBox(height: 18),

                Row(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        _gearName(item),
                        style: const TextStyle(
                          fontSize: 21,
                          fontWeight:
                              FontWeight.bold,
                          color:
                              AppColors.darkGreen,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    _AvailabilityBadge(
                      available:
                          _isAvailable(item),
                    ),
                  ],
                ),

                const SizedBox(height: 8),

                Text(
                  'Rs. ${_money(item['pricePerDay'])} / day',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppColors.campGreen,
                  ),
                ),

                const SizedBox(height: 20),

                _GearDetailRow(
                  icon: Icons.person_outline,
                  title: 'Provider',
                  value: _providerName(item),
                ),

                _GearDetailRow(
                  icon: Icons.category_outlined,
                  title: 'Category',
                  value: category.isEmpty
                      ? 'Not provided'
                      : category,
                ),

                _GearDetailRow(
                  icon:
                      Icons.location_on_outlined,
                  title: 'Location',
                  value: location.isEmpty
                      ? 'Not provided'
                      : location,
                ),

                if (description.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  const Text(
                    'Description',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: AppColors.darkGreen,
                    ),
                  ),
                  const SizedBox(height: 7),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF7FAF7),
                      borderRadius:
                          BorderRadius.circular(12),
                      border: Border.all(
                        color:
                            AppColors.borderColor,
                      ),
                    ),
                    child: Text(description),
                  ),
                ],

                const SizedBox(height: 22),

                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: () {
                      Navigator.pop(sheetContext);
                      _confirmDelete(item);
                    },
                    style:
                        OutlinedButton.styleFrom(
                      foregroundColor: Colors.red,
                      side: const BorderSide(
                        color: Colors.red,
                      ),
                      minimumSize:
                          const Size.fromHeight(48),
                    ),
                    icon: const Icon(
                      Icons.delete_outline,
                    ),
                    label: const Text(
                      'Delete Listing',
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _GearSummary extends StatelessWidget {
  final int total;
  final int available;
  final int unavailable;

  const _GearSummary({
    required this.total,
    required this.available,
    required this.unavailable,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _SummaryCard(
            icon: Icons.inventory_2_outlined,
            value: total,
            label: 'Total',
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _SummaryCard(
            icon: Icons.check_circle_outline,
            value: available,
            label: 'Available',
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _SummaryCard(
            icon: Icons.pause_circle_outline,
            value: unavailable,
            label: 'Unavailable',
            muted: true,
          ),
        ),
      ],
    );
  }
}

class _SummaryCard extends StatelessWidget {
  final IconData icon;
  final int value;
  final String label;
  final bool muted;

  const _SummaryCard({
    required this.icon,
    required this.value,
    required this.label,
    this.muted = false,
  });

  @override
  Widget build(BuildContext context) {
    final Color color = muted
        ? Colors.black54
        : AppColors.campGreen;

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 8,
        vertical: 12,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: AppColors.borderColor,
        ),
      ),
      child: Column(
        children: [
          Icon(
            icon,
            color: color,
            size: 21,
          ),
          const SizedBox(height: 4),
          Text(
            value.toString(),
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Colors.black54,
              fontSize: 10,
            ),
          ),
        ],
      ),
    );
  }
}

class _AdminGearCard extends StatelessWidget {
  final Map<String, dynamic> item;
  final bool isDeleting;
  final VoidCallback onViewDetails;
  final VoidCallback onDelete;

  const _AdminGearCard({
    required this.item,
    required this.isDeleting,
    required this.onViewDetails,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final bool available =
        _isAvailable(item);

    final String category =
        (item['category'] ?? '')
            .toString()
            .trim();

    final String location =
        (item['location'] ?? '')
            .toString()
            .trim();

    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(15),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onViewDetails,
        child: Container(
          padding: const EdgeInsets.fromLTRB(
            10,
            10,
            4,
            10,
          ),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius:
                BorderRadius.circular(15),
            border: Border.all(
              color: AppColors.borderColor,
            ),
          ),
          child: Row(
            crossAxisAlignment:
                CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius:
                    BorderRadius.circular(12),
                child: SizedBox(
                  width: 84,
                  height: 84,
                  child: _GearImage(
                    imageUrl:
                        (item['imageUrl'] ?? '')
                            .toString(),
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
                            _gearName(item),
                            maxLines: 1,
                            overflow:
                                TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight:
                                  FontWeight.bold,
                              color:
                                  AppColors.darkGreen,
                            ),
                          ),
                        ),
                        const SizedBox(width: 5),
                        _AvailabilityBadge(
                          available: available,
                        ),
                      ],
                    ),

                    const SizedBox(height: 4),

                    Text(
                      _providerName(item),
                      maxLines: 1,
                      overflow:
                          TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.black54,
                        fontSize: 12,
                      ),
                    ),

                    const SizedBox(height: 7),

                    if (category.isNotEmpty ||
                        location.isNotEmpty)
                      Row(
                        children: [
                          const Icon(
                            Icons.label_outline,
                            size: 14,
                            color:
                                AppColors.campGreen,
                          ),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              [
                                if (category.isNotEmpty)
                                  category,
                                if (location.isNotEmpty)
                                  location,
                              ].join(' • '),
                              maxLines: 1,
                              overflow:
                                  TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Colors.black54,
                                fontSize: 11,
                              ),
                            ),
                          ),
                        ],
                      ),

                    const SizedBox(height: 7),

                    Text(
                      'Rs. ${_money(item['pricePerDay'])} / day',
                      style: const TextStyle(
                        color: AppColors.campGreen,
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),

              if (isDeleting)
                const Padding(
                  padding: EdgeInsets.all(14),
                  child: SizedBox(
                    width: 20,
                    height: 20,
                    child:
                        CircularProgressIndicator(
                      strokeWidth: 2,
                      color: AppColors.campGreen,
                    ),
                  ),
                )
              else
                PopupMenuButton<String>(
                  tooltip: 'Listing actions',
                  color: Colors.white,
                  icon: const Icon(
                    Icons.more_vert,
                    color: Colors.black54,
                  ),
                  onSelected: (value) {
                    if (value == 'details') {
                      onViewDetails();
                    }

                    if (value == 'delete') {
                      onDelete();
                    }
                  },
                  itemBuilder: (context) {
                    return const [
                      PopupMenuItem<String>(
                        value: 'details',
                        child: Row(
                          children: [
                            Icon(
                              Icons
                                  .visibility_outlined,
                              color:
                                  AppColors.campGreen,
                            ),
                            SizedBox(width: 10),
                            Text('View details'),
                          ],
                        ),
                      ),
                      PopupMenuItem<String>(
                        value: 'delete',
                        child: Row(
                          children: [
                            Icon(
                              Icons.delete_outline,
                              color: Colors.red,
                            ),
                            SizedBox(width: 10),
                            Text(
                              'Delete listing',
                              style: TextStyle(
                                color: Colors.red,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ];
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _GearImage extends StatelessWidget {
  final String imageUrl;

  const _GearImage({
    required this.imageUrl,
  });

  @override
  Widget build(BuildContext context) {
    final String cleanUrl =
        imageUrl.trim();

    if (cleanUrl.isEmpty) {
      return const ColoredBox(
        color: Color(0xFFDCEFE2),
        child: Center(
          child: Icon(
            Icons.inventory_2_outlined,
            color: AppColors.campGreen,
            size: 34,
          ),
        ),
      );
    }

    return Container(
      color: Colors.white,
      padding: const EdgeInsets.all(5),
      child: Image.network(
        cleanUrl,
        width: double.infinity,
        height: double.infinity,
        fit: BoxFit.contain,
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

          return const Center(
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: AppColors.campGreen,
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
                color: AppColors.campGreen,
                size: 32,
              ),
            ),
          );
        },
      ),
    );
  }
}

class _AvailabilityBadge extends StatelessWidget {
  final bool available;

  const _AvailabilityBadge({
    required this.available,
  });

  @override
  Widget build(BuildContext context) {
    final Color color = available
        ? AppColors.campGreen
        : Colors.black54;

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 7,
        vertical: 4,
      ),
      decoration: BoxDecoration(
        color: color.withOpacity(0.10),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        available
            ? 'Available'
            : 'Unavailable',
        style: TextStyle(
          color: color,
          fontSize: 9,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}

class _GearDetailRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;

  const _GearDetailRow({
    required this.icon,
    required this.title,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: const Color(0xFFF7FAF7),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppColors.borderColor,
        ),
      ),
      child: Row(
        children: [
          Icon(
            icon,
            color: AppColors.campGreen,
            size: 21,
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: Colors.black54,
                    fontSize: 11,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  value,
                  style: const TextStyle(
                    color: AppColors.darkGreen,
                    fontSize: 13,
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

class _EmptyGearView extends StatelessWidget {
  final VoidCallback onClear;

  const _EmptyGearView({
    required this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(30),
        child: Column(
          mainAxisAlignment:
              MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.inventory_2_outlined,
              size: 72,
              color: AppColors.campGreen,
            ),
            const SizedBox(height: 14),
            const Text(
              'No gear listings found',
              style: TextStyle(
                color: AppColors.darkGreen,
                fontWeight: FontWeight.bold,
                fontSize: 19,
              ),
            ),
            const SizedBox(height: 7),
            const Text(
              'Try changing the search text or selected filter.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.black54,
              ),
            ),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: onClear,
              icon: const Icon(
                Icons.filter_alt_off_outlined,
              ),
              label: const Text(
                'Clear Filters',
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  final String message;

  const _ErrorView({
    required this.message,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment:
              MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.error_outline,
              color: Colors.red,
              size: 65,
            ),
            const SizedBox(height: 12),
            const Text(
              'Unable to load gear',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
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

String _gearName(
  Map<String, dynamic> item,
) {
  final String name =
      (item['name'] ?? '')
          .toString()
          .trim();

  return name.isEmpty
      ? 'Unnamed gear'
      : name;
}

String _providerName(
  Map<String, dynamic> item,
) {
  final String name =
      (item['providerName'] ?? '')
          .toString()
          .trim();

  return name.isEmpty
      ? 'Unknown provider'
      : name;
}

bool _isAvailable(
  Map<String, dynamic> item,
) {
  return item['isAvailable'] != false;
}

String _money(dynamic value) {
  if (value is num) {
    return value
        .toDouble()
        .toStringAsFixed(2);
  }

  final double? number =
      double.tryParse(
    value?.toString() ?? '',
  );

  return number?.toStringAsFixed(2) ??
      '0.00';
}