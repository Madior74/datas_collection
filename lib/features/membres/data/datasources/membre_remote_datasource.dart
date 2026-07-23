import 'package:cloud_firestore/cloud_firestore.dart' hide FirebaseException;
import 'package:datas_collection/core/exceptions/app_exceptions.dart';
import 'package:datas_collection/features/membres/data/datasources/membre_firestore_datasource.dart';
import 'package:datas_collection/features/membres/data/models/membre_model.dart';

class MembreRemoteDatasource {
  final MembreFirestoreDatasource datasource;

  MembreRemoteDatasource({required this.datasource});

  String _normalizePhone(String phone) {
    return phone.replaceAll(RegExp(r'\s+|-'), '');
  }

  String _normalizeFullName(String prenom, String nom) {
    return '${prenom.trim().toLowerCase()} ${nom.trim().toLowerCase()}';
  }

  Future<bool> membreExists({
    required String groupeId,
    required String cycleId,
    required String nom,
    required String prenom,
    required String telephone,
  }) async {
    final membres = await getMembresByGroupe(groupeId, cycleId);
    final normalizedPhone = _normalizePhone(telephone);
    final normalizedName = _normalizeFullName(prenom, nom);

    return membres.any((membre) {
      if (_normalizePhone(membre.telephone) == normalizedPhone) {
        return true;
      }
      return _normalizeFullName(membre.prenom, membre.nom) == normalizedName;
    });
  }

  //New membre
  Future<void> addMembre(
    String groupeId,
    String cycleId,
    MembreModel membre,
  ) async {
    final exists = await membreExists(
      groupeId: groupeId,
      cycleId: cycleId,

      nom: membre.nom,
      prenom: membre.prenom,
      telephone: membre.telephone,
    );

    if (exists) {
      throw DuplicateException(
        'Ce membre existe déjà dans ce groupe (même nom ou même téléphone).',
      );
    }

    await datasource
        .membresRef(groupeId, cycleId)
        .doc(membre.id)
        .set(membre.toMap());
  }

  //get membre
  Stream<List<MembreModel>> getMembres(String groupeId, String cycleId) {
    return datasource
        .membresRef(groupeId, cycleId)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => MembreModel.fromMap(doc.data()))
              .toList(),
        );
  }

  //get membre by groupe
  Future<List<MembreModel>> getMembresByGroupe(
    String groupeId,
    String cycleId,
  ) async {
    try {
      print("recupération des membres");

      final snapshot = await datasource.membresRef(groupeId, cycleId).get();
      return snapshot.docs
          .map((doc) => MembreModel.fromMap(doc.data()))
          .toList();
    } catch (e) {
      print("Erreur lors de la recupération des membres $e");
      throw MyFirebaseException(
        message: 'Erreur lors de la recupération des membres : $e',
      );
    }
  }

  //Membre By Id
  Future<DocumentSnapshot<Map<String, dynamic>>> getMembreById(
    String groupeId,
    String cycleId,
    String membreId,
  ) {
    return datasource.membresRef(groupeId, cycleId).doc(membreId).get();
  }

  //delete membre
  Future<void> deleteMembre(
    String groupeId,
    String cycleId,
    String membreId,
  ) async {
    await datasource.membresRef(groupeId, cycleId).doc(membreId).delete();
  }
}
