import 'package:cloud_firestore/cloud_firestore.dart';

class CreditFirestoreDatasource {
  final FirebaseFirestore firebaseFirestore;

  CreditFirestoreDatasource({required this.firebaseFirestore});

  CollectionReference<Map<String, dynamic>> creditsRef(
    String groupeId,
    String cycleId,
    String reunionId,
  ) {
    return firebaseFirestore
        .collection('groupes')
        .doc(groupeId)
        .collection('cycles')
        .doc(cycleId)
        .collection('reunions')
        .doc(reunionId)
        .collection('credits');
  }
}
