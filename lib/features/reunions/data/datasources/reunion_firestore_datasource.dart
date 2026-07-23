import 'package:cloud_firestore/cloud_firestore.dart';

class ReunionFirestoreDatasource {
  final FirebaseFirestore firestore;

  ReunionFirestoreDatasource(this.firestore);

  CollectionReference<Map<String, dynamic>> reunionsRef(
    String groupeId,
    String cycleId,
  ) {
    return firestore
        .collection('groupes')
        .doc(groupeId)
        .collection('cycles')
        .doc(cycleId)
        .collection('reunions');
  }
}
