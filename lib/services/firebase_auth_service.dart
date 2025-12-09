// services/firebase_auth_service.dart

import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

/// Service responsible for handling Firebase Authentication authentication.
///
/// Provides methods for:
/// - Email/Password Sign Up and Sign In
/// - Google Sign In
/// - Password Reset
/// - Account Deletion
/// - Sign Out
class FirebaseAuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Create a GoogleSignIn object (NEW FORMAT)
  final GoogleSignIn _googleSignIn = GoogleSignIn(
    scopes: ['email'],
  );

  User? get currentUser => _auth.currentUser;

  // --- EMAIL LOGIN ---
  /// Signs in a user with email and password.
  ///
  /// [email]: The user's email address.
  /// [password]: The user's password.
  ///
  /// Returns the [User] object if successful.
  /// Throws a user-friendly error message if authentication fails.
  Future<User?> signInWithEmailAndPassword(
      String email, String password) async {
    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      return credential.user;
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    }
  }

  // --- EMAIL SIGN UP ---
  /// Creates a new user account with email and password.
  ///
  /// [email]: The email address for the new account.
  /// [password]: The password for the new account.
  ///
  /// Returns the created [User] object if successful.
  /// Throws a user-friendly error message if creation fails.
  Future<User?> createUserWithEmailAndPassword(
      String email, String password) async {
    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      return credential.user;
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    }
  }

  // --- GOOGLE SIGN-IN (Updated for 2025) ---
  /// Authenticates a user using Google Sign-In.
  ///
  /// Triggers the native Google Sign-In flow and authenticates with Firebase
  /// using the obtained credentials.
  ///
  /// Returns the [User] object if successful, or `null` if the user aborted the flow.
  Future<User?> signInWithGoogle() async {
    try {
      final googleUser = await _googleSignIn.signIn();
      if (googleUser == null) return null;

      final googleAuth = await googleUser.authentication;

      final credential = GoogleAuthProvider.credential(
        idToken: googleAuth.idToken,
        accessToken: googleAuth.accessToken,
      );

      return (await _auth.signInWithCredential(credential)).user;
    } catch (e) {
      throw Exception("Google Sign-In failed: $e");
    }
  }

  // --- SIGN OUT ---
  /// Signs out the current user.
  ///
  /// disconnects from both Firebase Auth and Google Sign-In.
  Future<void> signOut() async {
    await _auth.signOut();
    await _googleSignIn.signOut();
  }

  // --- CHANGE PASSWORD ---
  /// Changes the current user's password.
  ///
  /// Re-authenticates the user with their [currentPassword] before updating
  /// to the [newPassword] to ensure security.
  ///
  /// Throws a user-friendly error if re-authentication or update fails.
  Future<void> changePassword(
      String currentPassword, String newPassword) async {
    try {
      final user = _auth.currentUser;
      if (user == null) throw Exception("No user logged in.");

      final credential = EmailAuthProvider.credential(
        email: user.email!,
        password: currentPassword,
      );

      await user.reauthenticateWithCredential(credential);
      await user.updatePassword(newPassword);
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    }
  }

  // --- DELETE CURRENT USER ---
  /// Deletes the current user's account permanently.
  ///
  /// Throws a user-friendly error if the operation fails.
  Future<void> deleteCurrentUser() async {
    try {
      final user = _auth.currentUser;
      if (user == null) throw Exception("No user logged in.");
      await user.delete();
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    }
  }

  // --- ERROR HANDLER ---
  /// Maps [FirebaseAuthException] codes to user-friendly error messages.
  String _handleAuthException(FirebaseAuthException e) {
    switch (e.code) {
      case 'user-not-found':
        return 'No user found with this email.';
      case 'wrong-password':
        return 'Wrong password provided.';
      case 'email-already-in-use':
        return 'Email already in use.';
      case 'weak-password':
        return 'Password is too weak.';
      case 'invalid-email':
        return 'Invalid email address.';
      default:
        return e.message ?? 'Authentication error occurred.';
    }
  }
}
