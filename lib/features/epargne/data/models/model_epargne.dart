import 'package:cloud_firestore/cloud_firestore.dart';

class ModelEpargne {
  final String id;
  final String reunionId;
  final String cycleId;
  final String membreId;
  final String groupeId;


  final double montant;
  final DateTime createdAt;

  ModelEpargne({
    required this.id,
    required this.reunionId,
    required this.membreId,
    required this.groupeId,
    required this.cycleId,
    required this.montant,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'reunionId': reunionId,
      'membreId': membreId,
      'groupeId': groupeId,
      'cycleId': cycleId,
      'montant': montant,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory ModelEpargne.FromFirestore(Map<String, dynamic> map, {String? id}) {
    return ModelEpargne(
      id: id ?? _string(map['id']),
      reunionId: _string(map['reunionId']),
      cycleId: _string(map['cycleId']),
      groupeId: _string(map['groupeId']),
      membreId: _string(map['membreId']),
      montant: map['montant'],
      createdAt: _dateTimeFromValue(map['createdAt']),
    );
  }

  factory ModelEpargne.fromMap(Map<String, dynamic> map) {
    return ModelEpargne(
      id: map['id'],
      reunionId: map['reunionId'],
      groupeId: map['groupeId'],
      membreId: map['membreId'],
      cycleId: map['cycleId'],
      montant: map['montant'],
      createdAt: _dateTimeFromValue(map['createdAt']),
    );
  }
  static DateTime _dateTimeFromValue(dynamic value) {
    if (value is Timestamp) return value.toDate();
    if (value is DateTime) return value;
    return DateTime.parse(_string(value));
  }

  static String _string(dynamic value, {String fallback = ''}) {
    if (value == null) return fallback;
    return value.toString();
  }
}
