import 'dart:async';

/// What the screens need from "sign in". Screens use this class only, so
/// tests can use a fake and never touch Firebase.
abstract class AuthService {
  /// Emits the signed-in user's email, or null when signed out.
  Stream<String?> get emailChanges;

  String? get currentEmail;

  Future<void> signUp(String email, String password);
  Future<void> signIn(String email, String password);
  Future<void> signOut();
}

/// An error with a message that is safe to show to the user.
class AuthException implements Exception {
  const AuthException(this.message);
  final String message;

  @override
  String toString() => message;
}

/// For tests and previews. Keeps users in memory.
class FakeAuthService implements AuthService {
  final Map<String, String> _users = {};
  String? _current;
  final _controller = StreamController<String?>.broadcast();

  @override
  String? get currentEmail => _current;

  @override
  Stream<String?> get emailChanges async* {
    yield _current;
    yield* _controller.stream;
  }

  @override
  Future<void> signUp(String email, String password) async {
    if (_users.containsKey(email)) {
      throw const AuthException('This email already has an account.');
    }
    _users[email] = password;
    _current = email;
    _controller.add(_current);
  }

  @override
  Future<void> signIn(String email, String password) async {
    if (_users[email] != password) {
      throw const AuthException('Wrong email or password.');
    }
    _current = email;
    _controller.add(_current);
  }

  @override
  Future<void> signOut() async {
    _current = null;
    _controller.add(null);
  }
}
