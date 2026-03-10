import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';

class AuthService {
  final FirebaseAuth _firebaseAuth = FirebaseAuth.instance;

  // Current user
  User? get currentUser => _firebaseAuth.currentUser;

  // Auth state stream
  Stream<User?> get authStateChanges => _firebaseAuth.authStateChanges();

  // Register
  Future<User?> register({
    required String email,
    required String password,
  }) async {
    final credential = await _firebaseAuth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );

    await credential.user?.sendEmailVerification();

    // TAMBAHAN: simpan user ke database
    if (credential.user != null) {
      await saveUserToDatabase(credential.user!);
    }

    return credential.user;
  }

  // Login
  Future<User?> login({required String email, required String password}) async {
    final credential = await _firebaseAuth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );

    // TAMBAHAN: simpan user ke database jika belum ada
    if (credential.user != null) {
      await saveUserToDatabase(credential.user!);
    }

    return credential.user;
  }

  // Logout
  Future<void> logout() async {
    await _firebaseAuth.signOut();
  }

  // Send verification again
  Future<void> sendEmailVerification() async {
    await currentUser?.sendEmailVerification();
  }

  // TAMBAHAN FUNGSI
  Future<void> saveUserToDatabase(User user) async {
    final usersRef = FirebaseDatabase.instance.ref("users/${user.uid}");

    await usersRef.set({"email": user.email});
  }
}
