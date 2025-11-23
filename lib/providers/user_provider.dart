// providers/user_provider.dart
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:smarthomeautomation/services/shared_preferences_service.dart';

import '../models/user_model.dart';
import '../services/firestore_service.dart';
import '../services/storage_service.dart';

class UserProvider with ChangeNotifier {
  final FirestoreService _firestoreService;
  final StorageService _storageService;

  AppUser? _currentUser;
  bool _isLoading = false;

  UserProvider(this._firestoreService, this._storageService,
      [SharedPreferencesService? sharedPrefsService]);

  AppUser? get currentUser => _currentUser;
  bool get isLoading => _isLoading;

  void updateUser(AppUser? user) {
    _currentUser = user;
    notifyListeners();
  }

  Future<void> updateUserAddress(String newAddress) async {
    if (_currentUser == null) return;

    _setLoading(true);
    try {
      final updatedUser = _currentUser!.copyWith(
        address: newAddress,
        id: _currentUser!.id,
      );

      await _firestoreService.updateUser(updatedUser);
      _currentUser = updatedUser;
      notifyListeners();
    } catch (e) {
      rethrow;
    } finally {
      _setLoading(false);
    }
  }

  Future<void> updateProfile(AppUser updatedUser) async {
    _setLoading(true);
    try {
      await _firestoreService.updateUser(updatedUser);
      _currentUser = updatedUser;
      notifyListeners();
    } catch (e) {
      rethrow;
    } finally {
      _setLoading(false);
    }
  }

  Future<void> updateProfilePicture(XFile image) async {
    if (_currentUser == null) return;

    _setLoading(true);
    try {
      final imageUrl =
          await _storageService.uploadProfilePicture(_currentUser!.id, image);

      final updatedUser = _currentUser!
          .copyWith(profilePictureUrl: imageUrl, id: _currentUser!.id);
      await updateProfile(updatedUser);
    } catch (e) {
      rethrow;
    } finally {
      _setLoading(false);
    }
  }

  Future<void> toggleLanguage() async {
    // This would integrate with the LocaleNotifier
    // For now, it's a placeholder for language switching
  }

  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }
}
