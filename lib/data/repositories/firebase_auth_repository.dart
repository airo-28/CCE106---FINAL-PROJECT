import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart' as fb_auth;
import '../models/app_user.dart';
import 'auth_repository.dart';

/// Firebase Authentication & Firestore implementation of [AuthRepository].
class FirebaseAuthRepository implements AuthRepository {
  final fb_auth.FirebaseAuth _firebaseAuth = fb_auth.FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  @override
  Future<AppUser> login(String email, String password) async {
    final credential = await _firebaseAuth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
    final uid = credential.user!.uid;
    final doc = await _firestore.collection('users').doc(uid).get();

    if (!doc.exists) {
      throw Exception('User profile record not found in Firestore');
    }

    return _mapDocToUser(doc);
  }

  @override
  Future<AppUser> register({
    required String firstName,
    required String lastName,
    required String mobile,
    required String email,
    required String password,
    required Address defaultAddress,
  }) async {
    final credential = await _firebaseAuth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
    final uid = credential.user!.uid;

    final user = AppUser(
      id: uid,
      firstName: firstName,
      lastName: lastName,
      mobile: mobile,
      email: email,
      role: UserRole.customer,
      savedAddresses: [defaultAddress],
    );

    await _firestore.collection('users').doc(uid).set(_mapUserToMap(user));
    return user;
  }

  @override
  Future<void> logout() async {
    await _firebaseAuth.signOut();
  }

  @override
  Future<AppUser?> getCurrentUser() async {
    final current = _firebaseAuth.currentUser;
    if (current == null) return null;
    final doc = await _firestore.collection('users').doc(current.uid).get();
    if (!doc.exists) return null;
    return _mapDocToUser(doc);
  }

  @override
  Future<AppUser> updateUser(AppUser user) async {
    await _firestore
        .collection('users')
        .doc(user.id)
        .update(_mapUserToMap(user));
    return user;
  }

  @override
  Future<AppUser> addAddress(String userId, Address address) async {
    final docRef = _firestore.collection('users').doc(userId);
    final snap = await docRef.get();
    final user = _mapDocToUser(snap);

    final updated = user.copyWith(
      savedAddresses: [...user.savedAddresses, address],
    );
    await docRef.update(_mapUserToMap(updated));
    return updated;
  }

  @override
  Future<AppUser> updateAddress(String userId, Address address) async {
    final docRef = _firestore.collection('users').doc(userId);
    final snap = await docRef.get();
    final user = _mapDocToUser(snap);

    final updated = user.copyWith(
      savedAddresses: user.savedAddresses
          .map((a) => a.id == address.id ? address : a)
          .toList(),
    );
    await docRef.update(_mapUserToMap(updated));
    return updated;
  }

  @override
  Future<AppUser> removeAddress(String userId, String addressId) async {
    final docRef = _firestore.collection('users').doc(userId);
    final snap = await docRef.get();
    final user = _mapDocToUser(snap);

    final updated = user.copyWith(
      savedAddresses:
          user.savedAddresses.where((a) => a.id != addressId).toList(),
    );
    await docRef.update(_mapUserToMap(updated));
    return updated;
  }

  AppUser _mapDocToUser(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data()!;
    final addressesRaw = data['savedAddresses'] as List<dynamic>? ?? [];
    return AppUser(
      id: doc.id,
      firstName: data['firstName'] ?? '',
      lastName: data['lastName'] ?? '',
      mobile: data['mobile'] ?? '',
      email: data['email'] ?? '',
      role: data['role'] == 'admin' ? UserRole.admin : UserRole.customer,
      savedAddresses: addressesRaw
          .map((a) => Address(
                id: a['id'] ?? '',
                province: a['province'] ?? '',
                municipality: a['municipality'] ?? '',
                barangay: a['barangay'] ?? '',
                street: a['street'] ?? '',
                landmark: a['landmark'] ?? '',
              ))
          .toList(),
    );
  }

  Map<String, dynamic> _mapUserToMap(AppUser user) {
    return {
      'firstName': user.firstName,
      'lastName': user.lastName,
      'mobile': user.mobile,
      'email': user.email,
      'role': user.role == UserRole.admin ? 'admin' : 'customer',
      'savedAddresses': user.savedAddresses
          .map((a) => {
                'id': a.id,
                'province': a.province,
                'municipality': a.municipality,
                'barangay': a.barangay,
                'street': a.street,
                'landmark': a.landmark,
              })
          .toList(),
    };
  }
}
