import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:datas_collection/features/groupes/data/models/regles_model.dart';

class Groupe {
  final String id;
  final String nom;
  final String village;
  final String commune;
  final String departement;
  final String cluster;
  final String email;
  final String nomPresident;
  final String telephonePresident;
  final String nomSecretaire;
  final String telephoneSecretaire;
  final Regles regles;
  final String creatorId;
  final String createurNom;
  final DateTime dateCreation;

  Groupe({
    required this.id,
    required this.nom,
    required this.village,
    required this.commune,
    required this.departement,
    required this.regles,
    required this.cluster,
    required this.nomPresident,
    required this.telephonePresident,
    required this.nomSecretaire,
    required this.telephoneSecretaire,
    required this.email,
    required this.creatorId,
    required this.createurNom,
    required this.dateCreation,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nom': nom,
      'village': village,
      'commune': commune,
      'email': email,
      'departement': departement,
      'cluster': cluster,
      'nomPresident': nomPresident,
      'telephonePresident': telephonePresident,
      'nomSecretaire': nomSecretaire,
      'telephoneSecretaire': telephoneSecretaire,
      'creatorId': creatorId,
      'createurNom': createurNom,
      'dateCreation': dateCreation.toIso8601String(),
      'regles': regles.toMap(),
    };
  }

  factory Groupe.fromDocument(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>? ?? {};
    return Groupe.fromFirestore(data, id: doc.id);
  }

  factory Groupe.fromFirestore(Map<String, dynamic> map, {String? id}) {
    return Groupe(
      id: id ?? _string(map['id']),
      nom: _string(map['nom'], fallback: 'Sans nom'),
      village: _string(map['village']),
      commune: _string(map['commune']),
      email: _string(map['email']),
      departement: _string(map['departement']),
      cluster: _string(map['cluster']),
      nomPresident: _string(map['nomPresident']),
      telephonePresident: _string(map['telephonePresident']),
      regles: Regles.fromMap(map['regles'] ?? {}),

      nomSecretaire: _string(map['nomSecretaire']),
      telephoneSecretaire: _string(map['telephoneSecretaire']),
      creatorId: _string(map['creatorId'] ?? map['createurId']),
      createurNom: _string(map['createurNom']),
      dateCreation: _parseDate(map['dateCreation']),
    );
  }

  factory Groupe.fromMap(Map<String, dynamic> map, {String? id}) {
    return Groupe.fromFirestore(map, id: id);
  }

  static String _string(dynamic value, {String fallback = ''}) {
    if (value == null) return fallback;
    return value.toString();
  }

  static DateTime _parseDate(dynamic value) {
    if (value == null) return DateTime.now();
    if (value is Timestamp) return value.toDate();
    if (value is DateTime) return value;
    if (value is String && value.isNotEmpty) {
      try {
        return DateTime.parse(value);
      } catch (_) {
        return DateTime.now();
      }
    }
    return DateTime.now();
  }
}
