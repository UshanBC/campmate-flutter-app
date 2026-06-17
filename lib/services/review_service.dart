import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/booking_model.dart';
import '../models/review_model.dart';

class ReviewService {
  ReviewService({
    FirebaseFirestore? firestore,
    FirebaseAuth? auth,
  })  : _firestore = firestore ?? FirebaseFirestore.instance,
        _auth = auth ?? FirebaseAuth.instance;

  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;

  CollectionReference<Map<String, dynamic>> get _reviews {
    return _firestore.collection('reviews');
  }

  String get _currentUserId {
    final String? uid = _auth.currentUser?.uid;

    if (uid == null || uid.isEmpty) {
      throw StateError('You must be logged in.');
    }

    return uid;
  }

  Future<bool> hasReviewedBooking(String bookingId) async {
    final String uid = _currentUserId;

    final QuerySnapshot<Map<String, dynamic>> snapshot =
    await _reviews
        .where('bookingId', isEqualTo: bookingId)
        .where('renterId', isEqualTo: uid)
        .limit(1)
        .get();

    return snapshot.docs.isNotEmpty;
  }

  Future<void> addReview({
    required BookingModel booking,
    required double rating,
    required String comment,
  }) async {
    final User? user = _auth.currentUser;

    if (user == null) {
      throw StateError('You must be logged in.');
    }

    if (booking.renterId != user.uid) {
      throw StateError('You can only review your own booking.');
    }

    if (booking.status != BookingStatus.completed) {
      throw StateError(
        'Only completed bookings can be reviewed.',
      );
    }

    if (rating < 1 || rating > 5) {
      throw ArgumentError('Rating must be between 1 and 5.');
    }

    if (await hasReviewedBooking(booking.id)) {
      throw StateError('You already reviewed this booking.');
    }

    final DocumentReference<Map<String, dynamic>> document =
    _reviews.doc();

    final ReviewModel review = ReviewModel(
      id: document.id,
      bookingId: booking.id,
      gearId: booking.gearId,
      providerId: booking.providerId,
      renterId: user.uid,
      renterName: booking.renterName.trim().isEmpty
          ? user.displayName ?? 'CampMate Renter'
          : booking.renterName,
      rating: rating,
      comment: comment.trim(),
    );

    final Map<String, dynamic> data = review.toMap();
    data['createdAt'] = FieldValue.serverTimestamp();

    await document.set(data);
  }

  Stream<List<ReviewModel>> getGearReviews(String gearId) {
    return _reviews
        .where('gearId', isEqualTo: gearId)
        .snapshots()
        .map((snapshot) {
      final List<ReviewModel> reviews = snapshot.docs
          .map(ReviewModel.fromDocument)
          .toList();

      reviews.sort((a, b) {
        final DateTime aDate =
            a.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
        final DateTime bDate =
            b.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);

        return bDate.compareTo(aDate);
      });

      return reviews;
    });
  }

  Stream<List<ReviewModel>> getProviderReviews(
      String providerId,
      ) {
    return _reviews
        .where('providerId', isEqualTo: providerId)
        .snapshots()
        .map((snapshot) {
      final List<ReviewModel> reviews = snapshot.docs
          .map(ReviewModel.fromDocument)
          .toList();

      reviews.sort((a, b) {
        final DateTime aDate =
            a.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
        final DateTime bDate =
            b.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);

        return bDate.compareTo(aDate);
      });

      return reviews;
    });
  }
}
