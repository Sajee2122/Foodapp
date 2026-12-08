import 'package:firebase_auth/firebase_auth.dart';

class AccountViewModel {
  AccountViewModel(this.auth);

  final FirebaseAuth auth;

  Stream<User?> get changes => auth.authStateChanges();
  User? get user => auth.currentUser;

  Future<void> signIn(String email, String password) async {
    await auth.signInWithEmailAndPassword(email: email, password: password);
  }

  Future<void> signUp(String email, String password) async {
    await auth.createUserWithEmailAndPassword(email: email, password: password);
  }

  Future<void> resetPassword(String email) {
    return auth.sendPasswordResetEmail(email: email);
  }

  Future<void> signOut() => auth.signOut();

  String errorMessage(FirebaseAuthException error) {
    return switch (error.code) {
      'invalid-email' => 'Enter a valid email address.',
      'invalid-credential' ||
      'wrong-password' ||
      'user-not-found' => 'Check your email and password, then try again.',
      'email-already-in-use' => 'This email already has an account.',
      'weak-password' => 'Choose a stronger password.',
      'network-request-failed' =>
        'Check your internet connection and try again.',
      'too-many-requests' => 'Too many attempts. Try again later.',
      _ => 'Could not complete the request. Please try again.',
    };
  }
}
