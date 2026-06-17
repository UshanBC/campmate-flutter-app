import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../constants/app_colors.dart';
import '../../models/user_profile.dart';
import '../../services/profile_service.dart';

class EditProviderProfileScreen extends StatefulWidget {
  final UserProfile profile;

  const EditProviderProfileScreen({
    super.key,
    required this.profile,
  });

  @override
  State<EditProviderProfileScreen> createState() =>
      _EditProviderProfileScreenState();
}

class _EditProviderProfileScreenState
    extends State<EditProviderProfileScreen> {
  final ProfileService _profileService = ProfileService();
  final ImagePicker _picker = ImagePicker();
  final GlobalKey<FormState> _formKey =
  GlobalKey<FormState>();

  late final TextEditingController _nameController;
  late final TextEditingController _phoneController;
  late final TextEditingController _addressController;
  late final TextEditingController _businessNameController;
  late final TextEditingController _businessDescriptionController;
  late final TextEditingController _businessLocationController;

  XFile? _selectedImage;
  String _imageUrl = '';
  bool _saving = false;

  @override
  void initState() {
    super.initState();

    _nameController =
        TextEditingController(text: widget.profile.fullName);
    _phoneController =
        TextEditingController(text: widget.profile.phone);
    _addressController =
        TextEditingController(text: widget.profile.address);
    _businessNameController =
        TextEditingController(text: widget.profile.businessName);
    _businessDescriptionController = TextEditingController(
      text: widget.profile.businessDescription,
    );
    _businessLocationController = TextEditingController(
      text: widget.profile.businessLocation,
    );
    _imageUrl = widget.profile.profileImageUrl;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    _businessNameController.dispose();
    _businessDescriptionController.dispose();
    _businessLocationController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final XFile? image = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
      maxWidth: 1200,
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
        finalImageUrl = await _profileService
            .uploadProfileImage(_selectedImage!);
      }

      await _profileService.updateProviderProfile(
        fullName: _nameController.text,
        phone: _phoneController.text,
        address: _addressController.text,
        profileImageUrl: finalImageUrl,
        businessName: _businessNameController.text,
        businessDescription:
        _businessDescriptionController.text,
        businessLocation:
        _businessLocationController.text,
      );

      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Provider profile updated.'),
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
            error.toString().replaceFirst('Bad state: ', ''),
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
        title: const Text('Edit Provider Profile'),
        backgroundColor: AppColors.campGreen,
        foregroundColor: Colors.white,
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(18),
          children: [
            Center(
              child: Stack(
                children: [
                  CircleAvatar(
                    radius: 58,
                    backgroundColor: const Color(0xFFDCEFE2),
                    backgroundImage:
                    _selectedImage == null &&
                        _imageUrl.trim().isNotEmpty
                        ? NetworkImage(_imageUrl.trim())
                        : null,
                    child: _selectedImage != null
                        ? ClipOval(
                      child: FutureBuilder<List<int>>(
                        future: _selectedImage!.readAsBytes(),
                        builder: (context, snapshot) {
                          if (!snapshot.hasData) {
                            return const CircularProgressIndicator();
                          }

                          return Image.memory(
                            Uint8List.fromList(snapshot.data!),
                            width: 116,
                            height: 116,
                            fit: BoxFit.cover,
                          );
                        },
                      ),
                    )
                        : _imageUrl.trim().isEmpty
                        ? const Icon(
                      Icons.storefront_outlined,
                      size: 60,
                      color: AppColors.campGreen,
                    )
                        : null,
                  ),
                  Positioned(
                    right: 0,
                    bottom: 0,
                    child: IconButton.filled(
                      onPressed: _pickImage,
                      icon: const Icon(Icons.camera_alt_outlined),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 26),
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Owner full name',
                prefixIcon: Icon(Icons.person_outline),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Enter your full name.';
                }
                return null;
              },
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _businessNameController,
              decoration: const InputDecoration(
                labelText: 'Business name',
                prefixIcon: Icon(Icons.storefront_outlined),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Enter the business name.';
                }
                return null;
              },
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _phoneController,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(
                labelText: 'Phone number',
                prefixIcon: Icon(Icons.phone_outlined),
              ),
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _businessLocationController,
              decoration: const InputDecoration(
                labelText: 'Business / pickup location',
                prefixIcon: Icon(Icons.location_on_outlined),
              ),
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _addressController,
              minLines: 2,
              maxLines: 4,
              decoration: const InputDecoration(
                labelText: 'Address',
                prefixIcon: Icon(Icons.home_outlined),
                alignLabelWithHint: true,
              ),
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _businessDescriptionController,
              minLines: 3,
              maxLines: 6,
              maxLength: 500,
              decoration: const InputDecoration(
                labelText: 'Business description',
                prefixIcon: Icon(Icons.description_outlined),
                alignLabelWithHint: true,
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: _saving ? null : _save,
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
              label: Text(
                _saving ? 'Saving...' : 'Save Changes',
              ),
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(double.infinity, 52),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
