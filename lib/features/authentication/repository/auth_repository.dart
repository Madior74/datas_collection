import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:datas_collection/features/authentication/model/registration_data.dart';
import 'package:datas_collection/features/authentication/model/role.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// ── Providers Firebase ────────────────────────────
final firebaseAuthProvider = Provider<FirebaseAuth>(
  (ref) => FirebaseAuth.instance,
);

final firestoreProvider = Provider<FirebaseFirestore>(
  (ref) => FirebaseFirestore.instance,
);

// ── AuthRepository ────────────────────────────────
class AuthRepository {
  AuthRepository(this._auth, this._firestore);

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;

  // Stream d'état d'authentification
  Stream<User?> authStateChanges() => _auth.authStateChanges();

  // Créer compte + profil Firestore
  Future<void> registerWithEmailAndPassword({
    required String email,
    required String password,
    required RegistrationData data,
  }) async {
    final current=_auth.currentUser;
    if(current != null){
      await completeProfile(uid: current.uid, data: data);
    }
    User? createdUser;

    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      createdUser = credential.user;
      final uid = createdUser!.uid;

      await _firestore.collection('users').doc(uid).set({
        'uid': uid,
        'prenom': data.prenom,
        'nom': data.nom,
        'email': email,
        'cluster': data.cluster,
        'profil': data.profil,
        'role': data.role ?? TypeRole.utilisateur.name,
        'dateInscription': DateTime.now().toIso8601String(),
      });

      
    } on FirebaseAuthException catch (e) {
      throw _handleAuthError(e);
    } on FirebaseException catch (e) {
      if (createdUser != null) {
        try {
          await createdUser.delete();
        } catch (_) {}
      }
      throw 'Erreur lors de la création du profil : ${e.message}';
    } catch (e) {
      if (createdUser != null) {
        try {
          await createdUser.delete();
        } catch (_) {}
      }
      rethrow;
    }
  }

  Future<void> completeProfile({
    required String uid,
    required RegistrationData data,
  }) async {
    try {
      await _firestore.collection('users').doc(uid).set(
        {
          'uid': uid,
          'prenom': data.prenom,
          'nom': data.nom,
          'email': data.email,
          'cluster': data.cluster,
          'profil': data.profil,
          'role': data.role ?? TypeRole.utilisateur.name,
          'dateInscription': FieldValue.serverTimestamp(),
        },
        SetOptions(merge: true),
      ); // merge: true pour ne pas écraser d’autres champs si besoin
    } on FirebaseException catch (e) {
      throw 'Erreur lors de la mise à jour du profil : ${e.message}';
    } catch (e) {
      rethrow;
    }
  }

  Future<void> signIn(String email, String password) async {
    try {
      await _auth.signInWithEmailAndPassword(email: email, password: password);
    } on FirebaseAuthException catch (e) {
      throw _handleAuthError(e);
    }
  }

  Future<void> signOut() => _auth.signOut();

  String _handleAuthError(FirebaseAuthException e) {
    return switch (e.code) {
      'email-already-in-use' => 'Cet email est déjà utilisé',
      'weak-password' => 'Mot de passe trop faible',
      'user-not-found' => 'Aucun compte trouvé',
      'wrong-password' => 'Mot de passe incorrect',
      _ => 'Erreur : ${e.message ?? e.code}',
    };
  }
}

// ── Provider AuthRepository ───────────────────────
final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepository(
    ref.watch(firebaseAuthProvider), // injection de dépendance
    ref.watch(firestoreProvider), // injection de dépendance
  );
});
