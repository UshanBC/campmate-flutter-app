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

class _ProviderListingsPageState extends State<ProviderListingsPage> {
  final GearService _gearService = GearService();
  final ImageUploadService _imageService = ImageUploadService();

  Future<void> _openAddScreen() async {
    await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (context) => const AddEditGearScreen(),
      ),
    );
  }

  Future<void> _openEditScreen(GearItem item) async {
    await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (context) => AddEditGearScreen(gearItem: item),
      ),
    );
  }

  Future<void> _deleteGear(GearItem item) async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Delete gear'),
          content: Text('Delete "${item.name}"?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              style: FilledButton.styleFrom(backgroundColor: Colors.red),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );

    if (confirmed != true) return;

    try {
      await _gearService.deleteGear(item.id);
      await _imageService.deleteImageByUrl(item.imageUrl);

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Gear listing deleted.')),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Unable to delete gear: $error')),
      );
    }
  }

  Future<void> _changeAvailability(GearItem item, bool value) async {
    try {
      await _gearService.updateAvailability(
        gearId: item.id,
        isAvailable: value,
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Unable to update availability: $error')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.lightBg,
      body: StreamBuilder<List<GearItem>>(
        stream: _gearService.getProviderGear(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  'Unable to load listings:\n${snapshot.error}',
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final List<GearItem> items = snapshot.data ?? [];

          if (items.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(28),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.inventory_2_outlined,
                      size: 90,
                      color: AppColors.campGreen,
                    ),
                    const SizedBox(height: 18),
                    const Text(
                      'No Gear Listings',
                      style: TextStyle(
                        fontSize: 23,
                        fontWeight: FontWeight.bold,
                        color: AppColors.darkGreen,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Add your first camping item so renters can find it.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.black54),
                    ),
                    const SizedBox(height: 24),
                    ElevatedButton.icon(
                      onPressed: _openAddScreen,
                      icon: const Icon(Icons.add),
                      label: const Text('Add New Gear'),
                    ),
                  ],
                ),
              ),
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
            itemCount: items.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final GearItem item = items[index];
              return _ProviderGearCard(
                item: item,
                onEdit: () => _openEditScreen(item),
                onDelete: () => _deleteGear(item),
                onAvailabilityChanged: (value) {
                  _changeAvailability(item, value);
                },
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openAddScreen,
        backgroundColor: AppColors.campGreen,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Add Gear'),
      ),
    );
  }
}

class _ProviderGearCard extends StatelessWidget {
  final GearItem item;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final ValueChanged<bool> onAvailabilityChanged;

  const _ProviderGearCard({
    required this.item,
    required this.onEdit,
    required this.onDelete,
    required this.onAvailabilityChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            height: 170,
            width: double.infinity,
            child: item.imageUrl.isEmpty
                ? const ColoredBox(
                    color: Color(0xFFDCEFE2),
                    child: Icon(
                      Icons.inventory_2_outlined,
                      size: 65,
                      color: AppColors.campGreen,
                    ),
                  )
                : Image.network(
                    item.imageUrl,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) {
                      return const ColoredBox(
                        color: Color(0xFFDCEFE2),
                        child: Icon(
                          Icons.broken_image_outlined,
                          size: 60,
                          color: AppColors.campGreen,
                        ),
                      );
                    },
                  ),
          ),
          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        item.name,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    PopupMenuButton<String>(
                      onSelected: (value) {
                        if (value == 'edit') onEdit();
                        if (value == 'delete') onDelete();
                      },
                      itemBuilder: (_) => const [
                        PopupMenuItem(
                          value: 'edit',
                          child: Text('Edit'),
                        ),
                        PopupMenuItem(
                          value: 'delete',
                          child: Text(
                            'Delete',
                            style: TextStyle(color: Colors.red),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  item.description,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: Colors.black54),
                ),
                const SizedBox(height: 10),
                Text('${item.category} • ${item.location} • Qty ${item.quantity}'),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Rs. ${item.pricePerDay.toStringAsFixed(2)} / day',
                        style: const TextStyle(
                          color: AppColors.campGreen,
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const Text('Available'),
                    Switch(
                      value: item.isAvailable,
                      activeThumbColor: AppColors.campGreen,
                      onChanged: onAvailabilityChanged,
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
