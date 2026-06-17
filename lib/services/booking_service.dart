import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/booking_model.dart';
import '../models/gear_item.dart';

class BookingService {
  BookingService({
    FirebaseFirestore? firestore,
    FirebaseAuth? auth,
  })  : _firestore = firestore ?? FirebaseFirestore.instance,
        _auth = auth ?? FirebaseAuth.instance;

  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;

  CollectionReference<Map<String, dynamic>> get _bookingCollection {
    return _firestore.collection('bookings');
  }

  String get _currentUserId {
    final String? uid = _auth.currentUser?.uid;

    if (uid == null || uid.isEmpty) {
      throw StateError('You must be logged in.');
    }

    return uid;
  }

  Future<String> createBooking({
    required GearItem gearItem,
    required DateTime startDate,
    required DateTime endDate,
    required String renterNote,
  }) async {
    final User? user = _auth.currentUser;

    if (user == null) {
      throw StateError('You must be logged in.');
    }

    if (!gearItem.isAvailable) {
      throw StateError('This gear is currently unavailable.');
    }

    final DateTime normalizedStart = DateTime(
      startDate.year,
      startDate.month,
      startDate.day,
    );

    final DateTime normalizedEnd = DateTime(
      endDate.year,
      endDate.month,
      endDate.day,
    );

    final DateTime today = DateTime(
      DateTime.now().year,
      DateTime.now().month,
      DateTime.now().day,
    );

    if (normalizedStart.isBefore(today)) {
      throw ArgumentError('Start date cannot be in the past.');
    }

    if (normalizedEnd.isBefore(normalizedStart)) {
      throw ArgumentError('End date cannot be before start date.');
    }

    if (gearItem.providerId == user.uid) {
      throw StateError('You cannot book your own gear listing.');
    }

    final bool hasConflict = await hasBookingConflict(
      gearId: gearItem.id,
      startDate: normalizedStart,
      endDate: normalizedEnd,
    );

    if (hasConflict) {
      throw StateError(
        'This gear already has a pending or confirmed booking for the selected dates.',
      );
    }

    final int totalDays =
        normalizedEnd.difference(normalizedStart).inDays + 1;

    final double totalPrice =
        totalDays * gearItem.pricePerDay;

    final String renterName =
    user.displayName?.trim().isNotEmpty == true
        ? user.displayName!.trim()
        : user.email ?? 'CampMate Renter';

    final DocumentReference<Map<String, dynamic>> document =
    _bookingCollection.doc();

    final BookingModel booking = BookingModel(
      id: document.id,
      gearId: gearItem.id,
      gearName: gearItem.name,
      gearImageUrl: gearItem.imageUrl,
      providerId: gearItem.providerId,
      providerName: gearItem.providerName,
      renterId: user.uid,
      renterName: renterName,
      renterEmail: user.email ?? '',
      startDate: normalizedStart,
      endDate: normalizedEnd,
      totalDays: totalDays,
      pricePerDay: gearItem.pricePerDay,
      totalPrice: totalPrice,
      pickupLocation: gearItem.location,
      renterNote: renterNote.trim(),
      status: BookingStatus.pending,
    );

    final Map<String, dynamic> data = booking.toMap();
    data['createdAt'] = FieldValue.serverTimestamp();
    data['updatedAt'] = FieldValue.serverTimestamp();

    await document.set(data);

    return document.id;
  }

  Future<bool> hasBookingConflict({
    required String gearId,
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    final QuerySnapshot<Map<String, dynamic>> snapshot =
    await _bookingCollection
        .where('gearId', isEqualTo: gearId)
        .get();

    for (final QueryDocumentSnapshot<Map<String, dynamic>> document
    in snapshot.docs) {
      final BookingModel booking =
      BookingModel.fromDocument(document);

      final bool blocksDate =
          booking.status == BookingStatus.pending ||
              booking.status == BookingStatus.confirmed;

      if (!blocksDate) {
        continue;
      }

      final bool overlaps =
          !endDate.isBefore(booking.startDate) &&
              !startDate.isAfter(booking.endDate);

      if (overlaps) {
        return true;
      }
    }

    return false;
  }

  Stream<List<BookingModel>> getRenterBookings() {
    final String uid = _currentUserId;

    return _bookingCollection
        .where('renterId', isEqualTo: uid)
        .snapshots()
        .map((snapshot) {
      final List<BookingModel> bookings = snapshot.docs
          .map(BookingModel.fromDocument)
          .toList();

      bookings.sort((a, b) {
        final DateTime aDate =
            a.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
        final DateTime bDate =
            b.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);

        return bDate.compareTo(aDate);
      });

      return bookings;
    });
  }

  Stream<List<BookingModel>> getProviderBookings() {
    final String uid = _currentUserId;

    return _bookingCollection
        .where('providerId', isEqualTo: uid)
        .snapshots()
        .map((snapshot) {
      final List<BookingModel> bookings = snapshot.docs
          .map(BookingModel.fromDocument)
          .toList();

      bookings.sort((a, b) {
        final DateTime aDate =
            a.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
        final DateTime bDate =
            b.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);

        return bDate.compareTo(aDate);
      });

      return bookings;
    });
  }

  Future<void> cancelBooking(String bookingId) async {
    final String uid = _currentUserId;

    final DocumentSnapshot<Map<String, dynamic>> document =
    await _bookingCollection.doc(bookingId).get();

    if (!document.exists) {
      throw StateError('Booking not found.');
    }

    final BookingModel booking =
    BookingModel.fromDocument(document);

    if (booking.renterId != uid) {
      throw StateError('You can only cancel your own booking.');
    }

    if (booking.status != BookingStatus.pending) {
      throw StateError(
        'Only pending bookings can be cancelled.',
      );
    }

    await document.reference.update({
      'status': BookingStatus.cancelled,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> updateBookingStatus({
    required String bookingId,
    required String newStatus,
  }) async {
    if (!BookingStatus.all.contains(newStatus)) {
      throw ArgumentError('Invalid booking status.');
    }

    final String uid = _currentUserId;

    final DocumentSnapshot<Map<String, dynamic>> document =
    await _bookingCollection.doc(bookingId).get();

    if (!document.exists) {
      throw StateError('Booking not found.');
    }

    final BookingModel booking =
    BookingModel.fromDocument(document);

    if (booking.providerId != uid) {
      throw StateError(
        'You can only manage bookings for your own gear.',
      );
    }

    await document.reference.update({
      'status': newStatus,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }
}
