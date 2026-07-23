class MembreModel {
  final String id;
  final String groupeId;
  final String cycleId;
  final String prenom;
  final String nom;
  final String telephone;
  final DateTime dataNaissance;
  final String sexe;
  final String createur;
  final DateTime dateAdhesion;
  MembreModel({
    required this.id,
    required this.groupeId,
    required this.cycleId,
    required this.prenom,
    required this.nom,
    required this.dataNaissance,
    required this.telephone,
    required this.sexe,
    required this.createur,
    required this.dateAdhesion,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'groupeId': groupeId,
      'cycleId': cycleId,
      'prenom': prenom,
      'nom': nom,
      'telephone': telephone,
      'sexe': sexe,
      'dataNaissance': dataNaissance.toIso8601String(),
      'createur':createur,
      'dateAdhesion': dateAdhesion.toIso8601String(),
    };
  }

  factory MembreModel.fromMap(Map<String, dynamic> map) {
    return MembreModel(
      id: map['id'],
      groupeId: map['groupeId'],
      cycleId: map['cycleId'],
      prenom: map['prenom'],
      nom: map['nom'],
      telephone: map['telephone'],
      sexe: map['sexe'],
      dataNaissance: DateTime.parse(map['dataNaissance']),
      createur:map['createur'],
      dateAdhesion: DateTime.parse(map['dateAdhesion']),
    );
  }
}
