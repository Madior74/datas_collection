import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:datas_collection/features/reunions/data/models/type_reunion.dart';

class ReunionModel {
  final String id;
  final String groupeId;
  final String cycleId;
  final String userEmail;
  final String nomGroupe;
  final String userCluster;
  final TypeReunion type;
  final DateTime date;
  final bool reponseS4T;
  final bool reponsePRM;
  final bool reponseEduFin;
  final bool reponseAGR;
  final String description;
  final DateTime createdAt;
  final DateTime dateCreationGroupe;

  ReunionModel({
    required this.id,
    required this.groupeId,
    required this.nomGroupe,
    required this.userCluster,
    required this.cycleId,
    required this.userEmail,
    required this.type,
    required this.date,
    required this.reponseS4T,
    required this.reponsePRM,
    required this.reponseEduFin,
    required this.reponseAGR,
    required this.description,
    required this.createdAt,
    required this.dateCreationGroupe,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'groupeId': groupeId,
      'cycleId': cycleId,
      'userEmail': userEmail,
      'nomGroupe': nomGroupe,
      'dateCreationGroupe': dateCreationGroupe,
      'type': type.name,
      'userCluster': userCluster,
      'date': date.toIso8601String(),
      'description': description,
      'createdAt': createdAt.toIso8601String(),
      'reponseS4T': reponseS4T,
      'reponsePRM': reponsePRM,
      'reponseEduFin': reponseEduFin,
      'reponseAGR': reponseAGR,
    };
  }

  factory ReunionModel.fromFirestore(Map<String, dynamic> map, {String? id}) {
    return ReunionModel(
      id: id ?? _string(map['id']),
      userCluster: _string(map['userCluster']),
      nomGroupe: _string(map['nomGroupe']),
      reponseAGR: _bool(map['reponseAGR']),
      reponseEduFin: _bool(map['reponseEduFin']),
      reponsePRM: _bool(map['reponsePRM']),
      groupeId: _string(map['groupeId']),
      cycleId: _string(map['cycleId']),
      type: TypeReunion.values.firstWhere(
        (e) => e.name == _string(map['type']),
      ),
      date: _dateTimeFromValue(map['date']),
      description: _string(map['description']),
      createdAt: _dateTimeFromValue(map['createdAt']),
      dateCreationGroupe: _dateTimeFromValue(map['dateCreationGroupe']),
      reponseS4T: _bool(map['reponseS4T']),

      userEmail: _string(map['userEmail']),
    );
  }

  static DateTime _dateTimeFromValue(dynamic value) {
    if (value is Timestamp) return value.toDate();
    if (value is DateTime) return value;
    return DateTime.parse(_string(value));
  }

  // factory ReunionModel.fromDocument(DocumentSnapshot doc){
  //   final data=doc.data() as Map<String,dynamic>? ?? {};
  //   return ReunionModel.fromFirestore(data,id:doc.id);
  // }

  factory ReunionModel.fromMap(Map<String, dynamic> map, {String? id}) {
    return ReunionModel.fromFirestore(map, id: id);
  }

  static bool _bool(dynamic value, {bool fallback = false}) {
    if (value == null) return fallback;
    if (value is bool) return value;
    if (value is String) {
      return value.toLowerCase() == 'true';
    }
    return value.toString() == 'true';
  }

  static String _string(dynamic value, {String fallback = ''}) {
    if (value == null) return fallback;
    return value.toString();
  }
}
