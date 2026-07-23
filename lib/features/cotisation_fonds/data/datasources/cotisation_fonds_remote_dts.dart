import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:datas_collection/core/exceptions/app_exceptions.dart';
import 'package:datas_collection/features/cotisation_fonds/data/datasources/cotisation_fonds_firestore_dts.dart';
import 'package:datas_collection/features/cotisation_fonds/data/models/cotisation_fond.dart';
import 'package:datas_collection/features/fond_soecial/data/datasources/fond_social_firestore_dts.dart';
import 'package:datas_collection/features/fond_soecial/data/datasources/fond_social_remote_dts.dart';

class CotisationFondsRemoteDts {
  final CotisationFondsFirestoreDts datasource;
  final FondSocialFirestoreDatasource fondsSocialdDtasource;
  final FondSocialRemoteDatasource fondsSocialRemoteDatasource;

  CotisationFondsRemoteDts({
    required this.datasource,
    required this.fondsSocialdDtasource,
    required this.fondsSocialRemoteDatasource,
  });

  // Générer les cotisations pour une réunion
  Future<List<CotisationFond>> genererCotisationsReunion({
    required String groupeId,
    required String cycleId,

    required String reunionId,
    required List<String> membresIds,
  }) async {
    try {
      final fonds = await fondsSocialRemoteDatasource.getFondsObligatoires(
        groupeId,
        cycleId,
      );
      if (fonds.isEmpty) return [];

      final cotisations = <CotisationFond>[];
      final batch = datasource.firestore.batch();

      for (final membreId in membresIds) {
        for (final fond in fonds) {
          final docRef = datasource
              .cotisationsRef(groupeId, cycleId, reunionId)
              .doc();
          final cotisation = CotisationFond(
            id: docRef.id,
            fondId: fond.id!,
            membreId: membreId,
            reunionId: reunionId,
            cycleId: cycleId,
            groupeId: groupeId,
            montant: fond.montantObligatoire,
            dateCotisation: DateTime.now(),
            status: 'paye',
          );
          batch.set(docRef, cotisation.toMap());
          cotisations.add(cotisation);
        }
      }

      await batch.commit();
      return cotisations;
    } catch (e) {
      throw MyFirebaseException(
        message: 'Erreur lors de la génération des cotisations: $e',
      );
    }
  }

  //Récupérer les cotisations d'une réunion
  Future<List<CotisationFond>> getCotisationsByReunion(
    String groupeId,
    String reunionId,
    String cycleId,
  ) async {
    try {
      final snapshot = await datasource
          .cotisationsRef(groupeId, reunionId, cycleId)
          .get();

      return snapshot.docs
          .map((doc) => CotisationFond.fromFirestore(doc))
          .toList();
    } catch (e) {
      throw MyFirebaseException(
        message: 'Erreur lors du chargement des Cotisations: $e',
      );
    }
  }

  // Mettre à jour le statut d'une cotisation
  Future<void> updateCotisationStatus({
    required String groupeId,
    required String reunionId,
    required String cycleId,
    required String cotisationId,
    required String status,
    String? motif,
  }) async {
    try {
      final data = <String, dynamic>{'status': status};
      if (motif != null) data['motifExoneration'] = motif;

      await datasource
          .cotisationsRef(groupeId, reunionId, cycleId)
          .doc(cotisationId)
          .update(data);
    } catch (e) {
      throw MyFirebaseException(
        message: 'Erreur lors de la mise à jour du statut: $e',
      );
    }
  }

  // Récupérer les cotisations par fond et par cycle
  Future<List<CotisationFond>> getCotisationsByFondEtCycle({
    required String groupeId,
    required String fondId,
    required String cycleId,
  }) async {
    try {
      final snapshot = await FirebaseFirestore.instance
          .collectionGroup('cotisationsFonds')
          .where('groupeId', isEqualTo: groupeId)
          .where('cycleId', isEqualTo: cycleId)
          .where('fondId', isEqualTo: fondId)
          .orderBy('dateCotisation', descending: true)
          .get();

      return snapshot.docs
          .map((doc) => CotisationFond.fromFirestore(doc))
          .toList();
    } catch (e) {
      print("Erreur $e ");
      throw MyFirebaseException(
        message: 'Erreur lors du chargement des cotisations: $e',
      );
    }
  }

  //delete all cotisations fonds
  Future<void> deleteAllCotisationFonds(
    String groupeId,
    String cycleId,
    String reunionId,
  ) async {
    final cfs = await datasource
        .cotisationsRef(groupeId, cycleId, reunionId)
        .get();
    final batch = FirebaseFirestore.instance.batch();
    for (final cf in cfs.docs) {
      batch.delete(cf.reference);
    }
    await batch.commit();
  }
}
