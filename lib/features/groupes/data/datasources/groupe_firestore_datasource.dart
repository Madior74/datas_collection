import 'package:cloud_firestore/cloud_firestore.dart';

class GroupeFirestoreDatasource {
  final FirebaseFirestore firestore;

  GroupeFirestoreDatasource(
    this.firestore,
  );

  CollectionReference<Map<String, dynamic>>
  get groupesRef =>
      firestore.collection('groupes');
}  