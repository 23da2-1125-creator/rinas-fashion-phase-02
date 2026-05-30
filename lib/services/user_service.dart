import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/user_model.dart';

class UserService {
  UserService._();
  static final UserService instance = UserService._();

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  User? get currentUser => _auth.currentUser;

  DocumentReference<Map<String, dynamic>> _userDoc(String uid) =>
      _db.collection('users').doc(uid);

  CollectionReference<Map<String, dynamic>> addressesRef(String uid) =>
      _userDoc(uid).collection('addresses');

  CollectionReference<Map<String, dynamic>> ordersRef(String uid) =>
      _userDoc(uid).collection('orders');

  Future<void> ensureUserDocument() async {
    final user = currentUser;
    if (user == null) return;

    final doc = await _userDoc(user.uid).get();
    if (doc.exists) return;

    await _userDoc(user.uid).set({
      'uid': user.uid,
      'name': user.displayName ?? 'Rinas Fashion Customer',
      'email': user.email ?? '',
      'phone': user.phoneNumber ?? '',
      'profileImageUrl': '',
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Stream<AppUser?> streamCurrentUser() {
    final user = currentUser;
    if (user == null) return Stream.value(null);
    ensureUserDocument();
    return _userDoc(user.uid).snapshots().map((doc) {
      if (!doc.exists || doc.data() == null) return null;
      return AppUser.fromMap(doc.data()!);
    });
  }

  Future<void> updateProfile({
    required String name,
    required String phone,
  }) async {
    final user = currentUser;
    if (user == null) throw Exception('Please login again.');

    await _userDoc(user.uid).set({
      'uid': user.uid,
      'name': name.trim(),
      'email': user.email ?? '',
      'phone': phone.trim(),
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  Stream<QuerySnapshot<Map<String, dynamic>>> streamAddresses() {
    final user = currentUser;
    if (user == null) return const Stream.empty();
    // ignore: avoid_print
    print('UID: ${user.uid}');
    return addressesRef(user.uid)
        .orderBy('createdAt', descending: true)
        .snapshots();
  }

  Future<void> saveAddress({
    String? id,
    required String fullName,
    required String phone,
    required String addressLine,
    String addressLine2 = '',
    required String city,
    required String district,
    String province = '',
    required String postalCode,
    String country = 'Sri Lanka',
    bool isDefault = true,
  }) async {
    final user = currentUser;
    if (user == null) throw Exception('Please login again.');
    // ignore: avoid_print
    print('UID: ${user.uid}');
    // ignore: avoid_print
    print('Saving address to users/${user.uid}/addresses');

    final doc = id == null || id.isEmpty
        ? addressesRef(user.uid).doc()
        : addressesRef(user.uid).doc(id);

    final snapshot = await doc.get();
    final batch = _db.batch();

    if (isDefault) {
      final existing = await addressesRef(user.uid).get();
      for (final address in existing.docs) {
        if (address.id != doc.id) {
          batch.set(
              address.reference,
              {
                'isDefault': false,
                'updatedAt': FieldValue.serverTimestamp(),
              },
              SetOptions(merge: true));
        }
      }
    }

    batch.set(
        doc,
        {
          'id': doc.id,
          'fullName': fullName.trim(),
          'phone': phone.trim(),
          'addressLine': addressLine.trim(),
          'addressLine1': addressLine.trim(),
          'addressLine2': addressLine2.trim(),
          'city': city.trim(),
          'district': district.trim(),
          'province': province.trim(),
          'postalCode': postalCode.trim(),
          'country': country.trim().isEmpty ? 'Sri Lanka' : country.trim(),
          'isDefault': isDefault,
          if (!snapshot.exists) 'createdAt': FieldValue.serverTimestamp(),
          'updatedAt': FieldValue.serverTimestamp(),
        },
        SetOptions(merge: true));

    await batch.commit();
  }

  Future<void> deleteAddress(String id) async {
    final user = currentUser;
    if (user == null) throw Exception('Please login again.');
    await addressesRef(user.uid).doc(id).delete();
  }

  Stream<int> streamAddressCount() {
    final user = currentUser;
    if (user == null) return Stream.value(0);
    return addressesRef(user.uid).snapshots().map((snap) => snap.size);
  }

  Stream<int> streamOrderCount() {
    final user = currentUser;
    if (user == null) return Stream.value(0);
    return ordersRef(user.uid).snapshots().map((snap) => snap.size);
  }
}
