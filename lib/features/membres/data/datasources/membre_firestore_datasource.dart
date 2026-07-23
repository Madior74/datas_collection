import 'package:cloud_firestore/cloud_firestore.dart';

class MembreFirestoreDatasource {
  final FirebaseFirestore firestore;

  MembreFirestoreDatasource( this.firestore);

  CollectionReference<Map<String, dynamic>> membresRef(
    String groupeId,
    String cycleId,
  ) {
    return firestore
        .collection('groupes')
        .doc(groupeId)
        .collection('cycles')
        .doc(cycleId)
        .collection('membres');
  }
}
