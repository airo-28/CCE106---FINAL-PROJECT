import '../models/app_user.dart';

/// Abstract interface for authentication operations.
abstract class AuthRepository {
  /// Attempts login with email and password. Returns the user on success.
  Future<AppUser> login(String email, String password);

  /// Registers a new customer account.
  Future<AppUser> register({
    required String firstName,
    required String lastName,
    required String mobile,
    required String email,
    required String password,
    required Address defaultAddress,
  });

  /// Signs out the current user.
  Future<void> logout();

  /// Returns the currently logged-in user, or null.
  Future<AppUser?> getCurrentUser();

  /// Updates user profile.
  Future<AppUser> updateUser(AppUser user);

  /// Adds an address to the user's saved addresses.
  Future<AppUser> addAddress(String userId, Address address);

  /// Updates an existing address.
  Future<AppUser> updateAddress(String userId, Address address);

  /// Removes an address from saved addresses.
  Future<AppUser> removeAddress(String userId, String addressId);
}
