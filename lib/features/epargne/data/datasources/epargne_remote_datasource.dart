import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:datas_collection/features/epargne/data/datasources/epargne_firestore_datasource.dart';
import 'package:datas_collection/features/epargne/data/models/model_epargne.dart';

class EpargneRemoteDatasource {
  final EpargneFirestoreDatasource datasource;
  final FirebaseFirestore firestore;

  EpargneRemoteDatasource({required this.datasource, required this.firestore});

  //nouvelle Epargne
  Future<void> createPargne(
    String groupeId,
    String cycleId,
    String reunionId,
    ModelEpargne epargne,
  ) async {
    await datasource
        .epargnesRef(groupeId, cycleId, reunionId)
        .doc(epargne.id)
        .set(epargne.toMap());
  }

  //get Epargne
  Future<List<ModelEpargne>> getEpargnesByReunion(
    String groupeId,
    String cycleId,
    String reunionId,
  ) async {
    final snapshots = await datasource
        .epargnesRef(groupeId, cycleId, reunionId)
        .get();
    return snapshots.docs
        .map((doc) => ModelEpargne.fromMap(doc.data()))
        .toList();
  }

  Future<void> deleteAllEpargnes(
    String groupeId,
    String cycleId,
    String reunionId,
  ) async {
    final snapshots = await datasource
        .epargnesRef(groupeId, cycleId, reunionId)
        .get();
    final batch = firestore.batch();
    for (final doc in snapshots.docs) {
      batch.delete(doc.reference);
    }
    await batch.commit();
  }

  Future<List<ModelEpargne>> getEpargnesByGroupe(
    String groupeId,
    String cycleId,
    String reunionId,
  ) async {
    final snapshots = await datasource
        .epargnesRef(groupeId, cycleId, reunionId)
        .get();
    return Future.value(
      snapshots.docs.map((doc) => ModelEpargne.fromMap(doc.data())).toList(),
    );
  }

  Future<List<ModelEpargne>> getEpargnesByMembre(
    String groupeId,
    String cycleId,
    String membreId,
  ) async {
    final snapshots = await firestore
        .collection('groupes')
        .doc(groupeId)
        .collection('cycles')
        .doc(cycleId)
        .collection('epargnes')
        .where('membreId', isEqualTo: membreId)
        .get();
    return Future.value(
      snapshots.docs.map((doc) => ModelEpargne.fromMap(doc.data())).toList(),
    );
  }
}
