import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:datas_collection/core/exceptions/app_exceptions.dart';
import 'package:datas_collection/features/membres/data/datasources/membre_firestore_datasource.dart';
import 'package:datas_collection/features/membres/data/models/membre_model.dart';
import 'package:datas_collection/features/membres/data/repositories/membre_repository_impl.dart';
import 'package:flutter/material.dart';

class MembreProvider extends ChangeNotifier {
  final MembreRepositoryImpl repository;
  final MembreFirestoreDatasource datasource;

  List<MembreModel> _membres = [];
  MembreModel? _membreActuel;
  bool _isLoading = false;
  String? _errorMessage;

  MembreProvider({required this.repository, required this.datasource});

  List<MembreModel> get membres => _membres;
  MembreModel? get membreActuel => _membreActuel;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<bool> createMembre({
    required String nom,
    required String groupeId,
    required String cycleId,
    required String prenom,
    required String telephone,
    required String sexe,
    required DateTime dataNaissance,
    required String createur,
  }) async {
    _setLoading(true);
    _clearError();

    try {
      print("Ajout d'un membre ");
      final docRef = datasource.membresRef(groupeId, cycleId).doc();

      final newMembre = MembreModel(
        id: docRef.id,
        groupeId: groupeId,
        cycleId: cycleId,
        prenom: prenom,
        nom: nom,
        telephone: telephone,
        sexe: sexe,
        dataNaissance: dataNaissance,
        createur: createur,
        dateAdhesion: DateTime.now(),
      );

      print("Membre créé, appel repository...");
      await repository.createMembre(groupeId, cycleId, newMembre);
      await loadMembresByGroupe(groupeId, cycleId);
      print("Repository OK, chargement des membres...");

      return true;
    } on DuplicateException catch (e) {
      _setError(e.message);
      return false;
    } catch (e) {
      _setError('Erreur lors de l\'ajout du membre: $e');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  //loadMembresByGroupe
  Future<void> loadMembresByGroupe(String groupeId, String cycleId) async {
    _setLoading(true);
    _clearError();

    try {
      _membres = await repository.getMembresByGroupe(groupeId, cycleId);
      notifyListeners();
    } catch (e) {
      _setError(e.toString());
    } finally {
      _setLoading(false);
    }
  }

  //load membres  By id
  Future<void> loadMembreById(
    String groupeId,
    String cycleId,
    String membreId,
  ) async {
    _setLoading(true);
    _clearError();

    try {
      _membreActuel = await repository.getMembreById(
        groupeId,
        cycleId,
        membreId,
      );
      notifyListeners();
    } catch (e) {
      _setError(e.toString());
    } finally {
      _setLoading(false);
    }
  }

  // get Membre by groupeId
  Future<int> getMembresCountByGroupe(String groupeId) async {
    _setLoading(true);
    try {
      // .count() s'exécute côté serveur et est beaucoup plus rapide / économique
      final querySnapshot = await FirebaseFirestore.instance
          .collectionGroup('membres')
          .where('groupeId', isEqualTo: groupeId)
          .count()
          .get();

      return querySnapshot.count ?? 0;
    } catch (e) {
      _setError(e.toString());
      return 0;
    } finally {
      _setLoading(false);
    }
  }

  //
  Future<int> countMembresByGroupe(String groupeId) async {
    try {
      final membres = await FirebaseFirestore.instance
          .collectionGroup('membres')
          .where('groupeId', isEqualTo: groupeId)
          .get();

      return membres.docs.length;
    } on Exception catch (e) {
      _setError(e.toString());
      print("Erreur lors du décompte des membres $e");
      return 0;
    }
  }

  //deleteMembre
  Future<bool> deleteMembre(
    String membreId,
    String groupeId,
    String cycleId,
  ) async {
    _setLoading(true);
    _clearError();

    try {
      await repository.deleteMembre(groupeId, cycleId, membreId);
      await loadMembresByGroupe(groupeId, cycleId);
      return true;
    } catch (e) {
      _setError(e.toString());
      return false;
    } finally {
      _setLoading(false);
    }
  }

  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  void _setError(String message) {
    _errorMessage = message;
    notifyListeners();
  }

  void _clearError() {
    _errorMessage = null;
  }
}
