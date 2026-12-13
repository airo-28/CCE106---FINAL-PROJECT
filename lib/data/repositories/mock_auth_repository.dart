import 'dart:async';
import '../models/app_user.dart';
import '../repositories/auth_repository.dart';
import 'package:uuid/uuid.dart';

/// In-memory mock implementation of [AuthRepository] for tests.
class MockAuthRepository implements AuthRepository {
  final Map<String, AppUser> _users = {};
  final Map<String, String> _passwords = {};
  AppUser? _currentUser;

  MockAuthRepository({
    List<AppUser> initialUsers = const [],
    Map<String, String> initialPasswords = const {},
  }) {
    for (final user in initialUsers) {
      _users[user.id] = user;
    }
    _passwords.addAll(initialPasswords);
  }

  /// Exposes all users for the customers repository.
  Map<String, AppUser> get allUsers => _users;

  @override
  Future<AppUser> login(String email, String password) async {
    await Future.delayed(const Duration(milliseconds: 300));

    final user = _users.values.where((u) => u.email == email).firstOrNull;
    if (user == null) {
      throw Exception('No account found with this email');
    }
    if (_passwords[email] != password) {
      throw Exception('Incorrect password');
    }
    _currentUser = user;
    return user;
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
    await Future.delayed(const Duration(milliseconds: 300));

    if (_users.values.any((u) => u.email == email)) {
      throw Exception('An account with this email already exists');
    }

    final user = AppUser(
      id: const Uuid().v4(),
      firstName: firstName,
      lastName: lastName,
      mobile: mobile,
      email: email,
      role: UserRole.customer,
      savedAddresses: [defaultAddress],
    );
    _users[user.id] = user;
    _passwords[email] = password;
    _currentUser = user;
    return user;
  }

  @override
  Future<void> logout() async {
    _currentUser = null;
  }

  @override
  Future<AppUser?> getCurrentUser() async => _currentUser;

  @override
  Future<AppUser> updateUser(AppUser user) async {
    _users[user.id] = user;
    if (_currentUser?.id == user.id) _currentUser = user;
    return user;
  }

  @override
  Future<AppUser> addAddress(String userId, Address address) async {
    final user = _users[userId]!;
    final updated = user.copyWith(
      savedAddresses: [...user.savedAddresses, address],
    );
    _users[userId] = updated;
    if (_currentUser?.id == userId) _currentUser = updated;
    return updated;
  }

  @override
  Future<AppUser> updateAddress(String userId, Address address) async {
    final user = _users[userId]!;
    final addrs = user.savedAddresses.map((a) {
      return a.id == address.id ? address : a;
    }).toList();
    final updated = user.copyWith(savedAddresses: addrs);
    _users[userId] = updated;
    if (_currentUser?.id == userId) _currentUser = updated;
    return updated;
  }

  @override
  Future<AppUser> removeAddress(String userId, String addressId) async {
    final user = _users[userId]!;
    final addrs =
        user.savedAddresses.where((a) => a.id != addressId).toList();
    final updated = user.copyWith(savedAddresses: addrs);
    _users[userId] = updated;
    if (_currentUser?.id == userId) _currentUser = updated;
    return updated;
  }
}
