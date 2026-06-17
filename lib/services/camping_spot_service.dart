import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';

import '../models/camping_spot.dart';

class CampingSpotService {
  CampingSpotService({
    FirebaseFirestore? firestore,
    FirebaseAuth? auth,
    FirebaseStorage? storage,
  })  : _firestore = firestore ?? FirebaseFirestore.instance,
        _auth = auth ?? FirebaseAuth.instance,
        _storage = storage ?? FirebaseStorage.instance;

  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;
  final FirebaseStorage _storage;

  CollectionReference<Map<String, dynamic>> get _spots {
    return _firestore.collection('campingSpots');
  }

  String get _currentUserId {
    final String? uid = _auth.currentUser?.uid;

    if (uid == null || uid.isEmpty) {
      throw StateError('You must be logged in.');
    }

    return uid;
  }

  Stream<List<CampingSpot>> getActiveCampingSpots() {
    return _spots
        .where('isActive', isEqualTo: true)
        .snapshots()
        .map((snapshot) {
      final List<CampingSpot> spots = snapshot.docs
          .map(CampingSpot.fromDocument)
          .toList();

      spots.sort(
            (a, b) => a.name.toLowerCase().compareTo(
          b.name.toLowerCase(),
        ),
      );

      return spots;
    });
  }

  Stream<List<CampingSpot>> getAllCampingSpots() {
    return _spots.snapshots().map((snapshot) {
      final List<CampingSpot> spots = snapshot.docs
          .map(CampingSpot.fromDocument)
          .toList();

      spots.sort((a, b) {
        final DateTime aDate =
            a.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
        final DateTime bDate =
            b.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);

        return bDate.compareTo(aDate);
      });

      return spots;
    });
  }

  Future<CampingSpot?> getCampingSpotById(
      String spotId,
      ) async {
    final DocumentSnapshot<Map<String, dynamic>> document =
    await _spots.doc(spotId).get();

    if (!document.exists) {
      return null;
    }

    return CampingSpot.fromDocument(document);
  }

  Future<String> uploadCampingSpotImage(
      XFile image,
      ) async {
    final String uid = _currentUserId;
    final Uint8List bytes = await image.readAsBytes();

    if (bytes.length > 5 * 1024 * 1024) {
      throw StateError(
        'Camping spot image must be smaller than 5 MB.',
      );
    }

    final String extension = image.name.contains('.')
        ? image.name.split('.').last
        : 'jpg';

    final Reference reference = _storage.ref().child(
      'camping_spot_images/$uid/spot_${DateTime.now().millisecondsSinceEpoch}.$extension',
    );

    final TaskSnapshot snapshot = await reference.putData(
      bytes,
      SettableMetadata(
        contentType: image.mimeType ?? 'image/jpeg',
      ),
    );

    return snapshot.ref.getDownloadURL();
  }

  Future<String> createCampingSpot(
      CampingSpot spot,
      ) async {
    final String uid = _currentUserId;
    final DocumentReference<Map<String, dynamic>> document =
    _spots.doc();

    final Map<String, dynamic> data = spot
        .copyWith(
      id: document.id,
      createdBy: uid,
    )
        .toMap();

    data['createdAt'] = FieldValue.serverTimestamp();
    data['updatedAt'] = FieldValue.serverTimestamp();

    await document.set(data);
    return document.id;
  }

  Future<void> updateCampingSpot(
      CampingSpot spot,
      ) async {
    if (spot.id.trim().isEmpty) {
      throw ArgumentError('Camping spot ID is missing.');
    }

    final Map<String, dynamic> data = spot.toMap();
    data['updatedAt'] = FieldValue.serverTimestamp();

    await _spots.doc(spot.id).update(data);
  }

  Future<void> updateActiveStatus({
    required String spotId,
    required bool isActive,
  }) async {
    await _spots.doc(spotId).update({
      'isActive': isActive,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> deleteCampingSpot(
      String spotId,
      ) async {
    await _spots.doc(spotId).delete();
  }
}
