import 'package:cloud_firestore/cloud_firestore.dart';

class CotisationFondsFirestoreDts {
  final FirebaseFirestore firestore;

  CotisationFondsFirestoreDts({required this.firestore});

  CollectionReference<Map<String, dynamic>> cotisationsRef(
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
        .collection('cotisationsFonds');
  }
}
