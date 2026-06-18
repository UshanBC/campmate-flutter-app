import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AdminService {
  AdminService({
    FirebaseFirestore? firestore,
    FirebaseAuth? auth,
  })  : _firestore =
            firestore ?? FirebaseFirestore.instance,
        _auth = auth ?? FirebaseAuth.instance;

  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;

  String get currentUid {
    final String? uid =
        _auth.currentUser?.uid;

    if (uid == null || uid.isEmpty) {
      throw StateError(
        'You must be logged in.',
      );
    }

    return uid;
  }

  // ==================================================
  // GENERAL COLLECTION STREAM
  // ==================================================

  Stream<List<Map<String, dynamic>>>
      collectionStream(
    String collectionName,
  ) {
    return _firestore
        .collection(collectionName)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((document) {
        return <String, dynamic>{
          'id': document.id,
          ...document.data(),
        };
      }).toList();
    });
  }

  // ==================================================
  // USERS
  // ==================================================

  Stream<List<Map<String, dynamic>>>
      getAllUsers() {
    return _firestore
        .collection('users')
        .snapshots()
        .map((snapshot) {
      final List<Map<String, dynamic>> users =
          snapshot.docs.map((document) {
        return <String, dynamic>{
          'id': document.id,
          ...document.data(),
        };
      }).toList();

      users.sort(
        (
          Map<String, dynamic> first,
          Map<String, dynamic> second,
        ) {
          final String firstName =
              _userDisplayName(first)
                  .toLowerCase();

          final String secondName =
              _userDisplayName(second)
                  .toLowerCase();

          return firstName.compareTo(
            secondName,
          );
        },
      );

      return users;
    });
  }

  Future<void> setUserSuspended(
    String userId,
    bool isSuspended,
  ) async {
    if (userId == currentUid &&
        isSuspended) {
      throw StateError(
        'You cannot suspend your own administrator account.',
      );
    }

    final Map<String, dynamic> changes = {
      'isSuspended': isSuspended,
      'statusUpdatedAt':
          FieldValue.serverTimestamp(),
      'statusUpdatedBy': currentUid,
      'updatedAt':
          FieldValue.serverTimestamp(),
    };

    if (isSuspended) {
      changes['suspendedAt'] =
          FieldValue.serverTimestamp();

      changes['suspendedBy'] =
          currentUid;
    } else {
      changes['suspendedAt'] =
          FieldValue.delete();

      changes['suspendedBy'] =
          FieldValue.delete();
    }

    await _firestore
        .collection('users')
        .doc(userId)
        .update(changes);
  }

  // ==================================================
  // GEAR
  // ==================================================

  Stream<List<Map<String, dynamic>>>
      getAllGear() {
    return _firestore
        .collection('gear')
        .snapshots()
        .map((snapshot) {
      final List<Map<String, dynamic>> gear =
          snapshot.docs.map((document) {
        return <String, dynamic>{
          'id': document.id,
          ...document.data(),
        };
      }).toList();

      gear.sort(
        (
          Map<String, dynamic> first,
          Map<String, dynamic> second,
        ) {
          final Timestamp? firstDate =
              first['createdAt'] is Timestamp
                  ? first['createdAt']
                      as Timestamp
                  : null;

          final Timestamp? secondDate =
              second['createdAt'] is Timestamp
                  ? second['createdAt']
                      as Timestamp
                  : null;

          if (firstDate != null &&
              secondDate != null) {
            return secondDate.compareTo(
              firstDate,
            );
          }

          final String firstName =
              (first['name'] ?? '')
                  .toString()
                  .toLowerCase();

          final String secondName =
              (second['name'] ?? '')
                  .toString()
                  .toLowerCase();

          return firstName.compareTo(
            secondName,
          );
        },
      );

      return gear;
    });
  }

  Future<void> deleteGear(
    String gearId,
  ) async {
    if (gearId.trim().isEmpty) {
      throw ArgumentError(
        'Gear ID is missing.',
      );
    }

    await _firestore
        .collection('gear')
        .doc(gearId)
        .delete();
  }

  // ==================================================
  // REVIEWS
  // ==================================================

  Stream<List<Map<String, dynamic>>>
      getAllReviews() {
    return _firestore
        .collection('reviews')
        .snapshots()
        .map((snapshot) {
      final List<Map<String, dynamic>>
          reviews =
          snapshot.docs.map((document) {
        return <String, dynamic>{
          'id': document.id,
          ...document.data(),
        };
      }).toList();

      reviews.sort(
        (
          Map<String, dynamic> first,
          Map<String, dynamic> second,
        ) {
          final Timestamp? firstDate =
              first['createdAt'] is Timestamp
                  ? first['createdAt']
                      as Timestamp
                  : null;

          final Timestamp? secondDate =
              second['createdAt'] is Timestamp
                  ? second['createdAt']
                      as Timestamp
                  : null;

          if (firstDate == null ||
              secondDate == null) {
            return 0;
          }

          return secondDate.compareTo(
            firstDate,
          );
        },
      );

      return reviews;
    });
  }

  Future<void> deleteReview(
    String reviewId,
  ) async {
    if (reviewId.trim().isEmpty) {
      throw ArgumentError(
        'Review ID is missing.',
      );
    }

    await _firestore
        .collection('reviews')
        .doc(reviewId)
        .delete();
  }

  // ==================================================
  // BOOKINGS
  // ==================================================

  Stream<List<Map<String, dynamic>>>
      getAllBookings() {
    return _firestore
        .collection('bookings')
        .snapshots()
        .map((snapshot) {
      final List<Map<String, dynamic>>
          bookings =
          snapshot.docs.map((document) {
        return <String, dynamic>{
          'id': document.id,
          ...document.data(),
        };
      }).toList();

      bookings.sort(
        (
          Map<String, dynamic> first,
          Map<String, dynamic> second,
        ) {
          final Timestamp? firstDate =
              first['createdAt'] is Timestamp
                  ? first['createdAt']
                      as Timestamp
                  : null;

          final Timestamp? secondDate =
              second['createdAt'] is Timestamp
                  ? second['createdAt']
                      as Timestamp
                  : null;

          if (firstDate == null ||
              secondDate == null) {
            return 0;
          }

          return secondDate.compareTo(
            firstDate,
          );
        },
      );

      return bookings;
    });
  }

  Future<void> updateBookingStatus(
    String bookingId,
    String status,
  ) async {
    const List<String> allowedStatuses = [
      'pending',
      'confirmed',
      'rejected',
      'completed',
      'cancelled',
    ];

    if (!allowedStatuses.contains(status)) {
      throw ArgumentError(
        'Invalid booking status.',
      );
    }

    await _firestore
        .collection('bookings')
        .doc(bookingId)
        .update({
      'status': status,
      'updatedAt':
          FieldValue.serverTimestamp(),
    });
  }

  // ==================================================
  // DASHBOARD
  // ==================================================

  Stream<Map<String, int>>
      dashboardCounts() {
    return _firestore
        .collection('users')
        .snapshots()
        .asyncMap((usersSnapshot) async {
      final AggregateQuerySnapshot
          gearSnapshot =
          await _firestore
              .collection('gear')
              .count()
              .get();

      final AggregateQuerySnapshot
          bookingsSnapshot =
          await _firestore
              .collection('bookings')
              .count()
              .get();

      final AggregateQuerySnapshot
          campingSpotsSnapshot =
          await _firestore
              .collection('campingSpots')
              .count()
              .get();

      int renterCount = 0;
      int providerCount = 0;

      for (final document
          in usersSnapshot.docs) {
        final dynamic roles =
            document.data()['roles'];

        if (roles is List) {
          if (roles.contains('renter')) {
            renterCount++;
          }

          if (roles.contains('provider')) {
            providerCount++;
          }
        }
      }

      return <String, int>{
        'users':
            usersSnapshot.docs.length,
        'renters': renterCount,
        'providers': providerCount,
        'gear':
            gearSnapshot.count ?? 0,
        'bookings':
            bookingsSnapshot.count ?? 0,
        'campingSpots':
            campingSpotsSnapshot.count ??
                0,
      };
    });
  }

  // This method supports older dashboard code
  // that may use getDashboardCounts().
  Stream<Map<String, int>>
      getDashboardCounts() {
    return dashboardCounts();
  }

  // ==================================================
  // HELPERS
  // ==================================================

  static String _userDisplayName(
    Map<String, dynamic> user,
  ) {
    final String fullName =
        (user['fullName'] ??
                user['name'] ??
                '')
            .toString()
            .trim();

    if (fullName.isNotEmpty) {
      return fullName;
    }

    final String email =
        (user['email'] ?? '')
            .toString()
            .trim();

    return email.isEmpty
        ? 'Unnamed user'
        : email;
  }
}