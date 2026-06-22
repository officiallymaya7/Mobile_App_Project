import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:flutter/foundation.dart' show kIsWeb;

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Stable global instance for Google
  final GoogleSignIn _googleSignIn = GoogleSignIn();

  // Sign Up (Email/Password)
  Future<User?> signUp(String email, String password) async {
    try {
      UserCredential result = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      return result.user;
    } catch (e) {
      print("Sign Up Error: $e");
      return null;
    }
  }

  // Sign In (Email/Password)
  Future<User?> signIn(String email, String password) async {
    try {
      UserCredential result = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      return result.user;
    } catch (e) {
      print("Sign In Error: $e");
      return null;
    }
  }

  // ✅ Google Sign In Method (Stable for both Android & Chrome)
  Future<User?> signInWithGoogle() async {
    try {
      if (kIsWeb) {
        // 🌐 For Chrome Web Browser
        GoogleAuthProvider googleProvider = GoogleAuthProvider();
        googleProvider.addScope('email');
        UserCredential userCredential = await _auth.signInWithPopup(googleProvider);
        return userCredential.user;
      } else {
        // 📱 For Android Emulator / Real Device
        final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
        if (googleUser == null) return null;

        final GoogleSignInAuthentication googleAuth = await googleUser.authentication;

        final AuthCredential credential = GoogleAuthProvider.credential(
          accessToken: googleAuth.accessToken,
          idToken: googleAuth.idToken,
        );

        UserCredential userCredential = await _auth.signInWithCredential(credential);
        return userCredential.user;
      }
    } catch (e) {
      print("Google Sign In Error: $e");
      return null;
    }
  }

  // ✅ NEW: GitHub Sign In Method (Universal for Android & Chrome Web)
  Future<User?> signInWithGithub() async {
    try {
      if (kIsWeb) {
        // 🌐 For Chrome Web Browser (Direct Popup opens up)
        GithubAuthProvider githubProvider = GithubAuthProvider();
        githubProvider.addScope('repo');
        githubProvider.addScope('user');

        UserCredential userCredential = await _auth.signInWithPopup(githubProvider);
        return userCredential.user;
      } else {
        // 📱 For Android Emulator / Real Device
        GithubAuthProvider githubProvider = GithubAuthProvider();
        UserCredential userCredential = await _auth.signInWithCredential(githubProvider as AuthCredential);
        return userCredential.user;
      }
    } catch (e) {
      print("GitHub Sign In Error: $e");
      return null;
    }
  }

  // ✅ Sign Out Method (Clears both Google and Firebase sessions)
  Future<void> signOut() async {
    try {
      if (!kIsWeb) {
        if (await _googleSignIn.isSignedIn()) {
          await _googleSignIn.signOut();
        }
      }
      await _auth.signOut();
    } catch (e) {
      print("Sign Out Error: $e");
    }
  }

  // Current User getter
  User? get currentUser => _auth.currentUser;
}