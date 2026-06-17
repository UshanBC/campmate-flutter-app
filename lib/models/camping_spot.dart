import 'package:cloud_firestore/cloud_firestore.dart';

class CampingSpot {
  final String id;
  final String name;
  final String description;
  final String location;
  final String address;
  final String imageUrl;
  final String contactNumber;
  final double entryFee;
  final List<String> facilities;
  final double latitude;
  final double longitude;
  final bool isActive;
  final double rating;
  final int reviewCount;
  final String createdBy;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const CampingSpot({
    required this.id,
    required this.name,
    required this.description,
    required this.location,
    required this.address,
    required this.imageUrl,
    required this.contactNumber,
    required this.entryFee,
    required this.facilities,
    required this.latitude,
    required this.longitude,
    required this.isActive,
    required this.rating,
    required this.reviewCount,
    required this.createdBy,
    this.createdAt,
    this.updatedAt,
  });

  factory CampingSpot.fromDocument(
      DocumentSnapshot<Map<String, dynamic>> document,
      ) {
    final Map<String, dynamic> data =
        document.data() ?? <String, dynamic>{};

    return CampingSpot(
      id: document.id,
      name: data['name']?.toString() ?? '',
      description: data['description']?.toString() ?? '',
      location: data['location']?.toString() ?? '',
      address: data['address']?.toString() ?? '',
      imageUrl: data['imageUrl']?.toString() ?? '',
      contactNumber: data['contactNumber']?.toString() ?? '',
      entryFee: _toDouble(data['entryFee']),
      facilities: data['facilities'] is List
          ? (data['facilities'] as List)
          .map((item) => item.toString())
          .toList()
          : <String>[],
      latitude: _toDouble(data['latitude']),
      longitude: _toDouble(data['longitude']),
      isActive: data['isActive'] is bool
          ? data['isActive'] as bool
          : true,
      rating: _toDouble(data['rating']),
      reviewCount: _toInt(data['reviewCount']),
      createdBy: data['createdBy']?.toString() ?? '',
      createdAt: _toDateTime(data['createdAt']),
      updatedAt: _toDateTime(data['updatedAt']),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name.trim(),
      'description': description.trim(),
      'location': location.trim(),
      'address': address.trim(),
      'imageUrl': imageUrl.trim(),
      'contactNumber': contactNumber.trim(),
      'entryFee': entryFee,
      'facilities': facilities,
      'latitude': latitude,
      'longitude': longitude,
      'isActive': isActive,
      'rating': rating,
      'reviewCount': reviewCount,
      'createdBy': createdBy,
    };
  }

  CampingSpot copyWith({
    String? id,
    String? name,
    String? description,
    String? location,
    String? address,
    String? imageUrl,
    String? contactNumber,
    double? entryFee,
    List<String>? facilities,
    double? latitude,
    double? longitude,
    bool? isActive,
    double? rating,
    int? reviewCount,
    String? createdBy,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return CampingSpot(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      location: location ?? this.location,
      address: address ?? this.address,
      imageUrl: imageUrl ?? this.imageUrl,
      contactNumber: contactNumber ?? this.contactNumber,
      entryFee: entryFee ?? this.entryFee,
      facilities: facilities ?? this.facilities,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      isActive: isActive ?? this.isActive,
      rating: rating ?? this.rating,
      reviewCount: reviewCount ?? this.reviewCount,
      createdBy: createdBy ?? this.createdBy,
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

  static int _toInt(dynamic value) {
    if (value is int) {
      return value;
    }

    if (value is num) {
      return value.toInt();
    }

    return int.tryParse(value?.toString() ?? '') ?? 0;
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
