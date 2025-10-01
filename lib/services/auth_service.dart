import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

class AuthService {
  FirebaseAuth? get _auth => _safeAuth();

  FirebaseAuth? _safeAuth() {
    try { return FirebaseAuth.instance; } catch (_) { return null; }
  }

    Stream<User?> authStateChanges() {
      final a = _safeAuth();
      if (a == null) {
        return Stream<User?>.value(null);
      }
      return a.authStateChanges();
    }


  User? get currentUser => _auth?.currentUser;

  Future<String?> signInWithGoogle() async {
    final auth = _auth;
    if (auth == null) return 'Firebase not initialized';

    try {
      final googleUser = await GoogleSignIn().signIn();
      if (googleUser == null) return 'Canceled';
      final googleAuth = await googleUser.authentication;
      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken, idToken: googleAuth.idToken);
      await auth.signInWithCredential(credential);
      return null;
    } catch (e) {
      return e.toString();
    }
  }

  Future<String?> signInWithEmail(String email, String password) async {
    final auth = _auth;
    if (auth == null) return 'Firebase not initialized';
    try {
      await auth.signInWithEmailAndPassword(email: email, password: password);
      return null;
    } catch (e) { return e.toString(); }
  }

  Future<void> signOut() async {
    final auth = _auth;
    if (auth == null) return;
    try {
      await GoogleSignIn().signOut();
    } catch (_) {}
    await auth.signOut();
  }
}
