import 'package:cloud_firestore/cloud_firestore.dart';

class UserProfile {
  final String uid;
  final String fullName;
  final String email;
  final String phone;
  final String address;
  final String profileImageUrl;
  final List<String> roles;
  final String activeRole;
  final String businessName;
  final String businessDescription;
  final String businessLocation;
  final double businessLatitude;
  final double businessLongitude;

  const UserProfile({
    required this.uid,
    required this.fullName,
    required this.email,
    required this.phone,
    required this.address,
    required this.profileImageUrl,
    required this.roles,
    required this.activeRole,
    required this.businessName,
    required this.businessDescription,
    required this.businessLocation,
    required this.businessLatitude,
    required this.businessLongitude,
  });

  bool get hasBusinessCoordinates {
    return businessLatitude >= -90 &&
        businessLatitude <= 90 &&
        businessLongitude >= -180 &&
        businessLongitude <= 180 &&
        !(businessLatitude == 0 && businessLongitude == 0);
  }

  factory UserProfile.empty(String uid) {
    return UserProfile(
      uid: uid,
      fullName: '',
      email: '',
      phone: '',
      address: '',
      profileImageUrl: '',
      roles: const [],
      activeRole: '',
      businessName: '',
      businessDescription: '',
      businessLocation: '',
      businessLatitude: 0,
      businessLongitude: 0,
    );
  }

  factory UserProfile.fromDocument(
    DocumentSnapshot<Map<String, dynamic>> document,
  ) {
    final Map<String, dynamic> data =
        document.data() ?? <String, dynamic>{};

    final dynamic roleData = data['roles'];

    return UserProfile(
      uid: document.id,
      fullName: data['fullName']?.toString() ??
          data['name']?.toString() ??
          '',
      email: data['email']?.toString() ?? '',
      phone: data['phone']?.toString() ?? '',
      address: data['address']?.toString() ?? '',
      profileImageUrl:
          data['profileImageUrl']?.toString() ?? '',
      roles: roleData is List
          ? roleData.map((item) => item.toString()).toList()
          : <String>[],
      activeRole: data['activeRole']?.toString() ?? '',
      businessName:
          data['businessName']?.toString() ?? '',
      businessDescription:
          data['businessDescription']?.toString() ?? '',
      businessLocation:
          data['businessLocation']?.toString() ?? '',
      businessLatitude:
          _toDouble(data['businessLatitude']),
      businessLongitude:
          _toDouble(data['businessLongitude']),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'fullName': fullName.trim(),
      'email': email.trim(),
      'phone': phone.trim(),
      'address': address.trim(),
      'profileImageUrl': profileImageUrl.trim(),
      'roles': roles,
      'activeRole': activeRole,
      'businessName': businessName.trim(),
      'businessDescription': businessDescription.trim(),
      'businessLocation': businessLocation.trim(),
      'businessLatitude': businessLatitude,
      'businessLongitude': businessLongitude,
    };
  }

  UserProfile copyWith({
    String? fullName,
    String? email,
    String? phone,
    String? address,
    String? profileImageUrl,
    List<String>? roles,
    String? activeRole,
    String? businessName,
    String? businessDescription,
    String? businessLocation,
    double? businessLatitude,
    double? businessLongitude,
  }) {
    return UserProfile(
      uid: uid,
      fullName: fullName ?? this.fullName,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      address: address ?? this.address,
      profileImageUrl:
          profileImageUrl ?? this.profileImageUrl,
      roles: roles ?? this.roles,
      activeRole: activeRole ?? this.activeRole,
      businessName: businessName ?? this.businessName,
      businessDescription:
          businessDescription ?? this.businessDescription,
      businessLocation:
          businessLocation ?? this.businessLocation,
      businessLatitude:
          businessLatitude ?? this.businessLatitude,
      businessLongitude:
          businessLongitude ?? this.businessLongitude,
    );
  }

  static double _toDouble(dynamic value) {
    if (value is num) {
      return value.toDouble();
    }

    return double.tryParse(value?.toString() ?? '') ?? 0;
  }
}
