import 'package:flutter/material.dart';

import '../../../constants/app_colors.dart';
import '../../../models/camping_spot.dart';
import '../../../services/camping_spot_service.dart';
import '../add_edit_camping_spot_screen.dart';

class ManageCampingSpotsPage extends StatefulWidget {
  const ManageCampingSpotsPage({super.key});

  @override
  State<ManageCampingSpotsPage> createState() =>
      _ManageCampingSpotsPageState();
}

class _ManageCampingSpotsPageState
    extends State<ManageCampingSpotsPage> {
  final CampingSpotService _service = CampingSpotService();

  final TextEditingController _searchController =
      TextEditingController();

  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _openAdd() async {
    await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (context) =>
            const AddEditCampingSpotScreen(),
      ),
    );
  }

  Future<void> _openEdit(CampingSpot spot) async {
    await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (context) => AddEditCampingSpotScreen(
          campingSpot: spot,
        ),
      ),
    );
  }

  Future<void> _toggleStatus(CampingSpot spot) async {
    try {
      await _service.updateActiveStatus(
        spotId: spot.id,
        isActive: !spot.isActive,
      );

      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: AppColors.campGreen,
          content: Text(
            spot.isActive
                ? '${spot.name} is now hidden from renters.'
                : '${spot.name} is now visible to renters.',
          ),
        ),
      );
    } catch (error) {
      if (!mounted) {
        return;
      }

      _showError(error.toString());
    }
  }

  Future<void> _delete(CampingSpot spot) async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: Colors.white,
          surfaceTintColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          icon: const CircleAvatar(
            radius: 25,
            backgroundColor: Color(0xFFFFE7E7),
            child: Icon(
              Icons.delete_outline,
              color: Colors.red,
            ),
          ),
          title: const Text(
            'Delete camping spot?',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontWeight: FontWeight.bold,
            ),
          ),
          content: Text(
            'Are you sure you want to permanently delete '
            '"${spot.name}"?',
            textAlign: TextAlign.center,
          ),
          actionsAlignment: MainAxisAlignment.center,
          actions: [
            OutlinedButton(
              onPressed: () {
                Navigator.pop(
                  dialogContext,
                  false,
                );
              },
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.campGreen,
                side: const BorderSide(
                  color: AppColors.campGreen,
                ),
              ),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                Navigator.pop(
                  dialogContext,
                  true,
                );
              },
              style: FilledButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );

    if (confirmed != true) {
      return;
    }

    try {
      await _service.deleteCampingSpot(spot.id);

      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: AppColors.campGreen,
          content: Text(
            '${spot.name} was deleted successfully.',
          ),
        ),
      );
    } catch (error) {
      if (!mounted) {
        return;
      }

      _showError(error.toString());
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: Colors.red.shade700,
        content: Text(message),
      ),
    );
  }

  List<CampingSpot> _filterSpots(
    List<CampingSpot> spots,
  ) {
    final String query =
        _searchQuery.trim().toLowerCase();

    if (query.isEmpty) {
      return spots;
    }

    return spots.where((spot) {
      final String name = spot.name.toLowerCase();
      final String location =
          spot.location.toLowerCase();

      return name.contains(query) ||
          location.contains(query);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.lightBg,
      appBar: AppBar(
        title: const Text(
          'Manage Camping Spots',
          style: TextStyle(
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: true,
        backgroundColor: AppColors.campGreen,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            tooltip: 'Add Camping Spot',
            onPressed: _openAdd,
            icon: const Icon(
              Icons.add_circle_outline,
            ),
          ),
        ],
      ),
      body: StreamBuilder<List<CampingSpot>>(
        stream: _service.getAllCampingSpots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return _ErrorState(
              message: snapshot.error.toString(),
            );
          }

          if (!snapshot.hasData) {
            return const Center(
              child: CircularProgressIndicator(
                color: AppColors.campGreen,
              ),
            );
          }

          final List<CampingSpot> allSpots =
              snapshot.data!;

          final List<CampingSpot> visibleSpots =
              allSpots.where((spot) {
            return spot.isActive;
          }).toList();

          final List<CampingSpot> hiddenSpots =
              allSpots.where((spot) {
            return !spot.isActive;
          }).toList();

          final List<CampingSpot> filteredSpots =
              _filterSpots(allSpots);

          return Column(
            children: [
              _buildSummarySection(
                total: allSpots.length,
                visible: visibleSpots.length,
                hidden: hiddenSpots.length,
              ),
              _buildSearchField(),
              Expanded(
                child: allSpots.isEmpty
                    ? _buildEmptyState()
                    : filteredSpots.isEmpty
                        ? _buildNoSearchResults()
                        : ListView.separated(
                            padding:
                                const EdgeInsets.fromLTRB(
                              16,
                              4,
                              16,
                              105,
                            ),
                            itemCount:
                                filteredSpots.length,
                            separatorBuilder: (
                              context,
                              index,
                            ) {
                              return const SizedBox(
                                height: 12,
                              );
                            },
                            itemBuilder: (
                              context,
                              index,
                            ) {
                              final CampingSpot spot =
                                  filteredSpots[index];

                              return _buildSpotCard(
                                spot,
                              );
                            },
                          ),
              ),
            ],
          );
        },
      ),
      floatingActionButton:
          FloatingActionButton.extended(
        onPressed: _openAdd,
        backgroundColor: AppColors.campGreen,
        foregroundColor: Colors.white,
        elevation: 5,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        icon: const Icon(Icons.add),
        label: const Text(
          'Add Camping Spot',
          style: TextStyle(
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  Widget _buildSummarySection({
    required int total,
    required int visible,
    required int hidden,
  }) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.fromLTRB(
        16,
        16,
        16,
        12,
      ),
      padding: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 18,
      ),
      decoration: BoxDecoration(
        color: AppColors.campGreen,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppColors.campGreen.withOpacity(0.18),
            blurRadius: 12,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(
                Icons.landscape_outlined,
                color: Colors.white,
                size: 28,
              ),
              SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Camping Spot Management',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 7),
          const Text(
            'Add and control camping locations shown to renters.',
            style: TextStyle(
              color: Color(0xFFDCEFE2),
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                child: _SummaryItem(
                  value: total,
                  label: 'Total',
                  icon: Icons.landscape_outlined,
                ),
              ),
              _buildSummaryDivider(),
              Expanded(
                child: _SummaryItem(
                  value: visible,
                  label: 'Visible',
                  icon: Icons.visibility_outlined,
                ),
              ),
              _buildSummaryDivider(),
              Expanded(
                child: _SummaryItem(
                  value: hidden,
                  label: 'Hidden',
                  icon: Icons.visibility_off_outlined,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryDivider() {
    return Container(
      width: 1,
      height: 43,
      color: Colors.white.withOpacity(0.25),
    );
  }

  Widget _buildSearchField() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        16,
        0,
        16,
        12,
      ),
      child: TextField(
        controller: _searchController,
        onChanged: (value) {
          setState(() {
            _searchQuery = value;
          });
        },
        decoration: InputDecoration(
          hintText: 'Search by name or location',
          hintStyle: const TextStyle(
            color: Colors.black45,
            fontSize: 14,
          ),
          prefixIcon: const Icon(
            Icons.search,
            color: AppColors.campGreen,
          ),
          suffixIcon: _searchQuery.isNotEmpty
              ? IconButton(
                  tooltip: 'Clear search',
                  onPressed: () {
                    _searchController.clear();

                    setState(() {
                      _searchQuery = '';
                    });
                  },
                  icon: const Icon(
                    Icons.close,
                    color: Colors.black54,
                  ),
                )
              : null,
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.symmetric(
            vertical: 14,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(15),
            borderSide: BorderSide(
              color:
                  AppColors.campGreen.withOpacity(0.25),
            ),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(15),
            borderSide: const BorderSide(
              color: AppColors.campGreen,
              width: 1.5,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSpotCard(CampingSpot spot) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: () => _openEdit(spot),
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: spot.isActive
                  ? AppColors.campGreen.withOpacity(0.25)
                  : Colors.grey.shade300,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.045),
                blurRadius: 8,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              _buildCampingSpotImage(spot),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,
                  children: [
                    Text(
                      spot.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Color(0xFF17211A),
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
                          color: Colors.black54,
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            spot.location,
                            maxLines: 1,
                            overflow:
                                TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 13,
                              color: Colors.black54,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 9),
                    _buildStatusBadge(spot),
                  ],
                ),
              ),
              const SizedBox(width: 5),
              PopupMenuButton<String>(
                tooltip: 'Camping spot options',
                color: Colors.white,
                surfaceTintColor: Colors.transparent,
                icon: const Icon(
                  Icons.more_vert,
                  color: Colors.black54,
                ),
                onSelected: (value) {
                  if (value == 'edit') {
                    _openEdit(spot);
                  } else if (value == 'toggle') {
                    _toggleStatus(spot);
                  } else if (value == 'delete') {
                    _delete(spot);
                  }
                },
                itemBuilder: (context) {
                  return [
                    const PopupMenuItem<String>(
                      value: 'edit',
                      child: Row(
                        children: [
                          Icon(
                            Icons.edit_outlined,
                            color: AppColors.campGreen,
                          ),
                          SizedBox(width: 10),
                          Text('Edit camping spot'),
                        ],
                      ),
                    ),
                    PopupMenuItem<String>(
                      value: 'toggle',
                      child: Row(
                        children: [
                          Icon(
                            spot.isActive
                                ? Icons
                                    .visibility_off_outlined
                                : Icons
                                    .visibility_outlined,
                            color: AppColors.campGreen,
                          ),
                          const SizedBox(width: 10),
                          Text(
                            spot.isActive
                                ? 'Hide from renters'
                                : 'Show to renters',
                          ),
                        ],
                      ),
                    ),
                    const PopupMenuDivider(),
                    const PopupMenuItem<String>(
                      value: 'delete',
                      child: Row(
                        children: [
                          Icon(
                            Icons.delete_outline,
                            color: Colors.red,
                          ),
                          SizedBox(width: 10),
                          Text(
                            'Delete camping spot',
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

  Widget _buildCampingSpotImage(CampingSpot spot) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: SizedBox(
        width: 82,
        height: 82,
        child: spot.imageUrl.trim().isEmpty
            ? const ColoredBox(
                color: Color(0xFFE3F3E8),
                child: Icon(
                  Icons.landscape_outlined,
                  color: AppColors.campGreen,
                  size: 31,
                ),
              )
            : Image.network(
                spot.imageUrl.trim(),
                fit: BoxFit.cover,
                webHtmlElementStrategy:
                    WebHtmlElementStrategy.prefer,
                loadingBuilder: (
                  context,
                  child,
                  loadingProgress,
                ) {
                  if (loadingProgress == null) {
                    return child;
                  }

                  return const ColoredBox(
                    color: Color(0xFFE3F3E8),
                    child: Center(
                      child: SizedBox(
                        width: 23,
                        height: 23,
                        child:
                            CircularProgressIndicator(
                          strokeWidth: 2,
                          color: AppColors.campGreen,
                        ),
                      ),
                    ),
                  );
                },
                errorBuilder: (
                  context,
                  error,
                  stackTrace,
                ) {
                  return const ColoredBox(
                    color: Color(0xFFE3F3E8),
                    child: Icon(
                      Icons.broken_image_outlined,
                      color: AppColors.campGreen,
                      size: 30,
                    ),
                  );
                },
              ),
      ),
    );
  }

  Widget _buildStatusBadge(CampingSpot spot) {
    final Color backgroundColor = spot.isActive
        ? const Color(0xFFE3F3E8)
        : const Color(0xFFFFECEC);

    final Color textColor = spot.isActive
        ? AppColors.campGreen
        : Colors.red.shade700;

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 9,
        vertical: 5,
      ),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            spot.isActive
                ? Icons.visibility_outlined
                : Icons.visibility_off_outlined,
            size: 14,
            color: textColor,
          ),
          const SizedBox(width: 5),
          Text(
            spot.isActive
                ? 'Visible to renters'
                : 'Hidden from renters',
            style: TextStyle(
              color: textColor,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(30),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 90,
              height: 90,
              decoration: const BoxDecoration(
                color: Color(0xFFE3F3E8),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.landscape_outlined,
                color: AppColors.campGreen,
                size: 45,
              ),
            ),
            const SizedBox(height: 18),
            const Text(
              'No camping spots yet',
              style: TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 7),
            const Text(
              'Add your first camping spot so renters can find it.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.black54,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: _openAdd,
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.campGreen,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 13,
                ),
              ),
              icon: const Icon(Icons.add),
              label: const Text(
                'Add Camping Spot',
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNoSearchResults() {
    return const Center(
      child: Padding(
        padding: EdgeInsets.all(30),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.search_off_rounded,
              color: AppColors.campGreen,
              size: 55,
            ),
            SizedBox(height: 12),
            Text(
              'No matching camping spots',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 6),
            Text(
              'Try searching with another name or location.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.black54,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SummaryItem extends StatelessWidget {
  final int value;
  final String label;
  final IconData icon;

  const _SummaryItem({
    required this.value,
    required this.label,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(
          icon,
          color: Colors.white,
          size: 21,
        ),
        const SizedBox(height: 4),
        Text(
          '$value',
          style: const TextStyle(
            color: Colors.white,
            fontSize: 21,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          label,
          style: const TextStyle(
            color: Color(0xFFDCEFE2),
            fontSize: 11,
          ),
        ),
      ],
    );
  }
}

class _ErrorState extends StatelessWidget {
  final String message;

  const _ErrorState({
    required this.message,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(25),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.error_outline,
              color: Colors.red,
              size: 50,
            ),
            const SizedBox(height: 12),
            const Text(
              'Unable to load camping spots',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 7),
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