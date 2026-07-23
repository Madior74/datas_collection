import 'package:cloud_firestore/cloud_firestore.dart';

class EpargneFirestoreDatasource {
  final FirebaseFirestore firebaseFirestore;

  EpargneFirestoreDatasource({required this.firebaseFirestore});

  CollectionReference<Map<String, dynamic>> epargnesRef(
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
        .collection('epargnes');
  }
}
