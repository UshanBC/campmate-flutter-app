import 'package:flutter/material.dart';

import '../../../constants/app_colors.dart';
import '../../../models/gear_item.dart';
import '../../../services/gear_service.dart';
import '../../../services/image_upload_service.dart';
import '../add_edit_gear_screen.dart';

class ProviderListingsPage extends StatefulWidget {
  const ProviderListingsPage({super.key});

  @override
  State<ProviderListingsPage> createState() =>
      _ProviderListingsPageState();
}

class _ProviderListingsPageState
    extends State<ProviderListingsPage> {
  final GearService _gearService = GearService();

  final ImageUploadService _imageService =
      ImageUploadService();

  Future<void> _openAddScreen() async {
    await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (context) =>
            const AddEditGearScreen(),
      ),
    );
  }

  Future<void> _openEditScreen(
    GearItem item,
  ) async {
    await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (context) =>
            AddEditGearScreen(
          gearItem: item,
        ),
      ),
    );
  }

  Future<void> _deleteGear(
    GearItem item,
  ) async {
    final bool? confirmed =
        await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text(
            'Delete gear',
          ),
          content: Text(
            'Are you sure you want to delete "${item.name}"?',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(
                  dialogContext,
                  false,
                );
              },
              child: const Text(
                'Cancel',
              ),
            ),
            FilledButton(
              onPressed: () {
                Navigator.pop(
                  dialogContext,
                  true,
                );
              },
              style:
                  FilledButton.styleFrom(
                backgroundColor:
                    Colors.red,
              ),
              child: const Text(
                'Delete',
              ),
            ),
          ],
        );
      },
    );

    if (confirmed != true) {
      return;
    }

    try {
      await _gearService.deleteGear(
        item.id,
      );

      if (item.imageUrl
          .trim()
          .isNotEmpty) {
        await _imageService
            .deleteImageByUrl(
          item.imageUrl,
        );
      }

      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context)
          .showSnackBar(
        const SnackBar(
          content: Text(
            'Gear listing deleted.',
          ),
        ),
      );
    } catch (error) {
      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context)
          .showSnackBar(
        SnackBar(
          content: Text(
            'Unable to delete gear: $error',
          ),
        ),
      );
    }
  }

  Future<void> _changeAvailability(
    GearItem item,
    bool value,
  ) async {
    try {
      await _gearService
          .updateAvailability(
        gearId: item.id,
        isAvailable: value,
      );
    } catch (error) {
      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context)
          .showSnackBar(
        SnackBar(
          content: Text(
            'Unable to update availability: $error',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor:
          AppColors.lightBg,
      body: StreamBuilder<
          List<GearItem>>(
        stream:
            _gearService.getProviderGear(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return _ListingsError(
              message:
                  snapshot.error.toString(),
            );
          }

          if (snapshot.connectionState ==
              ConnectionState.waiting) {
            return const Center(
              child:
                  CircularProgressIndicator(),
            );
          }

          final List<GearItem> items =
              snapshot.data ?? [];

          if (items.isEmpty) {
            return _EmptyListings(
              onAdd: _openAddScreen,
            );
          }

          return ListView.separated(
            padding:
                const EdgeInsets.fromLTRB(
              12,
              12,
              12,
              100,
            ),
            itemCount: items.length,
            separatorBuilder:
                (context, index) {
              return const SizedBox(
                height: 12,
              );
            },
            itemBuilder:
                (context, index) {
              final GearItem item =
                  items[index];

              return _ProviderGearCard(
                item: item,
                onEdit: () {
                  _openEditScreen(
                    item,
                  );
                },
                onDelete: () {
                  _deleteGear(
                    item,
                  );
                },
                onAvailabilityChanged:
                    (value) {
                  _changeAvailability(
                    item,
                    value,
                  );
                },
              );
            },
          );
        },
      ),
      floatingActionButton:
          FloatingActionButton.extended(
        onPressed: _openAddScreen,
        backgroundColor:
            AppColors.campGreen,
        foregroundColor: Colors.white,
        icon: const Icon(
          Icons.add,
        ),
        label: const Text(
          'Add Gear',
        ),
      ),
    );
  }
}

class _ProviderGearCard
    extends StatelessWidget {
  final GearItem item;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final ValueChanged<bool>
      onAvailabilityChanged;

  const _ProviderGearCard({
    required this.item,
    required this.onEdit,
    required this.onDelete,
    required this
        .onAvailabilityChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius:
            BorderRadius.circular(16),
        border: Border.all(
          color:
              AppColors.borderColor,
        ),
      ),
      child: Column(
        crossAxisAlignment:
            CrossAxisAlignment.start,
        children: [
          _GearListingImage(
            imageUrl: item.imageUrl,
          ),

          Padding(
            padding:
                const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        item.name,
                        maxLines: 2,
                        overflow:
                            TextOverflow
                                .ellipsis,
                        style:
                            const TextStyle(
                          fontSize: 17,
                          fontWeight:
                              FontWeight.bold,
                        ),
                      ),
                    ),

                    PopupMenuButton<
                        String>(
                      padding:
                          EdgeInsets.zero,
                      onSelected: (value) {
                        if (value ==
                            'edit') {
                          onEdit();
                        }

                        if (value ==
                            'delete') {
                          onDelete();
                        }
                      },
                      itemBuilder:
                          (context) {
                        return const [
                          PopupMenuItem<
                              String>(
                            value: 'edit',
                            child: Row(
                              children: [
                                Icon(
                                  Icons
                                      .edit_outlined,
                                ),
                                SizedBox(
                                  width: 8,
                                ),
                                Text(
                                  'Edit',
                                ),
                              ],
                            ),
                          ),
                          PopupMenuItem<
                              String>(
                            value: 'delete',
                            child: Row(
                              children: [
                                Icon(
                                  Icons
                                      .delete_outline,
                                  color:
                                      Colors.red,
                                ),
                                SizedBox(
                                  width: 8,
                                ),
                                Text(
                                  'Delete',
                                  style:
                                      TextStyle(
                                    color:
                                        Colors.red,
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

                const SizedBox(
                  height: 6,
                ),

                Text(
                  item.description,
                  maxLines: 2,
                  overflow:
                      TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.black54,
                    fontSize: 13,
                  ),
                ),

                const SizedBox(
                  height: 12,
                ),

                Wrap(
                  spacing: 7,
                  runSpacing: 7,
                  children: [
                    _InfoChip(
                      icon: Icons
                          .category_outlined,
                      label: item.category,
                    ),
                    _InfoChip(
                      icon: Icons
                          .location_on_outlined,
                      label: item.location,
                    ),
                    _InfoChip(
                      icon: Icons
                          .inventory_outlined,
                      label:
                          'Qty ${item.quantity}',
                    ),
                  ],
                ),

                const SizedBox(
                  height: 14,
                ),

                Text(
                  'Rs. ${item.pricePerDay.toStringAsFixed(2)} / day',
                  style:
                      const TextStyle(
                    color:
                        AppColors.campGreen,
                    fontSize: 16,
                    fontWeight:
                        FontWeight.bold,
                  ),
                ),

                const SizedBox(
                  height: 8,
                ),

                Row(
                  children: [
                    Expanded(
                      child: Row(
                        children: [
                          Container(
                            width: 9,
                            height: 9,
                            decoration:
                                BoxDecoration(
                              shape:
                                  BoxShape.circle,
                              color: item
                                      .isAvailable
                                  ? Colors.green
                                  : Colors.red,
                            ),
                          ),

                          const SizedBox(
                            width: 7,
                          ),

                          Flexible(
                            child: Text(
                              item.isAvailable
                                  ? 'Available for rent'
                                  : 'Currently unavailable',
                              overflow:
                                  TextOverflow
                                      .ellipsis,
                              style:
                                  TextStyle(
                                fontSize: 12,
                                fontWeight:
                                    FontWeight
                                        .w500,
                                color: item
                                        .isAvailable
                                    ? Colors.green
                                    : Colors.red,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    Switch(
                      value:
                          item.isAvailable,
                      activeThumbColor:
                          AppColors.campGreen,
                      onChanged:
                          onAvailabilityChanged,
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

class _GearListingImage
    extends StatelessWidget {
  final String imageUrl;

  const _GearListingImage({
    required this.imageUrl,
  });

  @override
  Widget build(BuildContext context) {
    final String cleanUrl =
        imageUrl.trim();

    return SizedBox(
      height: 145,
      width: double.infinity,
      child: cleanUrl.isEmpty
          ? const ColoredBox(
              color:
                  Color(0xFFDCEFE2),
              child: Center(
                child: Icon(
                  Icons
                      .inventory_2_outlined,
                  size: 60,
                  color:
                      AppColors.campGreen,
                ),
              ),
            )
          : Image.network(
              cleanUrl,
              width: double.infinity,
              height: 145,
              fit: BoxFit.cover,

              webHtmlElementStrategy:
                  WebHtmlElementStrategy
                      .prefer,

              loadingBuilder: (
                BuildContext context,
                Widget child,
                ImageChunkEvent?
                    loadingProgress,
              ) {
                if (loadingProgress ==
                    null) {
                  return child;
                }

                final int?
                    expectedBytes =
                    loadingProgress
                        .expectedTotalBytes;

                final int loadedBytes =
                    loadingProgress
                        .cumulativeBytesLoaded;

                return ColoredBox(
                  color: const Color(
                    0xFFDCEFE2,
                  ),
                  child: Center(
                    child:
                        CircularProgressIndicator(
                      value:
                          expectedBytes !=
                                  null
                              ? loadedBytes /
                                  expectedBytes
                              : null,
                    ),
                  ),
                );
              },

              errorBuilder: (
                BuildContext context,
                Object error,
                StackTrace?
                    stackTrace,
              ) {
                debugPrint(
                  'LISTING IMAGE URL: $cleanUrl',
                );

                debugPrint(
                  'LISTING IMAGE ERROR: $error',
                );

                return const ColoredBox(
                  color:
                      Color(0xFFDCEFE2),
                  child: Center(
                    child: Column(
                      mainAxisAlignment:
                          MainAxisAlignment
                              .center,
                      children: [
                        Icon(
                          Icons
                              .broken_image_outlined,
                          size: 50,
                          color: AppColors
                              .campGreen,
                        ),
                        SizedBox(
                          height: 7,
                        ),
                        Text(
                          'Unable to load image',
                          style:
                              TextStyle(
                            color: Colors
                                .black54,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}

class _InfoChip
    extends StatelessWidget {
  final IconData icon;
  final String label;

  const _InfoChip({
    required this.icon,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding:
          const EdgeInsets.symmetric(
        horizontal: 8,
        vertical: 5,
      ),
      decoration: BoxDecoration(
        color: const Color(
          0xFFF0F7F2,
        ),
        borderRadius:
            BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize:
            MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 14,
            color:
                AppColors.campGreen,
          ),

          const SizedBox(
            width: 4,
          ),

          ConstrainedBox(
            constraints:
                const BoxConstraints(
              maxWidth: 110,
            ),
            child: Text(
              label,
              maxLines: 1,
              overflow:
                  TextOverflow.ellipsis,
              style:
                  const TextStyle(
                fontSize: 11,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyListings
    extends StatelessWidget {
  final VoidCallback onAdd;

  const _EmptyListings({
    required this.onAdd,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding:
            const EdgeInsets.all(28),
        child: Column(
          mainAxisAlignment:
              MainAxisAlignment.center,
          children: [
            const Icon(
              Icons
                  .inventory_2_outlined,
              size: 90,
              color:
                  AppColors.campGreen,
            ),

            const SizedBox(
              height: 18,
            ),

            const Text(
              'No Gear Listings',
              style: TextStyle(
                fontSize: 23,
                fontWeight:
                    FontWeight.bold,
                color:
                    AppColors.darkGreen,
              ),
            ),

            const SizedBox(
              height: 8,
            ),

            const Text(
              'Add your first camping item so renters can find it.',
              textAlign:
                  TextAlign.center,
              style: TextStyle(
                color:
                    Colors.black54,
              ),
            ),

            const SizedBox(
              height: 24,
            ),

            ElevatedButton.icon(
              onPressed: onAdd,
              icon: const Icon(
                Icons.add,
              ),
              label: const Text(
                'Add New Gear',
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ListingsError
    extends StatelessWidget {
  final String message;

  const _ListingsError({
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

            const SizedBox(
              height: 14,
            ),

            const Text(
              'Unable to load listings',
              style: TextStyle(
                fontSize: 20,
                fontWeight:
                    FontWeight.bold,
              ),
            ),

            const SizedBox(
              height: 8,
            ),

            Text(
              message,
              textAlign:
                  TextAlign.center,
              style: const TextStyle(
                color:
                    Colors.black54,
              ),
            ),
          ],
        ),
      ),
    );
  }
}