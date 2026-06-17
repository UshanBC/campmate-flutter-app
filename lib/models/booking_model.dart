import 'package:cloud_firestore/cloud_firestore.dart';

class BookingModel {
  final String id;
  final String gearId;
  final String gearName;
  final String gearImageUrl;
  final String providerId;
  final String providerName;
  final String renterId;
  final String renterName;
  final String renterEmail;
  final DateTime startDate;
  final DateTime endDate;
  final int totalDays;
  final double pricePerDay;
  final double totalPrice;
  final String pickupLocation;
  final String renterNote;
  final String status;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const BookingModel({
    required this.id,
    required this.gearId,
    required this.gearName,
    required this.gearImageUrl,
    required this.providerId,
    required this.providerName,
    required this.renterId,
    required this.renterName,
    required this.renterEmail,
    required this.startDate,
    required this.endDate,
    required this.totalDays,
    required this.pricePerDay,
    required this.totalPrice,
    required this.pickupLocation,
    required this.renterNote,
    required this.status,
    this.createdAt,
    this.updatedAt,
  });

  factory BookingModel.fromDocument(
      DocumentSnapshot<Map<String, dynamic>> document,
      ) {
    final Map<String, dynamic> data =
        document.data() ?? <String, dynamic>{};

    return BookingModel(
      id: document.id,
      gearId: data['gearId']?.toString() ?? '',
      gearName: data['gearName']?.toString() ?? '',
      gearImageUrl: data['gearImageUrl']?.toString() ?? '',
      providerId: data['providerId']?.toString() ?? '',
      providerName: data['providerName']?.toString() ?? '',
      renterId: data['renterId']?.toString() ?? '',
      renterName: data['renterName']?.toString() ?? '',
      renterEmail: data['renterEmail']?.toString() ?? '',
      startDate: _toDateTime(data['startDate']) ?? DateTime.now(),
      endDate: _toDateTime(data['endDate']) ?? DateTime.now(),
      totalDays: _toInt(data['totalDays'], defaultValue: 1),
      pricePerDay: _toDouble(data['pricePerDay']),
      totalPrice: _toDouble(data['totalPrice']),
      pickupLocation: data['pickupLocation']?.toString() ?? '',
      renterNote: data['renterNote']?.toString() ?? '',
      status: data['status']?.toString() ?? 'pending',
      createdAt: _toDateTime(data['createdAt']),
      updatedAt: _toDateTime(data['updatedAt']),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'gearId': gearId,
      'gearName': gearName.trim(),
      'gearImageUrl': gearImageUrl.trim(),
      'providerId': providerId,
      'providerName': providerName.trim(),
      'renterId': renterId,
      'renterName': renterName.trim(),
      'renterEmail': renterEmail.trim(),
      'startDate': Timestamp.fromDate(startDate),
      'endDate': Timestamp.fromDate(endDate),
      'totalDays': totalDays,
      'pricePerDay': pricePerDay,
      'totalPrice': totalPrice,
      'pickupLocation': pickupLocation.trim(),
      'renterNote': renterNote.trim(),
      'status': status,
    };
  }

  BookingModel copyWith({
    String? id,
    String? gearId,
    String? gearName,
    String? gearImageUrl,
    String? providerId,
    String? providerName,
    String? renterId,
    String? renterName,
    String? renterEmail,
    DateTime? startDate,
    DateTime? endDate,
    int? totalDays,
    double? pricePerDay,
    double? totalPrice,
    String? pickupLocation,
    String? renterNote,
    String? status,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return BookingModel(
      id: id ?? this.id,
      gearId: gearId ?? this.gearId,
      gearName: gearName ?? this.gearName,
      gearImageUrl: gearImageUrl ?? this.gearImageUrl,
      providerId: providerId ?? this.providerId,
      providerName: providerName ?? this.providerName,
      renterId: renterId ?? this.renterId,
      renterName: renterName ?? this.renterName,
      renterEmail: renterEmail ?? this.renterEmail,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      totalDays: totalDays ?? this.totalDays,
      pricePerDay: pricePerDay ?? this.pricePerDay,
      totalPrice: totalPrice ?? this.totalPrice,
      pickupLocation: pickupLocation ?? this.pickupLocation,
      renterNote: renterNote ?? this.renterNote,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  static double _toDouble(dynamic value) {
    if (value is num) {
      return value.toDouble();
    }

    return double.tryParse(value?.toString() ?? '') ?? 0;
  }

  static int _toInt(
      dynamic value, {
        int defaultValue = 0,
      }) {
    if (value is int) {
      return value;
    }

    if (value is num) {
      return value.toInt();
    }

    return int.tryParse(value?.toString() ?? '') ?? defaultValue;
  }

  static DateTime? _toDateTime(dynamic value) {
    if (value is Timestamp) {
      return value.toDate();
    }

    if (value is DateTime) {
      return value;
    }

    return null;
  }
}

class BookingStatus {
  BookingStatus._();

  static const String pending = 'pending';
  static const String confirmed = 'confirmed';
  static const String rejected = 'rejected';
  static const String completed = 'completed';
  static const String cancelled = 'cancelled';

  static const List<String> all = [
    pending,
    confirmed,
    rejected,
    completed,
    cancelled,
  ];
}
