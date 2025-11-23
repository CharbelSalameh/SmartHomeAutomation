// services/storage_service.dart
import 'dart:io';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';

class StorageService {
  final FirebaseStorage _storage = FirebaseStorage.instance;

  Future<String> uploadProfilePicture(String userEmail, XFile image) async {
    try {
      // Sanitize email for use in file path (replace special characters)
      final sanitizedEmail = userEmail.replaceAll(RegExp(r'[^a-zA-Z0-9]'), '_');

      final Reference storageRef =
          _storage.ref().child('profile_pictures').child('$sanitizedEmail.jpg');

      final UploadTask uploadTask = storageRef.putFile(File(image.path));
      final TaskSnapshot snapshot = await uploadTask;
      final String downloadUrl = await snapshot.ref.getDownloadURL();

      return downloadUrl;
    } catch (e) {
      throw Exception('Failed to upload profile picture: $e');
    }
  }

  Future<void> deleteProfilePicture(String userEmail) async {
    try {
      // Sanitize email for use in file path
      final sanitizedEmail = userEmail.replaceAll(RegExp(r'[^a-zA-Z0-9]'), '_');

      await _storage
          .ref()
          .child('profile_pictures')
          .child('$sanitizedEmail.jpg')
          .delete();
    } catch (e) {
      throw Exception('Failed to delete profile picture: $e');
    }
  }
}
