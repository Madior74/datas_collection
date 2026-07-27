import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:datas_collection/features/authentication/model/registration_data.dart';
import 'package:datas_collection/features/authentication/model/role.dart';
import 'package:firebase_auth/firebase_auth.dart' as firebase_auth;
import 'package:flutter/material.dart';

class RegisterProvider extends ChangeNotifier {
  RegistrationData _state = const RegistrationData();
  int _currentStep = 0;
  bool _isLoading = false;
  bool _termsAccepted = false;
  String? _errorMessage;

  RegistrationData get state => _state;
  int get currentStep => _currentStep;
  bool get isLoading => _isLoading;
  bool get termsAccepted => _termsAccepted;
  String? get errorMessage => _errorMessage;

  double get progressValue => (_currentStep + 1) / 4;

  void updatePersonalInfo({
    required String firstName,
    required String lastName,

    required String email,
    required String password,
  }) {
    _state = _state.copyWith(
      prenom: firstName,
      nom: lastName,
      email: email,
      password: password,
    );
    notifyListeners();
  }

  void updateCluster(String cluster) {
    _state = _state.copyWith(cluster: cluster);
    notifyListeners();
  }

  void updateProfile(String profile) {
    _state = _state.copyWith(profil: profile);
    notifyListeners();
  }

  void setTermsAccepted(bool value) {
    _termsAccepted = value;
    notifyListeners();
  }

  void nextStep() {
    if (_currentStep < 3) {
      _currentStep++;
      notifyListeners();
    }
  }

  void previousStep() {
    if (_currentStep > 0) {
      _currentStep--;
      notifyListeners();
    }
  }

  void goToStep(int step) {
    if (step >= 0 && step <= 3) {
      _currentStep = step;
      notifyListeners();
    }
  }

  bool validateCurrentStep() {
    switch (_currentStep) {
      case 0:
        return _state.isPersonalInfoValid;
      case 1:
        return _state.isClusterValid;
      case 2:
        return _state.isProfileValid;
      case 3:
        return _termsAccepted;
      default:
        return false;
    }
  }

  Future<bool> submitRegistration() async {
    if (!_termsAccepted || !_state.isComplete) return false;

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    firebase_auth.User? createdUser;

    try {
      final userCredential = await firebase_auth.FirebaseAuth.instance
          .createUserWithEmailAndPassword(
            email: _state.email.trim(),
            password: _state.password,
          );

      createdUser = userCredential.user;
      final uid = createdUser!.uid;

      await FirebaseFirestore.instance.collection('users').doc(uid).set({
        'uid': uid,
        'prenom': _state.prenom,
        'nom': _state.nom,
        'email': _state.email.trim(),
        'cluster': _state.cluster,
        'profil': _state.profil,
        'role': TypeRole.utilisateur.name,
        'dateInscription': DateTime.now().toIso8601String(),
      });

      _isLoading = false;
      notifyListeners();
      return true;
    } on firebase_auth.FirebaseAuthException catch (e) {
      print("erreur Firebase Auth: ${e.message}");
      _errorMessage = switch (e.code) {
        'email-already-in-use' => 'Cet email est déjà utilisé.',
        'weak-password' => 'Le mot de passe est trop faible.',
        'invalid-email' => 'Adresse email invalide.',
        _ => 'Erreur d\'inscription : ${e.message}',
      };
      _isLoading = false;
      notifyListeners();
      return false;
    } on FirebaseException catch (e) {
      _errorMessage = 'Erreur Firebase : ${e.message}';
    } catch (e) {
      _errorMessage = 'Une erreur est survenue : $e';
    }

    if (createdUser != null) {
      try {
        await createdUser.delete();
      } catch (_) {
        // Le profil Firestore a échoué ; on tente de supprimer le compte Auth orphelin.
      }
    }

    _isLoading = false;
    notifyListeners();
    return false;
  }

  void reset() {
    _state = const RegistrationData();
    _currentStep = 0;
    _isLoading = false;
    _termsAccepted = false;
    notifyListeners();
  }
}
