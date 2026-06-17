import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../constants/app_colors.dart';
import '../../models/camping_spot.dart';
import '../../services/camping_spot_service.dart';

class AddEditCampingSpotScreen extends StatefulWidget {
  final CampingSpot? campingSpot;

  const AddEditCampingSpotScreen({
    super.key,
    this.campingSpot,
  });

  bool get isEditing => campingSpot != null;

  @override
  State<AddEditCampingSpotScreen> createState() =>
      _AddEditCampingSpotScreenState();
}

class _AddEditCampingSpotScreenState
    extends State<AddEditCampingSpotScreen> {
  final GlobalKey<FormState> _formKey =
      GlobalKey<FormState>();

  final CampingSpotService _service =
      CampingSpotService();

  final ImagePicker _picker = ImagePicker();

  late final TextEditingController _nameController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _locationController;
  late final TextEditingController _addressController;
  late final TextEditingController _contactController;
  late final TextEditingController _entryFeeController;
  late final TextEditingController _facilitiesController;
  late final TextEditingController _latitudeController;
  late final TextEditingController _longitudeController;

  XFile? _selectedImage;
  String _imageUrl = '';
  bool _isActive = true;
  bool _saving = false;

  @override
  void initState() {
    super.initState();

    final CampingSpot? spot = widget.campingSpot;

    _nameController =
        TextEditingController(text: spot?.name ?? '');
    _descriptionController =
        TextEditingController(text: spot?.description ?? '');
    _locationController =
        TextEditingController(text: spot?.location ?? '');
    _addressController =
        TextEditingController(text: spot?.address ?? '');
    _contactController =
        TextEditingController(text: spot?.contactNumber ?? '');
    _entryFeeController = TextEditingController(
      text: spot == null ? '' : spot.entryFee.toString(),
    );
    _facilitiesController = TextEditingController(
      text: spot?.facilities.join(', ') ?? '',
    );
    _latitudeController = TextEditingController(
      text: spot == null || spot.latitude == 0
          ? ''
          : spot.latitude.toString(),
    );
    _longitudeController = TextEditingController(
      text: spot == null || spot.longitude == 0
          ? ''
          : spot.longitude.toString(),
    );

    _imageUrl = spot?.imageUrl ?? '';
    _isActive = spot?.isActive ?? true;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _locationController.dispose();
    _addressController.dispose();
    _contactController.dispose();
    _entryFeeController.dispose();
    _facilitiesController.dispose();
    _latitudeController.dispose();
    _longitudeController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final XFile? image = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 82,
      maxWidth: 1600,
    );

    if (image == null || !mounted) {
      return;
    }

    setState(() {
      _selectedImage = image;
    });
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    setState(() {
      _saving = true;
    });

    try {
      String finalImageUrl = _imageUrl;

      if (_selectedImage != null) {
        finalImageUrl = await _service
            .uploadCampingSpotImage(
          _selectedImage!,
        );
      }

      final List<String> facilities =
          _facilitiesController.text
              .split(',')
              .map((item) => item.trim())
              .where((item) => item.isNotEmpty)
              .toList();

      final CampingSpot spot = CampingSpot(
        id: widget.campingSpot?.id ?? '',
        name: _nameController.text,
        description: _descriptionController.text,
        location: _locationController.text,
        address: _addressController.text,
        imageUrl: finalImageUrl,
        contactNumber: _contactController.text,
        entryFee: double.tryParse(
              _entryFeeController.text.trim(),
            ) ??
            0,
        facilities: facilities,
        latitude: double.tryParse(
              _latitudeController.text.trim(),
            ) ??
            0,
        longitude: double.tryParse(
              _longitudeController.text.trim(),
            ) ??
            0,
        isActive: _isActive,
        rating: widget.campingSpot?.rating ?? 0,
        reviewCount:
            widget.campingSpot?.reviewCount ?? 0,
        createdBy:
            widget.campingSpot?.createdBy ?? '',
        createdAt:
            widget.campingSpot?.createdAt,
        updatedAt:
            widget.campingSpot?.updatedAt,
      );

      if (widget.isEditing) {
        await _service.updateCampingSpot(spot);
      } else {
        await _service.createCampingSpot(spot);
      }

      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            widget.isEditing
                ? 'Camping spot updated.'
                : 'Camping spot added.',
          ),
        ),
      );

      Navigator.pop(context, true);
    } catch (error) {
      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            error
                .toString()
                .replaceFirst('Bad state: ', '')
                .replaceFirst(
                  'Invalid argument(s): ',
                  '',
                ),
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _saving = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.lightBg,
      appBar: AppBar(
        title: Text(
          widget.isEditing
              ? 'Edit Camping Spot'
              : 'Add Camping Spot',
        ),
        backgroundColor: AppColors.campGreen,
        foregroundColor: Colors.white,
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(18),
          children: [
            GestureDetector(
              onTap: _pickImage,
              child: Container(
                height: 210,
                clipBehavior: Clip.antiAlias,
                decoration: BoxDecoration(
                  color: const Color(0xFFDCEFE2),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: AppColors.borderColor,
                  ),
                ),
                child: _selectedImage != null
                    ? FutureBuilder<Uint8List>(
                        future:
                            _selectedImage!.readAsBytes(),
                        builder: (context, snapshot) {
                          if (!snapshot.hasData) {
                            return const Center(
                              child:
                                  CircularProgressIndicator(),
                            );
                          }

                          return Image.memory(
                            snapshot.data!,
                            fit: BoxFit.cover,
                          );
                        },
                      )
                    : _imageUrl.trim().isNotEmpty
                        ? Image.network(
                            _imageUrl.trim(),
                            fit: BoxFit.cover,
                            webHtmlElementStrategy:
                                WebHtmlElementStrategy
                                    .prefer,
                            errorBuilder: (
                              context,
                              error,
                              stackTrace,
                            ) {
                              return const _ImagePlaceholder();
                            },
                          )
                        : const _ImagePlaceholder(),
              ),
            ),

            const SizedBox(height: 8),

            const Text(
              'Tap the image area to select a photo.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.black54,
                fontSize: 12,
              ),
            ),

            const SizedBox(height: 20),

            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Camping spot name *',
                prefixIcon:
                    Icon(Icons.landscape_outlined),
              ),
              validator: (value) {
                if (value == null ||
                    value.trim().isEmpty) {
                  return 'Enter the camping spot name.';
                }

                return null;
              },
            ),

            const SizedBox(height: 14),

            TextFormField(
              controller: _locationController,
              decoration: const InputDecoration(
                labelText: 'Location *',
                prefixIcon:
                    Icon(Icons.location_on_outlined),
              ),
              validator: (value) {
                if (value == null ||
                    value.trim().isEmpty) {
                  return 'Enter the location.';
                }

                return null;
              },
            ),

            const SizedBox(height: 14),

            TextFormField(
              controller: _addressController,
              minLines: 2,
              maxLines: 4,
              decoration: const InputDecoration(
                labelText: 'Full address',
                prefixIcon: Icon(Icons.home_outlined),
                alignLabelWithHint: true,
              ),
            ),

            const SizedBox(height: 14),

            TextFormField(
              controller: _descriptionController,
              minLines: 4,
              maxLines: 7,
              maxLength: 700,
              decoration: const InputDecoration(
                labelText: 'Description *',
                prefixIcon:
                    Icon(Icons.description_outlined),
                alignLabelWithHint: true,
              ),
              validator: (value) {
                if (value == null ||
                    value.trim().isEmpty) {
                  return 'Enter a description.';
                }

                return null;
              },
            ),

            const SizedBox(height: 14),

            TextFormField(
              controller: _contactController,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(
                labelText: 'Contact number',
                prefixIcon: Icon(Icons.phone_outlined),
              ),
            ),

            const SizedBox(height: 14),

            TextFormField(
              controller: _entryFeeController,
              keyboardType:
                  const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: const InputDecoration(
                labelText: 'Entry fee',
                prefixIcon:
                    Icon(Icons.payments_outlined),
              ),
            ),

            const SizedBox(height: 14),

            TextFormField(
              controller: _facilitiesController,
              minLines: 2,
              maxLines: 4,
              decoration: const InputDecoration(
                labelText:
                    'Facilities separated by commas',
                hintText:
                    'Water, Toilets, Parking, Electricity',
                prefixIcon:
                    Icon(Icons.checklist_outlined),
                alignLabelWithHint: true,
              ),
            ),

            const SizedBox(height: 14),

            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller:
                        _latitudeController,
                    keyboardType:
                        const TextInputType
                            .numberWithOptions(
                      decimal: true,
                      signed: true,
                    ),
                    decoration:
                        const InputDecoration(
                      labelText: 'Latitude',
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    controller:
                        _longitudeController,
                    keyboardType:
                        const TextInputType
                            .numberWithOptions(
                      decimal: true,
                      signed: true,
                    ),
                    decoration:
                        const InputDecoration(
                      labelText: 'Longitude',
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 14),

            SwitchListTile(
              value: _isActive,
              onChanged: (value) {
                setState(() {
                  _isActive = value;
                });
              },
              title: const Text(
                'Visible to renters',
              ),
              subtitle: const Text(
                'Inactive spots are hidden from Explore.',
              ),
              activeThumbColor:
                  AppColors.campGreen,
              contentPadding: EdgeInsets.zero,
            ),

            const SizedBox(height: 24),

            ElevatedButton.icon(
              onPressed: _saving ? null : _save,
              icon: _saving
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child:
                          CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(Icons.save_outlined),
              label: Text(
                _saving
                    ? 'Saving...'
                    : widget.isEditing
                        ? 'Update Camping Spot'
                        : 'Add Camping Spot',
              ),
              style: ElevatedButton.styleFrom(
                minimumSize:
                    const Size(double.infinity, 52),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ImagePlaceholder extends StatelessWidget {
  const _ImagePlaceholder();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Column(
        mainAxisAlignment:
            MainAxisAlignment.center,
        children: [
          Icon(
            Icons.add_photo_alternate_outlined,
            size: 60,
            color: AppColors.campGreen,
          ),
          SizedBox(height: 8),
          Text('Select camping spot image'),
        ],
      ),
    );
  }
}
