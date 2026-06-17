import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';

import '../models/user_profile.dart';

class ProfileService {
  ProfileService({
    FirebaseFirestore? firestore,
    FirebaseAuth? auth,
    FirebaseStorage? storage,
  })  : _firestore = firestore ?? FirebaseFirestore.instance,
        _auth = auth ?? FirebaseAuth.instance,
        _storage = storage ?? FirebaseStorage.instance;

  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;
  final FirebaseStorage _storage;

  String get currentUserId {
    final String? uid = _auth.currentUser?.uid;

    if (uid == null || uid.isEmpty) {
      throw StateError('You must be logged in.');
    }

    return uid;
  }

  Stream<UserProfile> getCurrentProfile() {
    final String uid = currentUserId;

    return _firestore
        .collection('users')
        .doc(uid)
        .snapshots()
        .map((document) {
      if (!document.exists) {
        return UserProfile.empty(uid).copyWith(
          email: _auth.currentUser?.email ?? '',
          fullName: _auth.currentUser?.displayName ?? '',
        );
      }

      return UserProfile.fromDocument(document);
    });
  }

  Future<UserProfile> getCurrentProfileOnce() async {
    final String uid = currentUserId;

    final DocumentSnapshot<Map<String, dynamic>> document =
    await _firestore.collection('users').doc(uid).get();

    if (!document.exists) {
      return UserProfile.empty(uid).copyWith(
        email: _auth.currentUser?.email ?? '',
        fullName: _auth.currentUser?.displayName ?? '',
      );
    }

    return UserProfile.fromDocument(document);
  }

  Future<String> uploadProfileImage(XFile image) async {
    final String uid = currentUserId;
    final Uint8List bytes = await image.readAsBytes();

    if (bytes.length > 5 * 1024 * 1024) {
      throw StateError('Profile image must be smaller than 5 MB.');
    }

    final String extension =
    image.name.contains('.') ? image.name.split('.').last : 'jpg';

    final Reference reference = _storage.ref().child(
      'profile_images/$uid/profile_${DateTime.now().millisecondsSinceEpoch}.$extension',
    );

    final UploadTask uploadTask = reference.putData(
      bytes,
      SettableMetadata(
        contentType: image.mimeType ?? 'image/jpeg',
      ),
    );

    final TaskSnapshot snapshot = await uploadTask;
    return snapshot.ref.getDownloadURL();
  }

  Future<void> updateRenterProfile({
    required String fullName,
    required String phone,
    required String address,
    required String profileImageUrl,
  }) async {
    final User? user = _auth.currentUser;

    if (user == null) {
      throw StateError('You must be logged in.');
    }

    await _firestore.collection('users').doc(user.uid).set({
      'fullName': fullName.trim(),
      'email': user.email ?? '',
      'phone': phone.trim(),
      'address': address.trim(),
      'profileImageUrl': profileImageUrl.trim(),
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));

    if (fullName.trim().isNotEmpty) {
      await user.updateDisplayName(fullName.trim());
    }
  }

  Future<void> updateProviderProfile({
    required String fullName,
    required String phone,
    required String address,
    required String profileImageUrl,
    required String businessName,
    required String businessDescription,
    required String businessLocation,
  }) async {
    final User? user = _auth.currentUser;

    if (user == null) {
      throw StateError('You must be logged in.');
    }

    await _firestore.collection('users').doc(user.uid).set({
      'fullName': fullName.trim(),
      'email': user.email ?? '',
      'phone': phone.trim(),
      'address': address.trim(),
      'profileImageUrl': profileImageUrl.trim(),
      'businessName': businessName.trim(),
      'businessDescription': businessDescription.trim(),
      'businessLocation': businessLocation.trim(),
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));

    if (fullName.trim().isNotEmpty) {
      await user.updateDisplayName(fullName.trim());
    }
  }
}
