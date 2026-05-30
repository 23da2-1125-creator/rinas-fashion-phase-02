import 'package:cloud_firestore/cloud_firestore.dart';

class AppUser {
  final String uid;
  final String name;
  final String email;
  final String? phone;
  final String? address;
  final String? profileImage;
  final Timestamp createdAt;
  final Timestamp? updatedAt;

  AppUser({
    required this.uid,
    required this.name,
    required this.email,
    this.phone,
    this.address,
    this.profileImage,
    required this.createdAt,
    this.updatedAt,
  });

  factory AppUser.fromMap(Map<String, dynamic> map) => AppUser(
        uid: map['uid'] as String,
        name: map['name'] as String? ?? '',
        email: map['email'] as String? ?? '',
        phone: map['phone'] as String?,
        address: map['address'] as String?,
        profileImage: _isValidProfileImageUrl(
          map['profileImageUrl'] as String?,
        )
            ? map['profileImageUrl'] as String?
            : '',
        createdAt: map['createdAt'] as Timestamp? ?? Timestamp.now(),
        updatedAt: map['updatedAt'] as Timestamp?,
      );

  Map<String, dynamic> toMap() => {
        'uid': uid,
        'name': name,
        'email': email,
        'phone': phone,
        'address': address,
        'profileImageUrl': _isValidProfileImageUrl(profileImage)
            ? profileImage
            : '',
        'createdAt': createdAt,
        'updatedAt': updatedAt,
      };

  static bool _isValidProfileImageUrl(String? url) {
    final value = url?.trim();
    return value != null &&
        value.isNotEmpty &&
        value.startsWith('https://firebasestorage.googleapis.com/');
  }
}
