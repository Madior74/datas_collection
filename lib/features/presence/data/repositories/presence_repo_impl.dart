import 'package:datas_collection/features/membres/data/models/membre_model.dart';
import 'package:datas_collection/features/presence/data/datasources/presence_remote_datasource.dart';
import 'package:datas_collection/features/presence/data/models/presence_model.dart';

class PresenceRepository {
  final PresenceRemoteDatasource remoteDatasource;

  PresenceRepository({required this.remoteDatasource});

  // Initialiser les présences
  Future<void> initPresences(
    String groupeId,
    String cycleId,
    String reunionId,
    List<MembreModel> membres,
  ) async {
    try {
      await remoteDatasource.initPresences(
        groupeId,
        cycleId,
        reunionId,
        membres,
      );
    } catch (e) {
      throw Exception('Erreur lors de l\'initialisation des présences: $e');
    }
  }

  // Définir la présence
  Future<void> setPresence(
    String groupeId,
    String cycleId,
    String reunionId,
    PresenceModel presence,
  ) async {
    try {
      await remoteDatasource.setPresence(
        groupeId,
        cycleId,
        reunionId,
        presence,
      );
    } catch (e) {
      throw Exception('Erreur lors de la mise à jour de la présence: $e');
    }
  }

  // Mettre à jour la présence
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
    try {
      await remoteDatasource.updatePresence(
        groupeId,
        cycleId,
        reunionId,
        membreId,
        present,
        nomMembre,
        prenomMembre,
        motifAbsence: motifAbsence,
      );
    } catch (e) {
      throw Exception('Erreur lors de la mise à jour de la présence: $e');
    }
  }

  // Obtenir les présences en temps réel
  Future<List<PresenceModel>> getPresencesByReunionId(String reunionId) {
    try {
      return remoteDatasource.getPresencesByReunionId(reunionId);
    } catch (e) {
      throw Exception('Erreur lors de la récupération des présences: $e');
    }
  }

  // Obtenir une présence spécifique
  Future<PresenceModel?> getPresence(
    String groupeId,
    String cycleId,
    String reunionId,
    String membreId,
  ) async {
    try {
      return await remoteDatasource.getPresence(
        groupeId,
        cycleId,
        reunionId,
        membreId,
      );
    } catch (e) {
      throw Exception('Erreur lors de la récupération de la présence: $e');
    }
  }

  // Obtenir la liste des membres présents
  Future<List<String>> getPresentMembers(
    String groupeId,
    String cycleId,
    String reunionId,
  ) async {
    try {
      return await remoteDatasource.getPresentMembers(
        groupeId,
        cycleId,
        reunionId,
      );
    } catch (e) {
      throw Exception(
        'Erreur lors de la récupération des membres présents: $e',
      );
    }
  }

  // Supprimer toutes les présences
  Future<void> deleteAllPresences(
    String groupeId,
    String cycleId,
    String reunionId,
  ) async {
    try {
      await remoteDatasource.deleteAllPresences(groupeId, cycleId, reunionId);
    } catch (e) {
      throw Exception('Erreur lors de la suppression des présences: $e');
    }
  }

  Future<dynamic> getPresenceCount(
    String groupeId,
    String cycleId,
    String reunionId,
  ) async {
    try {
      return await remoteDatasource.getPresenceCount(
        groupeId,
        cycleId,
        reunionId,
      );
    } catch (e) {
      print('Erreur lors de la récupération du compte de présence: $e');
      throw Exception(
        'Erreur lors de la récupération du compte de présence: $e',
      );
    }
  }
}
