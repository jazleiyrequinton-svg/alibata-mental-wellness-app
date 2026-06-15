import 'package:firebase_auth/firebase_auth.dart';

import 'firestore_service.dart';

class AuthService {
  static final FirebaseAuth _auth = FirebaseAuth.instance;

  static Future<String?> register(String email, String password) async {
    if (email.isEmpty || password.isEmpty) {
      return 'Email and password are required.';
    }

    try {
      await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      await FirestoreService.createUserProfile(
        displayName: email.split('@').first,
      );

      return null;
    } on FirebaseAuthException catch (e) {
      return _firebaseErrorMessage(e);
    }
  }

  static Future<String?> login(String email, String password) async {
    if (email.isEmpty || password.isEmpty) {
      return 'Email and password are required.';
    }

    try {
      await _auth.signInWithEmailAndPassword(email: email, password: password);

      return null;
    } on FirebaseAuthException catch (e) {
      return _firebaseErrorMessage(e);
    }
  }

  static Future<String?> sendPasswordResetEmail(String email) async {
    if (email.isEmpty) {
      return 'Please enter your email address first.';
    }

    try {
      await _auth.sendPasswordResetEmail(email: email);
      return null;
    } on FirebaseAuthException catch (e) {
      return _firebaseErrorMessage(e);
    }
  }

  static String _firebaseErrorMessage(FirebaseAuthException e) {
    switch (e.code) {
      case 'invalid-email':
        return 'Please enter a valid email address.';
      case 'user-not-found':
        return 'No account found with that email.';
      case 'wrong-password':
        return 'Incorrect password. Please try again.';
      case 'weak-password':
        return 'Password should be at least 6 characters.';
      case 'email-already-in-use':
        return 'An account already exists for that email.';
      case 'internal-error':
      case 'unknown':
        if (e.message?.contains('CONFIGURATION_NOT_FOUND') == true) {
          return 'Firebase authentication is not configured properly. Please enable Email/Password sign-in in Firebase and make sure your Android app is registered correctly.';
        }
        return e.message ?? 'An internal authentication error occurred.';
      default:
        return e.message ?? 'Authentication failed. Please try again.';
    }
  }

  static Future<void> logout() async {
    await _auth.signOut();
  }

  static User? get currentUser => _auth.currentUser;
}
