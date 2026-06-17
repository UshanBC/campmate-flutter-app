import 'package:cloud_firestore/cloud_firestore.dart';

class GearItem {
  final String id;
  final String providerId;
  final String providerName;
  final String name;
  final String description;
  final String category;
  final double pricePerDay;
  final int quantity;
  final bool isAvailable;
  final String location;
  final String imageUrl;
  final double rating;
  final int reviewCount;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const GearItem({
    required this.id,
    required this.providerId,
    required this.providerName,
    required this.name,
    required this.description,
    required this.category,
    required this.pricePerDay,
    required this.quantity,
    required this.isAvailable,
    required this.location,
    required this.imageUrl,
    required this.rating,
    required this.reviewCount,
    this.createdAt,
    this.updatedAt,
  });

  factory GearItem.empty() {
    return const GearItem(
      id: '',
      providerId: '',
      providerName: '',
      name: '',
      description: '',
      category: 'Other',
      pricePerDay: 0,
      quantity: 1,
      isAvailable: true,
      location: '',
      imageUrl: '',
      rating: 0,
      reviewCount: 0,
    );
  }

  factory GearItem.fromDocument(
    DocumentSnapshot<Map<String, dynamic>> document,
  ) {
    final data = document.data() ?? <String, dynamic>{};

    return GearItem(
      id: document.id,
      providerId: data['providerId']?.toString() ?? '',
      providerName: data['providerName']?.toString() ?? '',
      name: data['name']?.toString() ?? '',
      description: data['description']?.toString() ?? '',
      category: data['category']?.toString() ?? 'Other',
      pricePerDay: _toDouble(data['pricePerDay']),
      quantity: _toInt(data['quantity'], defaultValue: 1),
      isAvailable: data['isAvailable'] as bool? ?? true,
      location: data['location']?.toString() ?? '',
      imageUrl: data['imageUrl']?.toString() ?? '',
      rating: _toDouble(data['rating']),
      reviewCount: _toInt(data['reviewCount']),
      createdAt: _toDateTime(data['createdAt']),
      updatedAt: _toDateTime(data['updatedAt']),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'providerId': providerId,
      'providerName': providerName,
      'name': name.trim(),
      'description': description.trim(),
      'category': category,
      'pricePerDay': pricePerDay,
      'quantity': quantity,
      'isAvailable': isAvailable,
      'location': location.trim(),
      'imageUrl': imageUrl.trim(),
      'rating': rating,
      'reviewCount': reviewCount,
    };
  }

  GearItem copyWith({
    String? id,
    String? providerId,
    String? providerName,
    String? name,
    String? description,
    String? category,
    double? pricePerDay,
    int? quantity,
    bool? isAvailable,
    String? location,
    String? imageUrl,
    double? rating,
    int? reviewCount,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return GearItem(
      id: id ?? this.id,
      providerId: providerId ?? this.providerId,
      providerName: providerName ?? this.providerName,
      name: name ?? this.name,
      description: description ?? this.description,
      category: category ?? this.category,
      pricePerDay: pricePerDay ?? this.pricePerDay,
      quantity: quantity ?? this.quantity,
      isAvailable: isAvailable ?? this.isAvailable,
      location: location ?? this.location,
      imageUrl: imageUrl ?? this.imageUrl,
      rating: rating ?? this.rating,
      reviewCount: reviewCount ?? this.reviewCount,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  static double _toDouble(dynamic value) {
    if (value is num) return value.toDouble();
    return double.tryParse(value?.toString() ?? '') ?? 0;
  }

  static int _toInt(dynamic value, {int defaultValue = 0}) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(value?.toString() ?? '') ?? defaultValue;
  }

  static DateTime? _toDateTime(dynamic value) {
    if (value is Timestamp) return value.toDate();
    if (value is DateTime) return value;
    return null;
  }
}
