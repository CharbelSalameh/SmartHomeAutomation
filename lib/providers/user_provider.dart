// providers/user_provider.dart
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:smarthomeautomation/services/shared_preferences_service.dart';

import '../models/user_model.dart';
import '../services/firestore_service.dart';
import '../services/storage_service.dart';

/// Manages user profile state and data.
///
/// Handles:
/// - Profile updates
/// - Address management
/// - Real-time synchronization with Firestore
class UserProvider with ChangeNotifier {
  final FirestoreService _firestoreService;
  final StorageService _storageService;

  AppUser? _currentUser;
  bool _isLoading = false;

  UserProvider(this._firestoreService, this._storageService,
      [SharedPreferencesService? sharedPrefsService]);

  AppUser? get currentUser => _currentUser;
  bool get isLoading => _isLoading;

  /// Updates the local user state manually.
  void updateUser(AppUser? user) {
    _currentUser = user;
    notifyListeners();
  }

  /// Adds a new address to the user's profile.
  ///
  /// Updates Firestore and local state.
  Future<void> addAddress(Address newAddress) async {
    if (_currentUser == null) return;

    _setLoading(true);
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
    } finally {
      _setLoading(false);
    }
  }

  /// Removes an address from the user's profile.
  Future<void> removeAddress(String addressId) async {
    if (_currentUser == null) return;

    _setLoading(true);
    try {
      final currentAddresses = List<Address>.from(_currentUser!.addresses);
      currentAddresses.removeWhere((a) => a.id == addressId);

      final updatedUser = _currentUser!.copyWith(
        addresses: currentAddresses,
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

  /// Updates an existing address.
  Future<void> updateAddress(Address updatedAddress) async {
    if (_currentUser == null) return;

    _setLoading(true);
    try {
      final currentAddresses = List<Address>.from(_currentUser!.addresses);
      final index =
          currentAddresses.indexWhere((a) => a.id == updatedAddress.id);

      if (index != -1) {
        currentAddresses[index] = updatedAddress;

        final updatedUser = _currentUser!.copyWith(
          addresses: currentAddresses,
          id: _currentUser!.id,
        );

        await _firestoreService.updateUser(updatedUser);
        _currentUser = updatedUser;
        notifyListeners();
      }
    } catch (e) {
      rethrow;
    } finally {
      _setLoading(false);
    }
  }

  /// Removes an address and all devices linked to it.
  ///
  /// Use this for complex deletions to ensure data consistency.
  Future<void> removeAddressWithDevices(String addressId) async {
    if (_currentUser == null) return;

    _setLoading(true);
    try {
      // First, delete all devices linked to this address
      await _firestoreService.deleteDevicesByAddressId(
        _currentUser!.id,
        addressId,
      );

      // Then remove the address
      await removeAddress(addressId);
    } catch (e) {
      rethrow;
    } finally {
      _setLoading(false);
    }
  }

  /// Sets the user's current active address (location).
  Future<void> setCurrentAddress(String addressId) async {
    if (_currentUser == null) return;

    _setLoading(true);
    try {
      final updatedUser = _currentUser!.copyWith(
        currentAddressId: addressId,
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

  /// Updates the user's profile information.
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

  /// Reloads the user data from Firestore.
  Future<void> refreshUser() async {
    if (_currentUser == null) return;

    _setLoading(true);
    try {
      final user = await _firestoreService.getUserById(_currentUser!.id);
      if (user != null) {
        _currentUser = user;
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Error refreshing user: $e');
    } finally {
      _setLoading(false);
    }
  }

  /// Uploads a new profile picture and updates the user profile.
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
