import 'package:cloud_firestore/cloud_firestore.dart' hide FirebaseException;
import 'package:datas_collection/core/exceptions/app_exceptions.dart';
import 'package:datas_collection/features/groupes/data/models/groupe_model.dart';

class GroupeRemoteDataSource {
  final FirebaseFirestore firestore;
  

  GroupeRemoteDataSource({required this.firestore});

  Future<bool> groupeExists({
    required String nom,
    required String village,
    required String cluster,
  }) async {
    final normalizedNom = nom.trim().toLowerCase();
    final normalizedVillage = village.trim().toLowerCase();

    final querySnapshot = await firestore
        .collection('groupes')
        .where('cluster', isEqualTo: cluster)
        .get();

    return querySnapshot.docs.any((doc) {
      final data = doc.data();
      final existingNom = (data['nom'] ?? '').toString().trim().toLowerCase();
      final existingVillage =
          (data['village'] ?? '').toString().trim().toLowerCase();
      return existingNom == normalizedNom && existingVillage == normalizedVillage;
    });
  }

  Future<String> createGroupe(Groupe groupe) async {
    try {
      final exists = await groupeExists(
        nom: groupe.nom,
        village: groupe.village,
        cluster: groupe.cluster,
      );

      if (exists) {
        throw DuplicateException(
          'Un groupe avec ce nom existe déjà dans ce village.',
        );
      }

      final docRef = firestore.collection('groupes').doc(groupe.id);
      await docRef.set(groupe.toMap());
      return groupe.id;
    } on DuplicateException {
      rethrow;
    } catch (e) {
      throw MyFirebaseException(
        message: 'Erreur lors de la création du groupe: $e',
      );
    }
  }


  Future<List<Groupe>> getGroupesByCreateur(String createurId) async {
    try {
      final querySnapshot = await firestore
          .collection('groupes')
          .where('creatorId', isEqualTo: createurId)
          .orderBy('dateCreation', descending: true)
          .get();

      return querySnapshot.docs
          .map((doc) => Groupe.fromDocument(doc))
          .toList();
    } catch (e) {
      throw MyFirebaseException(
        message: 'Erreur lors du chargement des groupes: $e',
      );
    }
  }

  Future<Groupe> getGroupeById(String groupeId) async {
    try {
      final doc = await firestore.collection('groupes').doc(groupeId).get();

      if (!doc.exists) {
        throw NotFoundException('Groupe non trouvé');
      }

      return Groupe.fromDocument(doc);
    } catch (e) {
      throw MyFirebaseException(
        message: 'Erreur lors du chargement du groupe: $e',
      );
    }
  }

  Future<void> updateGroupe(Groupe groupe) async {
    try {
      await firestore
          .collection('groupes')
          .doc(groupe.id)
          .update(groupe.toMap());
    } catch (e) {
      throw MyFirebaseException(
        message: 'Erreur lors de la mise à jour du groupe: $e',
      );
    }
  }

  Future<void> deleteGroupe(String groupeId) async {
    try {
      final batch = firestore.batch();
      final cyclesRef = firestore.collection('groupes').doc(groupeId).collection('cycles');
      final cyclesSnapshot = await cyclesRef.get();

      for (final cycleDoc in cyclesSnapshot.docs) {
        final cycleId = cycleDoc.id;

        final reunionsRef = cyclesRef.doc(cycleId).collection('reunions');
        final reunionsSnapshot = await reunionsRef.get();

        for (final reunionDoc in reunionsSnapshot.docs) {
          final reunionId = reunionDoc.id;
          
          batch.delete(reunionDoc.reference);

          final presencesSnapshot = await firestore
              .collection('groupes')
              .doc(groupeId)
              .collection('cycles')
              .doc(cycleId)
              .collection('reunions')
              .doc(reunionId)
              .collection('presences')
              .get();
          for (final pDoc in presencesSnapshot.docs) {
            batch.delete(pDoc.reference);
          }

          final epargnesSnapshot = await firestore
              .collection('groupes')
              .doc(groupeId)
              .collection('cycles')
              .doc(cycleId)
              .collection('reunions')
              .doc(reunionId)
              .collection('epargnes')
              .get();
          for (final eDoc in epargnesSnapshot.docs) {
            batch.delete(eDoc.reference);
          }

          final creditsSnapshot = await firestore
              .collection('groupes')
              .doc(groupeId)
              .collection('cycles')
              .doc(cycleId)
              .collection('reunions')
              .doc(reunionId)
              .collection('credits')
              .get();
          for (final cDoc in creditsSnapshot.docs) {
            batch.delete(cDoc.reference);
          }
        }

        final membresSnapshot = await cyclesRef.doc(cycleId).collection('membres').get();
        for (final mDoc in membresSnapshot.docs) {
          batch.delete(mDoc.reference);
        }
      }

      for (final cycleDoc in cyclesSnapshot.docs) {
        batch.delete(cycleDoc.reference);
      }

      final groupeRef = firestore.collection('groupes').doc(groupeId);
      batch.delete(groupeRef);

      await batch.commit();
    } catch (e) {
      throw MyFirebaseException(
        message: 'Erreur lors de la suppression du groupe: $e',
      );
    }
  }
}
