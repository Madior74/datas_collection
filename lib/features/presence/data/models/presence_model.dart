class PresenceModel {
  final String membreId;
  final String nomMembre;
  final String prenomMembre;
  final String reunionId;
  final bool present;
  final String? motifAbsence;

  PresenceModel({
    required this.membreId,
    required this.nomMembre,
    required this.prenomMembre,
    required this.reunionId,
    required this.present,
    this.motifAbsence,
  });

  Map<String, dynamic> toMap() {
    return {
      'membreId': membreId,
      'nomMembre': nomMembre,
      'prenomMembre': prenomMembre,
      'reunionId': reunionId,
      'present': present,
      'motifAbsence': motifAbsence,
    };
  }

  factory PresenceModel.fromMap(Map<String, dynamic> map) {
    return PresenceModel(
      membreId: map['membreId'],
      nomMembre: map['nomMembre'],
      prenomMembre: map['prenomMembre'],
      reunionId: map['reunionId'],
      present: map['present'] ?? false,
      motifAbsence: map['motifAbsence'],
    );
  }
}
