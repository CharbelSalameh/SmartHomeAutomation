// providers/auth_provider.dart (complete corrected file)
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../models/user_model.dart';
import '../services/firestore_service.dart';
import '../services/firebase_auth_service.dart';
import '../services/storage_service.dart';

class AuthProvider with ChangeNotifier {
  final FirebaseAuthService _authService;
  final FirestoreService _firestoreService;
  final StorageService _storageService;

  AppUser? _currentUser;
  bool _isLoading = false;

  // Corrected constructor
  AuthProvider(
    this._authService,
    this._firestoreService,
    this._storageService,
  );

  AppUser? get currentUser => _currentUser;
  bool get isLoading => _isLoading;
  bool get isLoggedIn => _currentUser != null;

  Future<bool> login(String email, String password) async {
    _setLoading(true);
    try {
      final user =
          await _authService.signInWithEmailAndPassword(email, password);
      if (user != null) {
        final userData = await _firestoreService.getUserById(user.uid);
        _currentUser = userData;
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
        // Check if user exists in Firestore
        var userData = await _firestoreService.getUserById(user.uid);

        if (userData == null) {
          // Create new user
          userData = AppUser(
            id: user.uid,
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
      // Check if username is unique
      final existingUser =
          await _firestoreService.getUserByUsername(user.username);
      if (existingUser != null) {
        throw Exception('Username already exists');
      }

      final authUser = await _authService.createUserWithEmailAndPassword(
          user.email, password);

      if (authUser != null) {
        final newUser = user.copyWith(id: authUser.uid);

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

  Future<void> restoreSession() async {
    _setLoading(true);
    try {
      final user = _authService.currentUser;
      if (user != null) {
        final userData = await _firestoreService.getUserById(user.uid);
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

  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }
}
