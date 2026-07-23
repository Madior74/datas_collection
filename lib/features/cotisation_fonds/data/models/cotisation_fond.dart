
import 'package:cloud_firestore/cloud_firestore.dart';

class CotisationFond {
  final String? id;
  final String fondId;         
  final String membreId;       
  final String reunionId;       
  final String cycleId;         
  final String groupeId;        
  final double montant;         
  final String status;          
  final DateTime dateCotisation;

  CotisationFond({
    this.id,
    required this.fondId,
    required this.membreId,
    required this.reunionId,
    required this.cycleId,
    required this.groupeId,
    required this.montant,
    this.status = 'paye',
    required this.dateCotisation,
  });

  Map<String, dynamic> toMap() => {
    'fondId': fondId,
    'membreId': membreId,
    'reunionId': reunionId,
    'cycleId': cycleId,
    'groupeId': groupeId,
    'montant': montant,
    'status': status,
    'dateCotisation': FieldValue.serverTimestamp(),
  };
  CotisationFond copyWith({
    String? id,
    String? fondId,
    String? membreId,
    String? reunionId,
    String? cycleId,
    String? groupeId,
    double? montant,
    DateTime? dateCotisation,
    String? status,
  }) {
    return CotisationFond(
      id: id ?? this.id,
      fondId: fondId ?? this.fondId,
      membreId: membreId ?? this.membreId,
      reunionId: reunionId ?? this.reunionId,
      cycleId: cycleId ?? this.cycleId,
      groupeId: groupeId ?? this.groupeId,
      montant: montant ?? this.montant,
      dateCotisation: dateCotisation ?? this.dateCotisation,
      status: status ?? this.status,
    );
  }
  factory CotisationFond.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return CotisationFond(
      id: doc.id,
      fondId: data['fondId'] ?? '',
      membreId: data['membreId'] ?? '',
      reunionId: data['reunionId'] ?? '',
      cycleId: data['cycleId'] ?? '',
      groupeId: data['groupeId'] ?? '',
      montant: (data['montant'] ?? 0).toDouble(),
      status: data['status'] ?? 'paye',
      dateCotisation: (data['dateCotisation'] as Timestamp).toDate(),
    );
  }
}