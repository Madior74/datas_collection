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
    };
  }

  factory ReunionModel.fromFirestore(Map<String, dynamic> map, {String? id}) {
    return ReunionModel(
      id: id ?? _string(map['id']),
      userCluster: _string(map['userCluster']),
      nomGroupe: _string(map['nomGroupe']),
      groupeId: _string(map['groupeId']),
      cycleId: _string(map['cycleId']),
      type: TypeReunion.values.firstWhere(
        (e) => e.name == _string(map['type']),
      ),
      date: _dateTimeFromValue(map['date']),
      description: _string(map['description']),
      createdAt: _dateTimeFromValue(map['createdAt']),
      dateCreationGroupe: _dateTimeFromValue(map['dateCreationGroupe']),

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

  static String _string(dynamic value, {String fallback = ''}) {
    if (value == null) return fallback;
    return value.toString();
  }
}
