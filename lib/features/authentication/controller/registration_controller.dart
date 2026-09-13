// ── RegistrationController (AsyncNotifier) ────────
import 'package:datas_collection/features/authentication/model/registration_data.dart';
import 'package:datas_collection/features/authentication/repository/auth_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class RegistrationController
    extends AsyncNotifier<bool> {

  RegistrationData _data = const RegistrationData();

  @override
  Future<bool> build() async => false;

  // Mise à jour étape 1
  void updatePersonalInfo({
    required String prenom,
    required String nom,
    required String email,
    required String password,
  }) {
    _data = _data.copyWith(
        prenom: prenom, nom: nom, email: email, password: password);
  }

  // Mise à jour étape 2
  void updateCluster(String cluster) {
    _data = _data.copyWith(cluster: cluster);
  }

  // Mise à jour étape 3
  void updateProfil(String profil) {
    _data = _data.copyWith(profil: profil);
  }

  // Création du compte
  Future<void> createAccount() async {
    state = const AsyncLoading();  // ← loading
    
    state = await AsyncValue.guard(() async {
      final repository = ref.read(authRepositoryProvider);
      final current=ref.read(firebaseAuthProvider).currentUser;

      if(current != null){
        await repository.completeProfile(uid: current.uid, data: _data);
      }else{
        await repository.registerWithEmailAndPassword(email: _data.email, password: _data.password, data: _data);
      }
      
      
      
      return true;  // succès
    });
  }
}

final registrationControllerProvider =
    AsyncNotifierProvider<RegistrationController, bool>(
  () => RegistrationController(),
);