import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart' show kIsWeb;

import '../firebase_options.dart';
import '../models/models.dart';

class AuthService {
  bool get isFirebaseReady =>
      DefaultFirebaseOptions.isConfigured && Firebase.apps.isNotEmpty;

  FirebaseAuth? get _auth => isFirebaseReady ? FirebaseAuth.instance : null;

  String? get currentUid => _auth?.currentUser?.uid;

  Future<UserProfile> _profileFromFirebaseUser(
    User user, {
    String? fallbackFirst,
    String? fallbackLast,
  }) async {
    final displayParts = (user.displayName ?? '').trim().split(' ');
    final firstName = displayParts.isNotEmpty && displayParts.first.isNotEmpty
        ? displayParts.first
        : (fallbackFirst ?? (user.email?.split('@').first ?? 'Youth'));
    final lastName = displayParts.length > 1
        ? displayParts.sublist(1).join(' ')
        : (fallbackLast ?? 'Participant');
    final enrolledFactors = await user.multiFactor.getEnrolledFactors();

    return UserProfile(
      id: user.uid,
      firstName: firstName,
      lastName: lastName,
      email: user.email ?? '',
      mfaEnabled: enrolledFactors.isNotEmpty,
    );
  }

  Future<UserProfile> signInWithEmail({
    required String email,
    required String password,
  }) async {
    final auth = _auth;
    if (auth == null) {
      throw StateError(
        'Firebase Auth is not configured yet. Use Demo Mode or run `flutterfire configure`.',
      );
    }

    final credential = await auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    final user = credential.user;
    if (user == null) {
      throw StateError('Sign-in succeeded without a Firebase user record.');
    }
    return _profileFromFirebaseUser(user);
  }

  Future<UserProfile> registerWithEmail({
    required String firstName,
    required String lastName,
    required String email,
    required String password,
  }) async {
    final auth = _auth;
    if (auth == null) {
      throw StateError(
        'Firebase Auth is not configured yet. Use Demo Mode or run `flutterfire configure`.',
      );
    }

    final credential = await auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    final user = credential.user;
    if (user == null) {
      throw StateError('Registration failed to create a user.');
    }

    await user.updateDisplayName('$firstName $lastName'.trim());
    return _profileFromFirebaseUser(
      user,
      fallbackFirst: firstName.trim(),
      fallbackLast: lastName.trim(),
    );
  }

  Future<UserProfile> signInWithGoogle() async {
    final auth = _auth;
    if (auth == null) {
      throw StateError(
        'Google Sign-In requires live Firebase configuration. Launch Demo Mode or run `flutterfire configure`.',
      );
    }

    final provider = GoogleAuthProvider();
    final UserCredential credential;
    if (kIsWeb) {
      credential = await auth.signInWithPopup(provider);
    } else {
      credential = await auth.signInWithProvider(provider);
    }

    final user = credential.user;
    if (user == null) {
      throw StateError('Google Sign-In did not return a user.');
    }
    return _profileFromFirebaseUser(user);
  }

  Future<void> sendPasswordReset(String email) async {
    final auth = _auth;
    if (auth == null) return;
    await auth.sendPasswordResetEmail(email: email.trim());
  }

  Future<void> signOut() async {
    final auth = _auth;
    if (auth == null) return;
    await auth.signOut();
  }
}
