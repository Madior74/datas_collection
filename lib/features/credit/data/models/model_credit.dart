import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:datas_collection/features/credit/data/models/statut_credit.dart';

class ModelCredit {
  final String id;
  final String reunionId;
  final String cycleId;
  final String membreId;
  final String groupeId;
  final StatutCredit statut;
  final double montant;
  final double montantRestant;
  final String motif;
  final int benefice;
  final DateTime createdAt;

  ModelCredit({
    required this.id,
    required this.reunionId,
    required this.membreId,
    required this.groupeId,
    required this.cycleId,
    required this.statut,
    required this.montant,
    required this.montantRestant,
    required this.motif,
    required this.benefice,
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
      'benefice': benefice,
      'montantRestant': montantRestant,
      'statut': statut.name,
      'motif': motif,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory ModelCredit.FromFirestore(Map<String, dynamic> map, {String? id}) {
    return ModelCredit(
      id: id ?? _string(map['id']),
      reunionId: _string(map['reunionId']),
      cycleId: _string(map['cycleId']),
      groupeId: _string(map['groupeId']),
      membreId: _string(map['membreId']),
      statut: StatutCredit.values.byName(_string(map['statut'])),
      montant: map['montant'],
      benefice: map['benefice'],
      montantRestant: map['montantRestant'],
      motif: _string(map['motif']),
      createdAt: _dateTimeFromValue(map['createdAt']),
    );
  }

  factory ModelCredit.fromMap(Map<String, dynamic> map) {
    return ModelCredit(
      id: map['id'],
      reunionId: map['reunionId'],
      groupeId: map['groupeId'],
      statut: StatutCredit.values.byName(map['statut']),
      membreId: map['membreId'],
      cycleId: map['cycleId'],
      montant: _double(map['montant']),
      benefice: _int(map['benefice']),
      montantRestant: _double(map['montantRestant']),
      motif: map['motif'] ?? '',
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

  @override
  String toString() {
    return 'ModelCredit(id: $id, reunionId: $reunionId, cycleId: $cycleId, groupeId: $groupeId, membreId: $membreId, montant: $montant, motif: $motif, createdAt: $createdAt)';
  }

  static double _double(dynamic value) {
    if (value == null) return 0.0;
    if (value is num) return value.toDouble();
    return double.tryParse(value.toString()) ?? 0.0;
  }

  static int _int(dynamic value) {
    if (value == null) return 0;
    if (value is int) return value.toInt();
    return int.tryParse(value.toString()) ?? 0;
  }
}
