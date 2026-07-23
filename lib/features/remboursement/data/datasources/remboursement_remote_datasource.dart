import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:datas_collection/features/credit/data/datasources/credit_firestore_datasource.dart';
import 'package:datas_collection/features/credit/data/datasources/credit_remote_datasource.dart';
import 'package:datas_collection/features/remboursement/data/datasources/remboursement_firestore_datasource.dart';
import 'package:datas_collection/features/remboursement/data/models/model_remboursement.dart';

class RemboursementRemoteDatasource {
  final RemboursementFirestoreDatasource datasource;
  final CreditRemoteDatasource creditRemoteDatasource;
  final FirebaseFirestore firestore;

  RemboursementRemoteDatasource({
    required this.datasource,
    required this.firestore, required this.creditRemoteDatasource,
  });

  Future<void> createRemboursement(
    String groupeId,
    String cycleId,
    String reunionId,
    String creditId,
    ModelRemboursement remboursement,
  ) async {
    await datasource
        .remboursementsRef(groupeId, cycleId, reunionId, creditId)
        .doc(remboursement.id)
        .set(remboursement.toMap());
  }

  Future<List<ModelRemboursement>> getRemboursementsByCredit(
    String groupeId,
    String cycleId,
    String reunionId,
    String creditId,
  ) async {
    final snapshots = await datasource
        .remboursementsRef(groupeId, cycleId, reunionId, creditId)
        .orderBy('dateRemboursement', descending: false)
        .get();
    return snapshots.docs
        .map((doc) => ModelRemboursement.fromMap(doc.data()))
        .toList();
  }

  Future<List<ModelRemboursement>> getRemboursementsByReunion(
    String groupeId,
    String cycleId,
    String reunionId,
  ) async {
    final snapshots = await firestore
        .collectionGroup('remboursements')
        .where('groupeId', isEqualTo: groupeId)
        .where('cycleId', isEqualTo: cycleId)
        .where('reunionId', isEqualTo: reunionId)
        .orderBy('dateRemboursement', descending: false)
        .get();
    return snapshots.docs
        .map((doc) => ModelRemboursement.fromMap(doc.data()))
        .toList();
  }

  Future<List<ModelRemboursement>> getRemboursementsByMembre(
    String groupeId,
    String cycleId,
    String membreId,
  ) async {
    final snapshots = await firestore
        .collectionGroup('remboursements')
        .where('groupeId', isEqualTo: groupeId)
        .where('cycleId', isEqualTo: cycleId)
        .where('membreId', isEqualTo: membreId)
        .orderBy('dateRemboursement', descending: true)
        .get();
    return snapshots.docs
        .map((doc) => ModelRemboursement.fromMap(doc.data()))
        .toList();
  }

  Future<void> deleteRemboursement(
    String groupeId,
    String cycleId,
    String reunionId,
    String creditId,
    String remboursementId,
  ) async {
    await datasource
        .remboursementsRef(groupeId, cycleId, reunionId, creditId)
        .doc(remboursementId)
        .delete();
  }

  //delete all remboursements
  Future<void> deleteAllRemboursements(
    String groupeId,
    String cycleId,
    String reunionId,
  ) async {
    final credits = await creditRemoteDatasource.datasource
        .creditsRef(groupeId, cycleId, reunionId)
        .get();

    final batch = firestore.batch();

    for (final credit in credits.docs) {
      final remboursements = await datasource
          .remboursementsRef(groupeId, cycleId, reunionId, credit.id)
          .get();

      for (final remboursement in remboursements.docs) {
        batch.delete(remboursement.reference);
      }
    }

    await batch.commit();
  }

  // Future<void> effectuerRemboursement(
  //   String groupeId,
  //   String cycleId,
  //   String reunionId,
  //   String creditId,
  //   ModelRemboursement remboursement,
  // ) async {
  //   final creditFirestoreDatasource = CreditFirestoreDatasource(
  //     firebaseFirestore: firestore,
  //   );

  //   final creditRef = creditFirestoreDatasource
  //       .creditsRef(groupeId, cycleId, reunionId)
  //       .doc(creditId);

  //   final remboursementRef = datasource
  //       .remboursementsRef(groupeId, cycleId, reunionId, creditId)
  //       .doc(remboursement.id);
  // }
}
