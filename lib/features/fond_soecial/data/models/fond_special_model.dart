// models/fonds/fond_social_model.dart
import 'package:cloud_firestore/cloud_firestore.dart';

class FondSocial {
  final String? id;
  final String groupeId;
  final String cycleId;
  final String nom;
  final String description;
  final double montantObligatoire;
  final bool estObligatoire;
  final bool actif;
  final String creePar;
  final DateTime dateCreation;

  FondSocial({
    this.id,
    required this.groupeId,
    required this.cycleId,
    required this.nom,
    this.description = '',
    required this.montantObligatoire,
    this.estObligatoire = true,
    this.actif = true,
    required this.creePar,
    required this.dateCreation,
  });

  factory FondSocial.fromFirestore(DocumentSnapshot doc) {
    final data = (doc.data() as Map<String, dynamic>?) ?? {};
    String asString(dynamic value) => value?.toString() ?? '';
    double asDouble(dynamic value) {
      if (value == null) return 0.0;
      if (value is num) return value.toDouble();
      return double.tryParse(value.toString()) ?? 0.0;
    }

    final dynamic rawDate = data['dateCreation'];
    final DateTime dateCreation = rawDate is Timestamp
        ? rawDate.toDate()
        : (rawDate is String
            ? DateTime.tryParse(rawDate) ?? DateTime.now()
            : DateTime.now());

    return FondSocial(
      id: doc.id,
      groupeId: asString(data['groupeId']),
      cycleId: asString(data['cycleId']),
      nom: asString(data['nom']),
      description: asString(data['description']),
      montantObligatoire: asDouble(data['montantObligatoire']),
      estObligatoire: data['estObligatoire'] ?? true,
      actif: data['actif'] ?? true,
      creePar: asString(data['creePar']),
      dateCreation: dateCreation,
    );
  }

  FondSocial copyWith({
    String? id,
    String? groupeId,
    String? cycleId,
    String? nom,
    String? description,
    double? montantObligatoire,
    bool? estObligatoire,
    bool? actif,
    String? creePar,
    DateTime? dateCreation,
  }) {
    return FondSocial(
      id: id ?? this.id,
      groupeId: groupeId ?? this.groupeId,
      cycleId: cycleId ?? this.cycleId,
      nom: nom ?? this.nom,
      description: description ?? this.description,
      montantObligatoire: montantObligatoire ?? this.montantObligatoire,
      estObligatoire: estObligatoire ?? this.estObligatoire,
      actif: actif ?? this.actif,
      creePar: creePar ?? this.creePar,
      dateCreation: dateCreation ?? this.dateCreation,
    );
  }


  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nom': nom,
      'groupeId': groupeId,
      'description': description,
      'montantObligatoire': montantObligatoire,
      'estObligatoire': estObligatoire,
      'actif': actif,
      'creePar': creePar,
      'dateCreation': dateCreation.toIso8601String(),
    };
  }

 
}
