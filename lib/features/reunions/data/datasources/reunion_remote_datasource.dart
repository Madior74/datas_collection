import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:datas_collection/features/credit/data/datasources/credit_remote_datasource.dart';
import 'package:datas_collection/features/epargne/data/datasources/epargne_remote_datasource.dart';
import 'package:datas_collection/features/presence/data/datasources/presence_remote_datasource.dart';
import 'package:datas_collection/features/remboursement/data/datasources/remboursement_remote_datasource.dart';
import 'package:datas_collection/features/reunions/data/datasources/reunion_firestore_datasource.dart';
import 'package:datas_collection/features/reunions/data/models/reunion_model.dart';

class ReunionRemoteDatasource {
  final ReunionFirestoreDatasource datasource;
  final PresenceRemoteDatasource? presenceDatasource;
  final EpargneRemoteDatasource? epargneDatasource;
  final CreditRemoteDatasource? creditDatasource;
  final RemboursementRemoteDatasource remboursementRemoteDatasource;
  final FirebaseFirestore firestore;

  ReunionRemoteDatasource({
    required this.datasource,
    this.presenceDatasource,
    this.epargneDatasource,
    this.creditDatasource,
    required this.remboursementRemoteDatasource,
    required this.firestore,
  });

  //new reunion
  Future<void> createReunion(
    String groupeId,
    String cycleId,
    ReunionModel reunion,
  ) async {
    await datasource
        .reunionsRef(groupeId, cycleId)
        .doc(reunion.id)
        .set(reunion.toMap());
  }

  //List reunion
  Future<List<ReunionModel>> getReunionsByGroupe(
    String groupeId,
    String cycleId,
  ) async {
    final snapshot = await datasource.reunionsRef(groupeId, cycleId).get();
    return snapshot.docs
        .map((doc) => ReunionModel.fromMap(doc.data()))
        .toList();
  }

  //delete reunion with cascade
  Future<void> deleteReunion(
    String groupeId,
    String reunionId,
    String cycleId,
  ) async {
    final batch = firestore.batch();
    print("Suppression du réunion");

    // Suppression des présences
    try {
      print(" suppression des presences: ");
      if (presenceDatasource != null) {
        final presencesSnapshot = await presenceDatasource!.datasource
            .presencesRef(groupeId, cycleId, reunionId)
            .get();
        for (final doc in presencesSnapshot.docs) {
          batch.delete(doc.reference);
        }
      }
    } catch (e) {
      print("Erreur lors de la suppression des presences: $e");
    }

    // Suppression des épargnes
    try {
      print(" suppression des épargnes: ");
      if (epargneDatasource != null) {
        final epargnesSnapshot = await epargneDatasource!.datasource
            .epargnesRef(groupeId, cycleId, reunionId)
            .get();
        for (final doc in epargnesSnapshot.docs) {
          batch.delete(doc.reference);
        }
      }
    } catch (e) {
      print("Erreur lors de la suppression des epargnes: $e");
    }

    //Suppression des remboursements
    try {
      print(" suppression des remboursements: ");

      await remboursementRemoteDatasource.deleteAllRemboursements(
        groupeId,
        cycleId,
        reunionId,
      );
    } on Exception catch (e) {
      print("Erreur lors de la suppression des remboursements: $e");
    }

    try {
      print(" suppression des credits: ");
      if (creditDatasource != null) {
        await creditDatasource!.deleteAllCredits(groupeId, cycleId, reunionId);
      }
    } catch (e) {
      print("Erreur lors de la suppression des crédits: $e");
    }

    // Delete the reunion itself
    final reunionRef = datasource.reunionsRef(groupeId, cycleId).doc(reunionId);
    batch.delete(reunionRef);

    await batch.commit();
  }

  Future<dynamic> getReunionById(
    String groupeId,
    String reunionId,
    String cycleId,
  ) async {
    return datasource.reunionsRef(groupeId, cycleId).doc(reunionId).get();
  }
}
