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
  final CampingSpotService _service =
      CampingSpotService();

  Future<void> _openAdd() async {
    await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (context) =>
            const AddEditCampingSpotScreen(),
      ),
    );
  }

  Future<void> _openEdit(
    CampingSpot spot,
  ) async {
    await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (context) =>
            AddEditCampingSpotScreen(
          campingSpot: spot,
        ),
      ),
    );
  }

  Future<void> _delete(
    CampingSpot spot,
  ) async {
    final bool? confirmed =
        await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text(
            'Delete camping spot',
          ),
          content: Text(
            'Delete "${spot.name}" permanently?',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(
                  dialogContext,
                  false,
                );
              },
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
      await _service.deleteCampingSpot(
        spot.id,
      );
    } catch (error) {
      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(error.toString()),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.lightBg,
      appBar: AppBar(
        title: const Text(
          'Manage Camping Spots',
        ),
        backgroundColor: AppColors.campGreen,
        foregroundColor: Colors.white,
      ),
      body: StreamBuilder<List<CampingSpot>>(
        stream: _service.getAllCampingSpots(),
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
              child: CircularProgressIndicator(),
            );
          }

          final List<CampingSpot> spots =
              snapshot.data!;

          if (spots.isEmpty) {
            return const Center(
              child: Text(
                'No camping spots added yet.',
              ),
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(
              12,
              12,
              12,
              90,
            ),
            itemCount: spots.length,
            separatorBuilder: (
              context,
              index,
            ) {
              return const SizedBox(
                height: 10,
              );
            },
            itemBuilder: (context, index) {
              final CampingSpot spot =
                  spots[index];

              return Card(
                child: ListTile(
                  contentPadding:
                      const EdgeInsets.all(10),
                  leading: ClipRRect(
                    borderRadius:
                        BorderRadius.circular(10),
                    child: SizedBox(
                      width: 72,
                      height: 72,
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
                              spot.imageUrl.trim(),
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
                  title: Text(
                    spot.name,
                    maxLines: 1,
                    overflow:
                        TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  subtitle: Column(
                    crossAxisAlignment:
                        CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 5),
                      Text(
                        spot.location,
                        maxLines: 1,
                        overflow:
                            TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 5),
                      Text(
                        spot.isActive
                            ? 'Visible to renters'
                            : 'Hidden',
                        style: TextStyle(
                          color: spot.isActive
                              ? Colors.green
                              : Colors.red,
                        ),
                      ),
                    ],
                  ),
                  trailing: PopupMenuButton<String>(
                    onSelected: (value) {
                      if (value == 'edit') {
                        _openEdit(spot);
                      } else if (value ==
                          'toggle') {
                        _service.updateActiveStatus(
                          spotId: spot.id,
                          isActive:
                              !spot.isActive,
                        );
                      } else if (value ==
                          'delete') {
                        _delete(spot);
                      }
                    },
                    itemBuilder: (context) {
                      return [
                        const PopupMenuItem(
                          value: 'edit',
                          child: Text('Edit'),
                        ),
                        PopupMenuItem(
                          value: 'toggle',
                          child: Text(
                            spot.isActive
                                ? 'Hide from renters'
                                : 'Show to renters',
                          ),
                        ),
                        const PopupMenuItem(
                          value: 'delete',
                          child: Text(
                            'Delete',
                            style: TextStyle(
                              color: Colors.red,
                            ),
                          ),
                        ),
                      ];
                    },
                  ),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton:
          FloatingActionButton.extended(
        onPressed: _openAdd,
        icon: const Icon(Icons.add),
        label: const Text(
          'Add Camping Spot',
        ),
        backgroundColor:
            AppColors.campGreen,
        foregroundColor: Colors.white,
      ),
    );
  }
}
