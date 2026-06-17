import 'package:cloud_firestore/cloud_firestore.dart';

class ReviewModel {
  final String id;
  final String bookingId;
  final String gearId;
  final String providerId;
  final String renterId;
  final String renterName;
  final double rating;
  final String comment;
  final DateTime? createdAt;

  const ReviewModel({
    required this.id,
    required this.bookingId,
    required this.gearId,
    required this.providerId,
    required this.renterId,
    required this.renterName,
    required this.rating,
    required this.comment,
    this.createdAt,
  });

  factory ReviewModel.fromDocument(
      DocumentSnapshot<Map<String, dynamic>> document,
      ) {
    final Map<String, dynamic> data =
        document.data() ?? <String, dynamic>{};

    final dynamic created = data['createdAt'];

    return ReviewModel(
      id: document.id,
      bookingId: data['bookingId']?.toString() ?? '',
      gearId: data['gearId']?.toString() ?? '',
      providerId: data['providerId']?.toString() ?? '',
      renterId: data['renterId']?.toString() ?? '',
      renterName: data['renterName']?.toString() ?? '',
      rating: data['rating'] is num
          ? (data['rating'] as num).toDouble()
          : double.tryParse(data['rating']?.toString() ?? '') ?? 0,
      comment: data['comment']?.toString() ?? '',
      createdAt: created is Timestamp ? created.toDate() : null,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'bookingId': bookingId,
      'gearId': gearId,
      'providerId': providerId,
      'renterId': renterId,
      'renterName': renterName.trim(),
      'rating': rating,
      'comment': comment.trim(),
    };
  }
}
