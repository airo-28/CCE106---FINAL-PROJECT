// ignore_for_file: prefer_initializing_formals
import 'package:flutter/foundation.dart';
import '../data/models/app_user.dart';
import '../data/repositories/auth_repository.dart';
import '../data/services/permissions.dart';

class AuthProvider extends ChangeNotifier {
  final AuthRepository _authRepository;

  AppUser? _currentUser;
  bool _isLoading = false;
  String? _errorMessage;

  AuthProvider({required AuthRepository authRepository})
      : _authRepository = authRepository {
    _init();
  }

  AppUser? get currentUser => _currentUser;
  bool get isAuthenticated => _currentUser != null;
  UserRole get role => _currentUser?.role ?? UserRole.customer;
  bool get isAdmin => role == UserRole.admin;
  bool get isCashier => role == UserRole.cashier;
  bool get isStaff => Permissions.canAccessAdminShell(role);
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> _init() async {
    _currentUser = await _authRepository.getCurrentUser();
    notifyListeners();
  }

  Future<bool> login(String email, String password) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _currentUser = await _authRepository.login(email.trim(), password);
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> register({
    required String firstName,
    required String lastName,
    required String mobile,
    required String email,
    required String password,
    required Address defaultAddress,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _currentUser = await _authRepository.register(
        firstName: firstName.trim(),
        lastName: lastName.trim(),
        mobile: mobile.trim(),
        email: email.trim(),
        password: password,
        defaultAddress: defaultAddress,
      );
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> logout() async {
    await _authRepository.logout();
    _currentUser = null;
    _errorMessage = null;
    notifyListeners();
  }

  Future<void> addAddress(Address address) async {
    if (_currentUser == null) return;
    _currentUser = await _authRepository.addAddress(_currentUser!.id, address);
    notifyListeners();
  }

  Future<void> updateAddress(Address address) async {
    if (_currentUser == null) return;
    _currentUser = await _authRepository.updateAddress(_currentUser!.id, address);
    notifyListeners();
  }

  Future<void> removeAddress(String addressId) async {
    if (_currentUser == null) return;
    _currentUser = await _authRepository.removeAddress(_currentUser!.id, addressId);
    notifyListeners();
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
