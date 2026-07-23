import 'package:cloud_firestore/cloud_firestore.dart';

class CycleFirestoreDts {
  final FirebaseFirestore firebaseFirestore;

  CycleFirestoreDts({required this.firebaseFirestore});

  CollectionReference<Map<String, dynamic>> cycleRef(
    String groupeId,
  ) {
    return firebaseFirestore
        .collection('groupes')
        .doc(groupeId)
        .collection('cycles');
  }
}
