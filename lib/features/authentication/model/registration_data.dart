import 'package:datas_collection/features/authentication/model/role.dart';

class RegistrationData {
  final String prenom;
  final String nom;
  final String email;
  final String password;
  final String? cluster;
  final String? profil;
  final String? role;

  const RegistrationData({
    this.prenom = '',
    this.nom = '',
    this.email = '',
    this.password = '',
    this.cluster,
    this.profil,
    this.role,
  });

  RegistrationData copyWith({
    String? prenom,
    String? nom,
    String? email,
    String? password,
    String? cluster,
    String? profil,
    String? role,
  }) => RegistrationData(
    prenom: prenom ?? this.prenom,
    nom: nom ?? this.nom,
    email: email ?? this.email,
    password: password ?? this.password,
    cluster: cluster ?? this.cluster,
    profil: profil ?? this.profil,
    role: role ?? this.role,
  );

  bool get isPersonalInfoValid =>
      prenom.trim().length >= 2 &&
      nom.trim().isNotEmpty &&
      email.contains('@') &&
      password.length >= 6;

  bool get isClusterValid => cluster?.isNotEmpty ?? false;

  bool get isProfileValid => profil?.isNotEmpty ?? false;

  bool get isComplete =>
      isPersonalInfoValid && isClusterValid && isProfileValid;

  Map<String, dynamic> toFirestore(String uid) => {
    'uid': uid,
    'prenom': prenom,
    'nom': nom,
    'email': email,
    'cluster': cluster,
    'profil': profil,
    'role': role ?? TypeRole.utilisateur.name,
    'dateInscription': DateTime.now().toIso8601String(),
  };
}
