import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:datas_collection/features/credit/data/datasources/credit_firestore_datasource.dart';
import 'package:datas_collection/features/credit/data/models/model_credit.dart';
import 'package:datas_collection/features/credit/data/models/statut_credit.dart';

class CreditRemoteDatasource {
  final CreditFirestoreDatasource datasource;
  final FirebaseFirestore firestore;

  CreditRemoteDatasource({required this.datasource, required this.firestore});

  Future<void> createCredit(
    String groupeId,
    String cycleId,
    String reunionId,
    ModelCredit credit,
  ) async {
    await datasource
        .creditsRef(groupeId, cycleId, reunionId)
        .doc(credit.id)
        .set(credit.toMap());
  }

  Future<void> deleteAllCredits(
    String groupeId,
    String cycleId,
    String reunionId,
  ) async {
    try {
      final snapshots = await datasource
          .creditsRef(groupeId, cycleId, reunionId)
          .get();
      final batch = firestore.batch();
      for (final doc in snapshots.docs) {
        batch.delete(doc.reference);
      }
      await batch.commit();
    } catch (e) {
      print("Erreur lors de la suppression des crédits: $e");
    }
  }

  Future<List<ModelCredit>> getCreditsByGroupeCycleReunion(
    String groupeId,
    String cycleId,
    String reunionId,
  ) async {
    try {
      final snapshots = await datasource
          .creditsRef(groupeId, cycleId, reunionId)
          .get();
      return Future.value(
        snapshots.docs.map((doc) => ModelCredit.fromMap(doc.data())).toList(),
      );
    } catch (e) {
      print("loadCreditByGroupeCycleReunion Erreur $e");
      rethrow;
    }
  }

  Future<List<ModelCredit>> getCreditsByMembre(
    String groupeId,
    String cycleId,
    String membreId,
  ) async {
    final snapshots = await firestore
        .collectionGroup('credits')
        .where('groupeId', isEqualTo: groupeId)
        .where('cycleId', isEqualTo: cycleId)
        .where('membreId', isEqualTo: membreId)
        .get();
    return Future.value(
      snapshots.docs.map((doc) => ModelCredit.fromMap(doc.data())).toList(),
    );
  }

  //credit By id
  Future<dynamic> getCreditById(
    String groupeId,
    String cycleId,
    String reunionId,
    String creditId,
  ) async {
    return datasource
        .creditsRef(groupeId, cycleId, reunionId)
        .doc(creditId)
        .get();
  }

  Future<void> updateMontantRestantEtStatut(
    String groupeId,
    String cycleId,
    String reunionId,
    String creditId,
    double montantRestant,
    StatutCredit statut,
  ) async {
    await datasource
        .creditsRef(groupeId, cycleId, reunionId)
        .doc(creditId)
        .update({"montantRestant": montantRestant, "statut": statut.name});
  }

  //get credit by only reunion
  Future<List<ModelCredit>> getCreditsByOnlyReunion(String reunionId) async {
    final snapshots = await firestore
        .collectionGroup('credits')
        .where('reunionId', isEqualTo: reunionId)
        .get();
    return Future.value(
      snapshots.docs.map((doc) => ModelCredit.fromMap(doc.data())).toList(),
    );
  }
}
