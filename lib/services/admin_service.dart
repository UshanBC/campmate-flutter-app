import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AdminService {
  AdminService({FirebaseFirestore? firestore, FirebaseAuth? auth})
    : _firestore = firestore ?? FirebaseFirestore.instance,
      _auth = auth ?? FirebaseAuth.instance;

  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;

  String get currentUid {
    final uid = _auth.currentUser?.uid;
    if (uid == null) throw StateError('You must be logged in.');
    return uid;
  }

  Stream<List<Map<String, dynamic>>> collectionStream(String name) {
    return _firestore
        .collection(name)
        .snapshots()
        .map((s) => s.docs.map((d) => {'id': d.id, ...d.data()}).toList());
  }

  Stream<Map<String, int>> dashboardCounts() {
    return _firestore.collection('users').snapshots().asyncMap((users) async {
      final gear = await _firestore.collection('gear').count().get();
      final bookings = await _firestore.collection('bookings').count().get();
      final spots = await _firestore.collection('campingSpots').count().get();
      int renters = 0;
      int providers = 0;
      for (final d in users.docs) {
        final roles = d.data()['roles'];
        if (roles is List) {
          if (roles.contains('renter')) renters++;
          if (roles.contains('provider')) providers++;
        }
      }
      return {
        'users': users.size,
        'renters': renters,
        'providers': providers,
        'gear': gear.count ?? 0,
        'bookings': bookings.count ?? 0,
        'campingSpots': spots.count ?? 0,
      };
    });
  }

  Future<void> setUserSuspended(String uid, bool value) async {
    if (uid == currentUid && value) {
      throw StateError('You cannot suspend your own admin account.');
    }
    await _firestore.collection('users').doc(uid).update({
      'isSuspended': value,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> deleteGear(String id) =>
      _firestore.collection('gear').doc(id).delete();

  Future<void> deleteReview(String id) =>
      _firestore.collection('reviews').doc(id).delete();

  Future<void> updateBookingStatus(String id, String status) => _firestore
      .collection('bookings')
      .doc(id)
      .update({'status': status, 'updatedAt': FieldValue.serverTimestamp()});
}
