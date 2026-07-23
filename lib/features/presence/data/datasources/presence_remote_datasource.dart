import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:datas_collection/features/membres/data/models/membre_model.dart';
import 'package:datas_collection/features/presence/data/datasources/presence_firestore_datasource.dart';
import 'package:datas_collection/features/presence/data/models/presence_model.dart';
import 'package:firebase_core/firebase_core.dart';

class PresenceRemoteDatasource {
  final PresenceFirestoreDatasource datasource;

  PresenceRemoteDatasource({required this.datasource});

  // Initialiser la liste de présence avec tous les membres du groupe (par défaut absent)
  Future<void> initPresences(
    String groupeId,
    String cycleId,
    String reunionId,
    List<MembreModel> membres,
  ) async {
    final batch = datasource.firestore.batch();
    for (final m in membres) {
      final ref = datasource
          .presencesRef(groupeId, cycleId, reunionId)
          .doc(m.id);
      batch.set(
        ref,
        PresenceModel(
          membreId: m.id,
          nomMembre: m.nom,
          prenomMembre: m.prenom,
          reunionId: reunionId,
          present: false,
        ).toMap(),
      );
    }
    await batch.commit();
  }

  // Définir la présence d'un membre
  Future<void> setPresence(
    String groupeId,
    String cycleId,
    String reunionId,
    PresenceModel presence,
  ) async {
    await datasource
        .presencesRef(groupeId, cycleId, reunionId)
        .doc(presence.membreId)
        .set(presence.toMap());
  }

  // Mettre à jour la présence d'un membre
  Future<void> updatePresence(
    String groupeId,
    String cycleId,
    String reunionId,
    String membreId,
    bool present,
    String nomMembre,
    String prenomMembre, {
    String? motifAbsence,
  }) async {
    final presence = PresenceModel(
      membreId: membreId,
      nomMembre: nomMembre,
      prenomMembre: prenomMembre,
      reunionId: reunionId,
      present: present,
      motifAbsence: present ? null : motifAbsence,
    );
    await setPresence(groupeId, cycleId, reunionId, presence);
  }

  // Obtenir les présences en streaming
  Future<List<PresenceModel>> getPresencesByReunionId(
 
    String reunionId,
  ) async {
    final snapshot = await FirebaseFirestore.instance
        .collectionGroup('presences')
        .where('reunionId', isEqualTo: reunionId)
        .get();

    return Future.value(
      snapshot.docs.map((doc) => PresenceModel.fromMap(doc.data())).toList(),
    );
  }

  // Obtenir une présence spécifique
  Future<PresenceModel?> getPresence(
    String groupeId,
    String cycleId,
    String reunionId,
    String membreId,
  ) async {
    final doc = await datasource
        .presencesRef(groupeId, cycleId, reunionId)
        .doc(membreId)
        .get();

    if (doc.exists) {
      return PresenceModel.fromMap(doc.data()!);
    }
    return null;
  }

  // Obtenir tous les membres présents
  Future<List<String>> getPresentMembers(
    String groupeId,
    String cycleId,
    String reunionId,
  ) async {
    final query = await datasource
        .presencesRef(groupeId, cycleId, reunionId)
        .where('present', isEqualTo: true)
        .get();

    return query.docs.map((doc) => doc.data()['membreId'] as String).toList();
  }

  // Supprimer toutes les présences d'une réunion
  Future<void> deleteAllPresences(
    String groupeId,
    String cycleId,
    String reunionId,
  ) async {
    final snapshot = await datasource
        .presencesRef(groupeId, cycleId, reunionId)
        .get();

    final batch = datasource.firestore.batch();
    for (final doc in snapshot.docs) {
      batch.delete(doc.reference);
    }
    await batch.commit();
  }

  // Supprimer une présence spécifique
  Future<void> deletePresence(
    String groupeId,
    String cycleId,
    String reunionId,
    String membreId,
  ) async {
    await datasource
        .presencesRef(groupeId, cycleId, reunionId)
        .doc(membreId)
        .delete();
  }

  Future<int> getPresenceCount(
    String groupeId,
    String cycleId,
    String reunionId,
  ) async {
    final snapshot = await datasource
        .presencesRef(groupeId, cycleId, reunionId)
        .where('present', isEqualTo: true)
        .get();
    return snapshot.docs.length;
  }
}
