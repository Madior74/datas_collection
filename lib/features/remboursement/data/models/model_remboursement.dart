import 'package:cloud_firestore/cloud_firestore.dart';

class ModelRemboursement {
  final String id;
  final String creditId;
  final String reunionId;
  final String cycleId;
  final String membreId;
  final String groupeId;

  final double montant;
  final DateTime dateRemboursement;
  final DateTime createdAt;

  ModelRemboursement({
    required this.id,
    required this.creditId,
    required this.reunionId,
    required this.membreId,
    required this.groupeId,
    required this.cycleId,
    required this.montant,
    required this.dateRemboursement,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'creditId': creditId,
      'reunionId': reunionId,
      'membreId': membreId,
      'groupeId': groupeId,
      'cycleId': cycleId,
      'montant': montant,
      'dateRemboursement': dateRemboursement.toIso8601String(),
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory ModelRemboursement.FromFirestore(
    Map<String, dynamic> map, {
    String? id,
  }) {
    return ModelRemboursement(
      id: id ?? _string(map['id']),
      creditId: _string(map['creditId']),
      reunionId: _string(map['reunionId']),
      cycleId: _string(map['cycleId']),
      groupeId: _string(map['groupeId']),
      membreId: _string(map['membreId']),
      montant: _double(map['montant']),
      dateRemboursement: _dateTimeFromValue(map['dateRemboursement']),
      createdAt: _dateTimeFromValue(map['createdAt']),
    );
  }

  factory ModelRemboursement.fromMap(Map<String, dynamic> map) {
    return ModelRemboursement(
      id: map['id'],
      creditId: map['creditId'],
      reunionId: map['reunionId'],
      groupeId: map['groupeId'],
      membreId: map['membreId'],
      cycleId: map['cycleId'],
      montant: _double(map['montant']),
      dateRemboursement: _dateTimeFromValue(map['dateRemboursement']),
      createdAt: _dateTimeFromValue(map['createdAt']),
    );
  }

  ModelRemboursement copyWith({
    String? id,
    String? creditId,
    String? reunionId,
    String? cycleId,
    String? membreId,
    String? groupeId,
    double? montant,
    DateTime? dateRemboursement,
    DateTime? createdAt,
  }) {
    return ModelRemboursement(
      id: id ?? this.id,
      creditId: creditId ?? this.creditId,
      reunionId: reunionId ?? this.reunionId,
      membreId: membreId ?? this.membreId,
      groupeId: groupeId ?? this.groupeId,
      cycleId: cycleId ?? this.cycleId,
      montant: montant ?? this.montant,
      dateRemboursement: dateRemboursement ?? this.dateRemboursement,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  static DateTime _dateTimeFromValue(dynamic value) {
    if (value is Timestamp) return value.toDate();
    if (value is DateTime) return value;
    return DateTime.parse(_string(value));
  }

  static double _double(dynamic value) {
    if (value is num) return value.toDouble();
    if (value == null) return 0.0;
    return double.tryParse(value.toString()) ?? 0.0;
  }

  static String _string(dynamic value, {String fallback = ''}) {
    if (value == null) return fallback;
    return value.toString();
  }

  @override
  String toString() {
    return 'ModelRemboursement(id: $id, creditId: $creditId, reunionId: $reunionId, cycleId: $cycleId, groupeId: $groupeId, membreId: $membreId, montant: $montant, dateRemboursement: $dateRemboursement, createdAt: $createdAt)';
  }
}
