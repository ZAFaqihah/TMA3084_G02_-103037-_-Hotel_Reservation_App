// coverage:ignore-file
// Thin wrapper around Firebase. It is tested by running the app, not by unit
// tests, so it is left out of the coverage number.
import 'package:firebase_auth/firebase_auth.dart';

import 'auth_service.dart';

class FirebaseAuthService implements AuthService {
  FirebaseAuthService([FirebaseAuth? auth])
      : _auth = auth ?? FirebaseAuth.instance;

  final FirebaseAuth _auth;

  @override
  Stream<String?> get emailChanges =>
      _auth.authStateChanges().map((user) => user?.email);

  @override
  String? get currentEmail => _auth.currentUser?.email;

  @override
  Future<void> signUp(String email, String password) =>
      _run(() => _auth.createUserWithEmailAndPassword(
            email: email,
            password: password,
          ));

  @override
  Future<void> signIn(String email, String password) =>
      _run(() => _auth.signInWithEmailAndPassword(
            email: email,
            password: password,
          ));

  @override
  Future<void> signOut() => _auth.signOut();

  Future<void> _run(Future<Object?> Function() action) async {
    try {
      await action();
    } on FirebaseAuthException catch (e) {
      throw AuthException(_friendly(e.code));
    }
  }

  String _friendly(String code) {
    switch (code) {
      case 'weak-password':
        return 'Password is too weak. Use at least 6 characters.';
      case 'email-already-in-use':
        return 'This email already has an account. Try logging in.';
      case 'invalid-email':
        return 'That email address is not valid.';
      case 'invalid-credential':
      case 'wrong-password':
      case 'user-not-found':
        return 'Wrong email or password.';
      case 'network-request-failed':
        return 'No internet connection. Please try again.';
      case 'too-many-requests':
        return 'Too many tries. Please wait a moment.';
      default:
        return 'Something went wrong ($code). Please try again.';
    }
  }
}
