import 'package:equatable/equatable.dart';

class Regles extends Equatable {
  final double montantEpargneMinParReunion;
  final double tauxInteretPret; // en pourcentage (ex: 5 pour 5%)

  const Regles({
    required this.montantEpargneMinParReunion,
    required this.tauxInteretPret,
  });

  factory Regles.fromMap(Map<String, dynamic> map) {
    return Regles(
      montantEpargneMinParReunion: (map['montantEpargneMinParReunion'] ?? 0).toDouble(),
      tauxInteretPret: (map['tauxInteretPret'] ?? 0).toDouble(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'montantEpargneMinParReunion': montantEpargneMinParReunion,
      'tauxInteretPret': tauxInteretPret,
    };
  }

  Regles copyWith({
    double? montantEpargneMinParReunion,
    double? tauxInteretPret,
  }) {
    return Regles(
      montantEpargneMinParReunion:
          montantEpargneMinParReunion ?? this.montantEpargneMinParReunion,
      tauxInteretPret: tauxInteretPret ?? this.tauxInteretPret,
    );
  }

  @override
  List<Object?> get props => [montantEpargneMinParReunion, tauxInteretPret];
}