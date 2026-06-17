import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/gear_item.dart';

class GearService {
  GearService({FirebaseFirestore? firestore, FirebaseAuth? auth})
    : _firestore = firestore ?? FirebaseFirestore.instance,
      _auth = auth ?? FirebaseAuth.instance;

  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;

  CollectionReference<Map<String, dynamic>> get _gearCollection =>
      _firestore.collection('gear');

  String get _currentUserId {
    final uid = _auth.currentUser?.uid;
    if (uid == null || uid.isEmpty) {
      throw StateError('You must be logged in to perform this action.');
    }
    return uid;
  }

  Stream<List<GearItem>> getAvailableGear() {
    return _gearCollection
        .where('isAvailable', isEqualTo: true)
        .snapshots()
        .map((snapshot) {
          final items = snapshot.docs.map(GearItem.fromDocument).toList();
          items.sort((a, b) {
            final aDate = a.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
            final bDate = b.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
            return bDate.compareTo(aDate);
          });
          return items;
        });
  }

  Stream<List<GearItem>> getProviderGear() {
    return getGearByProvider(_currentUserId);
  }

  Stream<List<GearItem>> getGearByProvider(String providerId) {
    return _gearCollection
        .where('providerId', isEqualTo: providerId)
        .snapshots()
        .map((snapshot) {
          final items = snapshot.docs.map(GearItem.fromDocument).toList();
          items.sort((a, b) {
            final aDate = a.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
            final bDate = b.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
            return bDate.compareTo(aDate);
          });
          return items;
        });
  }

  Stream<GearItem?> watchGearById(String gearId) {
    return _gearCollection.doc(gearId).snapshots().map((document) {
      if (!document.exists) return null;
      return GearItem.fromDocument(document);
    });
  }

  Future<GearItem?> getGearById(String gearId) async {
    final document = await _gearCollection.doc(gearId).get();
    if (!document.exists) return null;
    return GearItem.fromDocument(document);
  }

  Future<String> addGear(GearItem item) async {
    final currentUid = _currentUserId;
    _validate(item);

    final newDocument = _gearCollection.doc();
    final data = item
        .copyWith(id: newDocument.id, providerId: currentUid)
        .toMap();

    data['createdAt'] = FieldValue.serverTimestamp();
    data['updatedAt'] = FieldValue.serverTimestamp();

    await newDocument.set(data);
    return newDocument.id;
  }

  Future<void> updateGear(GearItem item) async {
    final currentUid = _currentUserId;
    if (item.id.isEmpty) throw ArgumentError('Gear ID is missing.');
    _validate(item);

    final currentDocument = await _gearCollection.doc(item.id).get();
    if (!currentDocument.exists) {
      throw StateError('The selected gear item does not exist.');
    }

    final ownerId = currentDocument.data()?['providerId']?.toString() ?? '';
    if (ownerId != currentUid) {
      throw StateError('You can only update your own gear listings.');
    }

    final data = item.copyWith(providerId: currentUid).toMap();
    data['updatedAt'] = FieldValue.serverTimestamp();
    await _gearCollection.doc(item.id).update(data);
  }

  Future<void> updateAvailability({
    required String gearId,
    required bool isAvailable,
  }) async {
    await _checkOwnership(gearId);
    await _gearCollection.doc(gearId).update({
      'isAvailable': isAvailable,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> deleteGear(String gearId) async {
    await _checkOwnership(gearId);
    await _gearCollection.doc(gearId).delete();
  }

  Stream<List<GearItem>> searchAvailableGear({
    String searchText = '',
    String category = 'All',
  }) {
    return getAvailableGear().map((items) {
      final search = searchText.trim().toLowerCase();
      return items.where((item) {
        final matchesCategory = category == 'All' || item.category == category;
        final matchesSearch =
            search.isEmpty ||
            item.name.toLowerCase().contains(search) ||
            item.description.toLowerCase().contains(search) ||
            item.location.toLowerCase().contains(search) ||
            item.providerName.toLowerCase().contains(search);
        return matchesCategory && matchesSearch;
      }).toList();
    });
  }

  Future<void> _checkOwnership(String gearId) async {
    final currentUid = _currentUserId;
    final document = await _gearCollection.doc(gearId).get();
    if (!document.exists) {
      throw StateError('The selected gear item does not exist.');
    }
    final ownerId = document.data()?['providerId']?.toString() ?? '';
    if (ownerId != currentUid) {
      throw StateError('You can only manage your own gear listings.');
    }
  }

  void _validate(GearItem item) {
    if (item.name.trim().isEmpty) {
      throw ArgumentError('Gear name is required.');
    }
    if (item.pricePerDay <= 0) {
      throw ArgumentError('Price per day must be greater than zero.');
    }
    if (item.quantity < 1) {
      throw ArgumentError('Quantity must be at least 1.');
    }
  }
}
