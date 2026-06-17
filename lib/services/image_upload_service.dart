import 'dart:typed_data';

import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';

class ImageUploadService {
  final FirebaseStorage _storage = FirebaseStorage.instance;
  final ImagePicker _picker = ImagePicker();

  Future<XFile?> pickGearImage() {
    return _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
      maxWidth: 1600,
    );
  }

  Future<String> uploadGearImage({
    required XFile image,
    required String providerId,
  }) async {
    final Uint8List bytes = await image.readAsBytes();

    if (bytes.isEmpty) {
      throw StateError('The selected image is empty.');
    }

    final String fileName =
        '${DateTime.now().millisecondsSinceEpoch}_${image.name}';

    final Reference reference = _storage.ref().child(
      'gear_images/$providerId/$fileName',
    );

    final UploadTask uploadTask = reference.putData(
      bytes,
      SettableMetadata(contentType: image.mimeType ?? 'image/jpeg'),
    );

    final TaskSnapshot snapshot = await uploadTask;
    return snapshot.ref.getDownloadURL();
  }

  Future<void> deleteImageByUrl(String imageUrl) async {
    if (imageUrl.trim().isEmpty) return;

    try {
      await _storage.refFromURL(imageUrl).delete();
    } on FirebaseException {
      // Ignore when the old file is already missing.
    }
  }
}
