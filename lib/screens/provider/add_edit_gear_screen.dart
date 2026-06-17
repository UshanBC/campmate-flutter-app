import 'dart:typed_data';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../constants/app_colors.dart';
import '../../constants/gear_categories.dart';
import '../../models/gear_item.dart';
import '../../services/gear_service.dart';
import '../../services/image_upload_service.dart';

class AddEditGearScreen extends StatefulWidget {
  final GearItem? gearItem;

  const AddEditGearScreen({
    super.key,
    this.gearItem,
  });

  bool get isEditing => gearItem != null;

  @override
  State<AddEditGearScreen> createState() => _AddEditGearScreenState();
}

class _AddEditGearScreenState extends State<AddEditGearScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final GearService _gearService = GearService();
  final ImageUploadService _imageService = ImageUploadService();

  late final TextEditingController _nameController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _priceController;
  late final TextEditingController _quantityController;
  late final TextEditingController _locationController;

  String _category = GearCategories.all.first;
  bool _available = true;
  bool _saving = false;
  XFile? _selectedImage;
  String _existingImageUrl = '';

  @override
  void initState() {
    super.initState();
    final GearItem? item = widget.gearItem;

    _nameController = TextEditingController(text: item?.name ?? '');
    _descriptionController = TextEditingController(text: item?.description ?? '');
    _priceController = TextEditingController(
      text: item == null ? '' : item.pricePerDay.toStringAsFixed(2),
    );
    _quantityController = TextEditingController(
      text: item?.quantity.toString() ?? '1',
    );
    _locationController = TextEditingController(text: item?.location ?? '');

    if (item != null && GearCategories.all.contains(item.category)) {
      _category = item.category;
    }

    _available = item?.isAvailable ?? true;
    _existingImageUrl = item?.imageUrl ?? '';
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _priceController.dispose();
    _quantityController.dispose();
    _locationController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    try {
      final XFile? image = await _imageService.pickGearImage();
      if (image == null || !mounted) return;

      setState(() {
        _selectedImage = image;
      });
    } catch (error) {
      _showMessage('Unable to select image: $error');
    }
  }

  Future<void> _saveGear() async {
    if (!_formKey.currentState!.validate()) return;

    final User? user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      _showMessage('Please log in again.');
      return;
    }

    setState(() => _saving = true);

    String imageUrl = _existingImageUrl;

    try {
      if (_selectedImage != null) {
        imageUrl = await _imageService.uploadGearImage(
          image: _selectedImage!,
          providerId: user.uid,
        );
      }

      final String providerName =
      user.displayName?.trim().isNotEmpty == true
          ? user.displayName!.trim()
          : user.email ?? 'CampMate Provider';

      final GearItem item = GearItem(
        id: widget.gearItem?.id ?? '',
        providerId: user.uid,
        providerName: providerName,
        name: _nameController.text.trim(),
        description: _descriptionController.text.trim(),
        category: _category,
        pricePerDay: double.parse(_priceController.text.trim()),
        quantity: int.parse(_quantityController.text.trim()),
        isAvailable: _available,
        location: _locationController.text.trim(),
        imageUrl: imageUrl,
        rating: widget.gearItem?.rating ?? 0,
        reviewCount: widget.gearItem?.reviewCount ?? 0,
        createdAt: widget.gearItem?.createdAt,
        updatedAt: widget.gearItem?.updatedAt,
      );

      if (widget.isEditing) {
        await _gearService.updateGear(item);

        if (_selectedImage != null &&
            _existingImageUrl.isNotEmpty &&
            _existingImageUrl != imageUrl) {
          await _imageService.deleteImageByUrl(_existingImageUrl);
        }
      } else {
        await _gearService.addGear(item);
      }

      if (!mounted) return;
      Navigator.pop(context, true);
    } catch (error) {
      _showMessage(error.toString());
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.lightBg,
      appBar: AppBar(
        title: Text(widget.isEditing ? 'Edit Gear' : 'Add New Gear'),
        backgroundColor: AppColors.campGreen,
        foregroundColor: Colors.white,
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _imageCard(),
              const SizedBox(height: 20),
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'Gear name *',
                  prefixIcon: Icon(Icons.inventory_2_outlined),
                ),
                validator: (value) {
                  if (value == null || value.trim().length < 3) {
                    return 'Enter a valid gear name.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 14),
              DropdownButtonFormField<String>(
                initialValue: _category,
                decoration: const InputDecoration(
                  labelText: 'Category *',
                  prefixIcon: Icon(Icons.category_outlined),
                ),
                items: GearCategories.all.map((category) {
                  return DropdownMenuItem(
                    value: category,
                    child: Text(category),
                  );
                }).toList(),
                onChanged: (value) {
                  if (value != null) setState(() => _category = value);
                },
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _descriptionController,
                minLines: 3,
                maxLines: 5,
                decoration: const InputDecoration(
                  labelText: 'Description *',
                  alignLabelWithHint: true,
                  prefixIcon: Icon(Icons.description_outlined),
                ),
                validator: (value) {
                  if (value == null || value.trim().length < 10) {
                    return 'Enter at least 10 characters.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 14),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _priceController,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: const InputDecoration(
                        labelText: 'Price/day *',
                        prefixText: 'Rs. ',
                      ),
                      validator: (value) {
                        final double? price = double.tryParse(value ?? '');
                        if (price == null || price <= 0) {
                          return 'Invalid price.';
                        }
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextFormField(
                      controller: _quantityController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Quantity *',
                      ),
                      validator: (value) {
                        final int? quantity = int.tryParse(value ?? '');
                        if (quantity == null || quantity < 1) {
                          return 'Minimum 1.';
                        }
                        return null;
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _locationController,
                decoration: const InputDecoration(
                  labelText: 'Pickup location *',
                  prefixIcon: Icon(Icons.location_on_outlined),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Location is required.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 14),
              SwitchListTile(
                value: _available,
                activeThumbColor: AppColors.campGreen,
                title: const Text('Available for rent'),
                subtitle: Text(
                  _available
                      ? 'Renters can see this listing.'
                      : 'This listing is hidden from renters.',
                ),
                onChanged: (value) {
                  setState(() => _available = value);
                },
              ),
              const SizedBox(height: 22),
              ElevatedButton.icon(
                onPressed: _saving ? null : _saveGear,
                icon: _saving
                    ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
                    : const Icon(Icons.save_outlined),
                label: Text(_saving ? 'Saving...' : 'Save Gear'),
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 52),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _imageCard() {
    return Container(
      height: 210,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.borderColor),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (_selectedImage != null)
            FutureBuilder<Uint8List>(
              future: _selectedImage!.readAsBytes(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }
                return Image.memory(snapshot.data!, fit: BoxFit.cover);
              },
            )
          else if (_existingImageUrl.isNotEmpty)
            Image.network(
              _existingImageUrl,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) => _emptyImage(),
            )
          else
            _emptyImage(),
          Positioned(
            right: 12,
            bottom: 12,
            child: FilledButton.icon(
              onPressed: _saving ? null : _pickImage,
              icon: const Icon(Icons.photo_library_outlined),
              label: const Text('Choose Image'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _emptyImage() {
    return const ColoredBox(
      color: Color(0xFFDCEFE2),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.add_photo_alternate_outlined,
            size: 65,
            color: AppColors.campGreen,
          ),
          SizedBox(height: 8),
          Text(
            'Add a gear image',
            style: TextStyle(
              color: AppColors.darkGreen,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}
