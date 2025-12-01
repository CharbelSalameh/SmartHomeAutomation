// services/storage_service.dart
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';

class StorageService {
  final FirebaseStorage _storage = FirebaseStorage.instance;

  Future<String> uploadProfilePicture(String userId, XFile image) async {
    try {
      debugPrint('Starting profile picture upload for user: $userId');

      // Sanitize userId for use in file path (replace special characters just in case)
      final sanitizedId = userId.replaceAll(RegExp(r'[^a-zA-Z0-9]'), '_');

      final Reference storageRef =
          _storage.ref().child('profile_pictures').child('$sanitizedId.jpg');

      // Use putData for web compatibility, putFile for mobile
      final UploadTask uploadTask;
      final bytes = await image.readAsBytes();
      debugPrint('Image bytes read: ${bytes.length} bytes');

      uploadTask = storageRef.putData(
        bytes,
        SettableMetadata(contentType: 'image/jpeg'),
      );

      final TaskSnapshot snapshot = await uploadTask;
      final String downloadUrl = await snapshot.ref.getDownloadURL();

      debugPrint('Profile picture uploaded successfully! URL: $downloadUrl');

      return downloadUrl;
    } catch (e) {
      debugPrint('Error uploading profile picture: $e');
      throw Exception('Failed to upload profile picture: $e');
    }
  }

  Future<void> deleteProfilePicture(String userId) async {
    try {
      // Sanitize userId for use in file path
      final sanitizedId = userId.replaceAll(RegExp(r'[^a-zA-Z0-9]'), '_');

      await _storage
          .ref()
          .child('profile_pictures')
          .child('$sanitizedId.jpg')
          .delete();
    } catch (e) {
      throw Exception('Failed to delete profile picture: $e');
    }
  }
}
