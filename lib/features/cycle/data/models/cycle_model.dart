import 'package:cloud_firestore/cloud_firestore.dart';

class Cycle {
  final String id;
  final bool actif;
  final String groupeId;
  final int numeroCycle;
  final int part;
  final DateTime dateCreation;
  final String createurNom;
  final String createurEmail;
  final String creatorId;

  Cycle({
    required this.actif,
    required this.part,
    required this.dateCreation,
    required this.createurNom,
    required this.createurEmail,
    required this.creatorId,
    required this.id,
    required this.groupeId,
    required this.numeroCycle,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'groupeId': groupeId,

      'numeroCycle': numeroCycle,
      'actif': actif,
      'part': part,
      'dateCreation': dateCreation.toIso8601String(),
      'createurNom': createurNom,
      'createurEmail': createurEmail,
      'creatorId': creatorId,
    };
  }

  factory Cycle.fromMap(Map<String, dynamic> map) {
    return Cycle(
      id: _string(map['id']),
      
      groupeId: _string(map['groupeId']),
      actif: map['actif'] ?? false,
      part: map['part'] ?? 0,
      dateCreation: _parseDate(map['dateCreation']),
      createurNom: _string(map['createurNom']),
      createurEmail: _string(map['createurEmail']),
      numeroCycle: map['numeroCycle'],
      creatorId: _string(map['creatorId']),
    );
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
