import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class AuthService {
  final FirebaseAuth _firebaseAuth = FirebaseAuth.instance;

  Future<UserCredential> signUpWithEmail({
    required String email,
    required String password,
  }) async {
    try {
      return await _firebaseAuth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
    } on FirebaseAuthException catch (e) {
      throw AuthFailure.fromCode(e.code);
    }
  }
}

/// Traduit les codes d'erreur Firebase en messages exploitables par l'UI.
class AuthFailure implements Exception {
  final String message;
  AuthFailure(this.message);

  factory AuthFailure.fromCode(String code) {
    switch (code) {
      case 'email-already-in-use':
        return AuthFailure('Un compte existe déjà avec cet email.');
      case 'invalid-email':
        return AuthFailure("L'adresse email n'est pas valide.");
      case 'weak-password':
        return AuthFailure(
          'Le mot de passe est trop faible (6 caractères minimum).',
        );
      default:
        return AuthFailure("Une erreur est survenue lors de l'inscription.");
    }
  }
}

final authServiceProvider = Provider((ref) => AuthService());
