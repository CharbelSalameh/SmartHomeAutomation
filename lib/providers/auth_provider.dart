// providers/auth_provider.dart (complete corrected file)
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../models/user_model.dart';
import '../services/firestore_service.dart';
import '../services/firebase_auth_service.dart';
import '../services/storage_service.dart';
import '../services/shared_preferences_service.dart';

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

  Future<void> logout() async {
    await _authService.signOut();
    _currentUser = null;
    notifyListeners();
  }

  Future<void> changePassword(
      String currentPassword, String newPassword) async {
    try {
      await _authService.changePassword(currentPassword, newPassword);
    } catch (e) {
      rethrow;
    }
  }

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
