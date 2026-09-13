import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:datas_collection/features/activity/data/models/activity_model.dart';
import 'package:datas_collection/features/activity/data/models/activity_type.dart';
import 'package:datas_collection/features/activity/data/repo/activity_repository_interface.dart';
import 'package:datas_collection/features/authentication/model/registration_data.dart';
import 'package:datas_collection/features/authentication/model/role.dart';
import 'package:firebase_auth/firebase_auth.dart' as firebase_auth;
import 'package:flutter/material.dart';

class RegisterProvider extends ChangeNotifier {
  RegistrationData _state = const RegistrationData();
  final ActivityRepositoryInterface? activityRepositoryInterface;
  int _currentStep = 0;
  bool _isLoading = false;
  bool _termsAccepted = false;
  String? _errorMessage;
  final String? _existingUid;

  RegisterProvider({
    String? initialPrenom,
    String? initialNom,
    String? initialEmail,
    int startAtStep = 0,
    String? existingUid,
    this.activityRepositoryInterface,
  }) : _currentStep = startAtStep,
       _existingUid = existingUid,
       _state = RegistrationData(
         prenom: initialPrenom ?? '',
         nom: initialNom ?? '',
         email: initialEmail ?? '',
         password: initialEmail != null ? 'google_oauth_dummy' : '',
       );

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

  bool get isCompletingProfile => _existingUid != null;

  Future<bool> submitRegistration() async {
    if (!_termsAccepted) return false;

    if (!isCompletingProfile && !_state.isComplete) return false;
    if (isCompletingProfile &&
        (_state.cluster == null || _state.profil == null)) {
      return false;
    }

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final currentUser = firebase_auth.FirebaseAuth.instance.currentUser;
      final uid = _existingUid ?? currentUser?.uid;

      // Si un utilisateur est déjà connecté, on force le mode “complétion”
      final bool forceComplete = currentUser != null;

      if (currentUser != null || isCompletingProfile || forceComplete) {
        // ── Mode complétion : PAS de createUserWithEmailAndPassword ──
        await FirebaseFirestore.instance.collection('users').doc(uid).set({
          'uid': uid,
          'prenom': _state.prenom,
          'nom': _state.nom,
          'email': _state.email.trim(),
          'cluster': _state.cluster,
          'profil': _state.profil,
        }, SetOptions(merge: true));

        //logger

        if (activityRepositoryInterface != null) {
          await activityRepositoryInterface!.logActivity(
            ActivityModel(
              id: '',
              userId: uid ?? '',
              userEmail: _state.email,
              type: ActivityType.create,
              entity: 'user',
              timestamp: DateTime.now(),

              metadata: {
                'prenom': _state.prenom,
                'profil': _state.profil,
                'role': _state.role,
                'cluster': _state.cluster,
              },
            ),
          );
        }
        _isLoading = false;
        notifyListeners();
        return true;
      }

      // ── Mode création classique ──
      firebase_auth.User? createdUser;
      try {
        final userCredential = await firebase_auth.FirebaseAuth.instance
            .createUserWithEmailAndPassword(
              email: _state.email.trim(),
              password: _state.password,
            );
        createdUser = userCredential.user;
        final newUid = createdUser!.uid;

        await FirebaseFirestore.instance.collection('users').doc(newUid).set({
          'uid': newUid,
          'prenom': _state.prenom,
          'nom': _state.nom,
          'email': _state.email.trim(),
          'cluster': _state.cluster,
          'profil': _state.profil,
          'role': TypeRole.utilisateur.name,
          'dateInscription': DateTime.now().toIso8601String(),
        });
      } catch (e) {
        if (createdUser != null) {
          try {
            await createdUser.delete();
          } catch (_) {}
        }
        rethrow;
      }

      _isLoading = false;
      notifyListeners();
      return true;
    } on firebase_auth.FirebaseAuthException catch (e) {
      _errorMessage = switch (e.code) {
        'email-already-in-use' =>
          'Cet email est déjà utilisé. Connectez-vous ou utilisez un autre email.',
        'weak-password' => 'Le mot de passe est trop faible.',
        'invalid-email' => 'Adresse email invalide.',
        _ => 'Erreur d\'inscription : ${e.message}',
      };
    } catch (e) {
      _errorMessage = 'Une erreur est survenue : $e';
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
