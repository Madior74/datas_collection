import 'package:cloud_firestore/cloud_firestore.dart';

class RemboursementFirestoreDatasource {
  final FirebaseFirestore firebaseFirestore;

  RemboursementFirestoreDatasource({required this.firebaseFirestore});

  CollectionReference<Map<String, dynamic>> remboursementsRef(
    String groupeId,
    String cycleId,
    String reunionId,
    String creditId,
  ) {
    return firebaseFirestore
        .collection('groupes')
        .doc(groupeId)
        .collection('cycles')
        .doc(cycleId)
        .collection('reunions')
        .doc(reunionId)
        .collection('credits')
        .doc(creditId)
        .collection('remboursements');
  }
}
