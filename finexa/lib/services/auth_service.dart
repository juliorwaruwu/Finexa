import 'package:firebase_auth/firebase_auth.dart';

class AuthService {
  AuthService._private();
  static final AuthService instance = AuthService._private();

  final FirebaseAuth _auth = FirebaseAuth.instance;

  User? get currentUser => _auth.currentUser;

  /// Listen perubahan login / logout
  Stream<User?> get userChanges => _auth.authStateChanges();

  Future<void> init() async {}

  /// LOGIN
  Future<User?> signIn(String email, String password) async {
    final cred = await _auth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );

    return cred.user;
  }

  /// REGISTER + SEND VERIFICATION EMAIL
  Future<User?> register(String email, String password) async {
    final cred = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );

    // Send verification email
    await cred.user?.sendEmailVerification();

    return cred.user;
  }

  /// SEND VERIFICATION MANUALLY
  Future<void> sendVerificationEmail() async {
    final user = _auth.currentUser;
    if (user != null && !user.emailVerified) {
      await user.sendEmailVerification();
    }
  }

  Future<void> signOut() async => _auth.signOut();

  Future<void> deleteAccount() async {
    final user = _auth.currentUser;
    if (user != null) {
      await user.delete();
    }
  }

  /// REFRESH USER DATA
  Future<void> reloadUser() async {
    await _auth.currentUser?.reload();
  }
}
