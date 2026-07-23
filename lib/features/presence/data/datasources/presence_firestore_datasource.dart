import 'package:cloud_firestore/cloud_firestore.dart';

class PresenceFirestoreDatasource {
  final FirebaseFirestore firestore;

  PresenceFirestoreDatasource({required this.firestore});

  CollectionReference<Map<String, dynamic>> presencesRef(
    String groupeId,
    String cycleId,
    String reunionId,
    
  ) {
    return firestore
        .collection('groupes')
        .doc(groupeId)
        .collection('cycles')
        .doc(cycleId)
        .collection('reunions')
        .doc(reunionId)
        .collection('presences');
  }


}
