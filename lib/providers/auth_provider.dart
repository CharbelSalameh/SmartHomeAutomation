// providers/auth_provider.dart (complete corrected file)
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../models/user_model.dart';
import '../services/firestore_service.dart';
import '../services/firebase_auth_service.dart';
import '../services/storage_service.dart';
import '../services/shared_preferences_service.dart';

/// Manages authentication state and logic.
///
/// Handles:
/// - Login (Email/Password & Google)
/// - Sign Up
/// - Logout
/// - Password Management
/// - Account Deletion
/// - Session Restoration
class AuthProvider with ChangeNotifier {
  final FirebaseAuthService _authService;
  final FirestoreService _firestoreService;
  final StorageService _storageService;
  final SharedPreferencesService _sharedPreferencesService;

  AppUser? _currentUser;
  bool _isLoading = false;

  // Corrected constructor
  AuthProvider(
    this._authService,
    this._firestoreService,
    this._storageService,
    this._sharedPreferencesService,
  );

  AppUser? get currentUser => _currentUser;
  bool get isLoading => _isLoading;
  bool get isLoggedIn => _currentUser != null;

  /// Logs in the user with email and password.
  ///
  /// [email]: The user's email.
  /// [password]: The user's password.
  /// [rememberMe]: Whether to persist the session (default is false).
  ///
  /// Returns `true` if login is successful.
  Future<bool> login(String email, String password,
      {bool rememberMe = false}) async {
    _setLoading(true);
    try {
      final user =
          await _authService.signInWithEmailAndPassword(email, password);
      if (user != null) {
        // Use email as document ID
        final userData = await _firestoreService.getUserByEmail(email);
        _currentUser = userData;
        await _sharedPreferencesService.setRememberMePreference(rememberMe);
        notifyListeners();
        return true;
      }
      return false;
    } catch (e) {
      rethrow;
    } finally {
      _setLoading(false);
    }
  }

  /// Initiates Google Sign-In flow.
  ///
  /// Functionality:
  /// 1. Authenticates with Google.
  /// 2. Checks if the user exists in Firestore.
  /// 3. If new, creates a user record in Firestore.
  /// 4. Logs the user in locally.
  ///
  /// Returns `true` if successful.
  Future<bool> signInWithGoogle() async {
    _setLoading(true);
    try {
      final user = await _authService.signInWithGoogle();
      if (user != null) {
        // Check if user exists in Firestore using email
        var userData = await _firestoreService.getUserByEmail(user.email!);

        if (userData == null) {
          // Create new user with email as ID
          userData = AppUser(
            id: user.email!, // Use email as ID
            email: user.email!,
            username: user.email!.split('@').first,
            firstname: user.displayName?.split(' ').first ?? '',
            lastname: user.displayName?.split(' ').last ?? '',
            profilePictureUrl: user.photoURL,
            createdAt: DateTime.now(),
            updatedAt: DateTime.now(),
          );
          await _firestoreService.createUser(userData);
        }

        _currentUser = userData;
        await _sharedPreferencesService.setRememberMePreference(true);
        notifyListeners();
        return true;
      }
      return false;
    } catch (e) {
      rethrow;
    } finally {
      _setLoading(false);
    }
  }

  /// Registers a new user.
  ///
  /// [user]: The user model containing details.
  /// [password]: The password for the account.
  /// [profileImage]: Optional profile picture to upload.
  ///
  /// Returns `true` if registration is successful.
  /// Throws an exception if username exists or registration fails.
  Future<bool> signup(AppUser user, String password,
      {XFile? profileImage}) async {
    _setLoading(true);
    try {
      // Create Firebase Auth user first (so we have authentication for Firestore queries)
      final authUser = await _authService.createUserWithEmailAndPassword(
          user.email, password);

      if (authUser != null) {
        // Now check if username is unique (user is authenticated now)
        final existingUser =
            await _firestoreService.getUserByUsername(user.username);
        if (existingUser != null) {
          // Username exists, delete the auth user we just created
          await _authService.deleteCurrentUser();
          throw Exception('Username already exists');
        }

        // Hash the password
        final passwordHash = FirestoreService.hashPassword(password);

        // Use email as document ID
        final newUser = user.copyWith(id: user.email);
        newUser.passwordHash = passwordHash;

        // Upload profile picture if provided
        if (profileImage != null) {
          final imageUrl = await _storageService.uploadProfilePicture(
              newUser.id, profileImage);
          newUser.profilePictureUrl = imageUrl;
        }

        await _firestoreService.createUser(newUser);
        _currentUser = newUser;
        notifyListeners();
        return true;
      }
      return false;
    } catch (e) {
      rethrow;
    } finally {
      _setLoading(false);
    }
  }

  /// Logs out the current user.
  Future<void> logout() async {
    await _authService.signOut();
    _currentUser = null;
    notifyListeners();
  }

  /// Changes the user's password.
  ///
  /// [currentPassword]: The old password for re-authentication.
  /// [newPassword]: The new password to set.
  Future<void> changePassword(
      String currentPassword, String newPassword) async {
    try {
      await _authService.changePassword(currentPassword, newPassword);
    } catch (e) {
      rethrow;
    }
  }

  /// Deletes the current user's account and all associated data.
  ///
  /// This operation is irreversible.
  Future<void> deleteAccount() async {
    _setLoading(true);
    try {
      if (_currentUser == null) {
        throw Exception('No user logged in');
      }

      final email = _currentUser!.email;

      // 1. Delete Firestore data and Storage
      try {
        await _storageService.deleteProfilePicture(email);
      } catch (e) {
        // Continue event if image doesn't exist or fails to delete
        debugPrint('Failed to delete profile picture: $e');
      }

      await _firestoreService.deleteUser(email);

      // 2. Delete Firebase Auth user
      await _authService.deleteCurrentUser();

      // 3. Clear local state
      _currentUser = null;
      notifyListeners();
    } catch (e) {
      rethrow;
    } finally {
      _setLoading(false);
    }
  }

  /// Restores the user session on app startup.
  ///
  /// Checks `shared_preferences` for "Remember Me" flag.
  /// If set, attempts to re-fetch user data.
  Future<void> restoreSession() async {
    _setLoading(true);
    try {
      // Check remember me preference first
      final rememberMe =
          await _sharedPreferencesService.getRememberMePreference();
      if (!rememberMe) {
        // If not remember me, sign out from Firebase to clear session
        await _authService.signOut();
        _currentUser = null;
        notifyListeners();
        return;
      }

      final user = _authService.currentUser;
      if (user != null && user.email != null) {
        // Use email to restore session
        final userData = await _firestoreService.getUserByEmail(user.email!);
        if (userData != null) {
          _currentUser = userData;
          notifyListeners();
        }
      }
    } catch (e) {
      // Ignore error during restoration
    } finally {
      _setLoading(false);
    }
  }

  Future<void> addAddress(Address newAddress) async {
    if (_currentUser == null) return;

    try {
      final currentAddresses = List<Address>.from(_currentUser!.addresses);
      currentAddresses.add(newAddress);

      final updatedUser = _currentUser!.copyWith(
        addresses: currentAddresses,
        id: _currentUser!.id,
      );

      await _firestoreService.updateUser(updatedUser);
      _currentUser = updatedUser;
      notifyListeners();
    } catch (e) {
      rethrow;
    }
  }

  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }
}
