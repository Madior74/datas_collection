import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:datas_collection/core/exceptions/app_exceptions.dart';
import 'package:datas_collection/features/fond_soecial/data/datasources/fond_social_firestore_dts.dart';
import 'package:datas_collection/features/fond_soecial/data/models/fond_special_model.dart';

class FondSocialRemoteDatasource {
  final FondSocialFirestoreDatasource datasource;

  FondSocialRemoteDatasource({required this.datasource});

  // Créer un fond social
  Future<FondSocial> createFond(
    String groupeId,
    String cycleId,
    FondSocial fond,
  ) async {
    try {
      final docRef = datasource.fondsSociauxRef(groupeId, cycleId).doc();
      final now = DateTime.now();
      final fondWithId = fond.copyWith(id: docRef.id, dateCreation: now);
      await docRef.set(fondWithId.toMap());
      return fondWithId;
    } catch (e) {
      throw MyFirebaseException(
        message: 'Erreur lors de la création du fond: $e',
      );
    }
  }

  // Récupérer tous les fonds d'un groupe
  Future<List<FondSocial>> getFondsByGroupe(
    String groupeId,
    String cycleId,
  ) async {
    try {
      final snapshot = await datasource
          .fondsSociauxRef(groupeId, cycleId)
          // .where('actif', isEqualTo: true)
          .orderBy('dateCreation', descending: true)
          .get();

      return snapshot.docs.map((doc) => FondSocial.fromFirestore(doc)).toList();
    } catch (e) {
      print('Erreur lors du chargement des fonds: $e');
      throw MyFirebaseException(
        message: 'Erreur lors du chargement des fonds: $e',
      );
    }
  }

  // Récupérer les fonds obligatoires d'un groupe
  Future<List<FondSocial>> getFondsObligatoires(
    String groupeId,
    String cycleId,
  ) async {
    try {
      final snapshot = await datasource
          .fondsSociauxRef(groupeId, cycleId)
          // .where('estObligatoire', isEqualTo: true)
          // .where('actif', isEqualTo: true)
          .get();

      return snapshot.docs.map((doc) => FondSocial.fromFirestore(doc)).toList();
    } catch (e) {
      throw MyFirebaseException(
        message: 'Erreur lors du chargement des fonds obligatoires: $e',
      );
    }
  }

  // Mettre à jour un fond social
  Future<void> updateFond(
    String groupeId,
    String fondId,
    String cycleId,
    Map<String, dynamic> data,
  ) async {
    try {
      await datasource
          .fondsSociauxRef(groupeId, cycleId)
          .doc(fondId)
          .update(data);
    } catch (e) {
      throw MyFirebaseException(
        message: 'Erreur lors de la mise à jour du fond: $e',
      );
    }
  }

  // Supprimer un fond social (soft delete)
  Future<void> deleteFond(
    String groupeId,
    String cycleId,
    String fondId,
  ) async {
    try {
      await datasource.fondsSociauxRef(groupeId, cycleId).doc(fondId).update({
        'actif': false,
      });
    } catch (e) {
      throw MyFirebaseException(
        message: 'Erreur lors de la suppression du fond: $e',
      );
    }
  }

  // Récupérer tous les fonds (collectionGroup) filtrés selon le rôle
  Future<List<FondSocial>> getAllFonds({
    String? cluster,
    String? email,
  }) async {
    try {
      Query<Map<String, dynamic>> query =
          datasource.firestore.collectionGroup('fondsSociaux');

      if (cluster != null && cluster.isNotEmpty) {
        query = query.where('cluster', isEqualTo: cluster);
      } else if (email != null && email.isNotEmpty) {
        query = query.where('userEmail', isEqualTo: email);
      }

      final snapshot = await query.get();
      return snapshot.docs.map((doc) => FondSocial.fromFirestore(doc)).toList();
    } catch (e) {
      throw MyFirebaseException(
        message: 'Erreur lors du chargement global des fonds: $e',
      );
    }
  }

}
