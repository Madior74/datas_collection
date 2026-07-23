import 'package:cloud_firestore/cloud_firestore.dart';

class FondSocialFirestoreDatasource {
  final FirebaseFirestore firestore;

  FondSocialFirestoreDatasource(this.firestore);

  CollectionReference<Map<String, dynamic>> fondsSociauxRef(
    String groupeId,
    String cycleId,
  ) {
    return firestore
        .collection('groupes')
        .doc(groupeId)
        .collection('cycles')
        .doc(cycleId)
        .collection('fondsSociaux');
  }

}
