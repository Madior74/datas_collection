import 'package:datas_collection/features/fond_soecial/data/models/fond_special_model.dart';
import 'package:datas_collection/features/fond_soecial/data/repositories/fond_social_repo_impl.dart';
import 'package:flutter/material.dart';

class FondSocialProvider extends ChangeNotifier {
  final FondSocialRepositoryImpl repository;

  List<FondSocial> _fonds = [];
  FondSocial? _fondActuel;
  bool _isLoading = false;
  String? _errorMessage;

  FondSocialProvider({required this.repository});

  List<FondSocial> get fonds => _fonds;
  FondSocial? get fondActuel => _fondActuel;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  // Somme des montants obligatoires de tous les fonds chargés
  double get totalMontantObligatoire =>
      _fonds.fold(0.0, (total, f) => total + f.montantObligatoire);

  // Fonds disponibles (montants obligatoires des fonds actifs et obligatoires)
  double get fondsDisponibles => _fonds
      .where((f) => f.actif && f.estObligatoire)
      .fold(0.0, (total, f) => total + f.montantObligatoire);

  // Créer un fond social
  Future<FondSocial?> createFond({
    required String groupeId,
    required String cycleId,
    required String nom,
    required double montantObligatoire,
    required String creePar,
    String description = '',
    bool estObligatoire = true,
    bool actif = true,
  }) async {
    _setLoading(true);
    _clearError();

    try {
      final fond = FondSocial(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        groupeId: groupeId,
        cycleId: cycleId,
        nom: nom,
        description: description,
        montantObligatoire: montantObligatoire,
        estObligatoire: estObligatoire,
        actif: actif,
        creePar: creePar,
        dateCreation: DateTime.now(),
      );
      final created = await repository.createFond(groupeId, cycleId, fond);
      await loadFondsByGroupe(groupeId, cycleId);
      return created;
    } catch (e) {
      _setError(e.toString());
      return null;
    } finally {
      _setLoading(false);
    }
  }

  // Charger tous les fonds d'un groupe
  Future<void> loadFondsByGroupe(String groupeId, String cycleId) async {
    _setLoading(true);
    _clearError();

    try {
      print("trying to load data...");
      _fonds = await repository.getFondsByGroupe(groupeId, cycleId);
      notifyListeners();
    } catch (e) {
      print("Erreur lors de recuperation des fonds social du grouppe $e");
      _setError(e.toString());
    } finally {
      _setLoading(false);
    }
  }

  // Charger un fond par ID
  Future<void> loadFondById(
    String groupeId,
    String cycleId,
    String fondId,
  ) async {
    _setLoading(true);
    _clearError();

    try {
      final fonds = await repository.getFondsByGroupe(groupeId, cycleId);
      _fondActuel = fonds.firstWhere(
        (f) => f.id == fondId,
        orElse: () => throw Exception('Fond non trouvé'),
      );
      notifyListeners();
    } catch (e) {
      _setError(e.toString());
    } finally {
      _setLoading(false);
    }
  }

  // Mettre à jour un fond
  Future<bool> updateFond(
    String groupeId,
    String cycleId,
    String fondId,
    Map<String, dynamic> data,
  ) async {
    _setLoading(true);
    _clearError();

    try {
      await repository.updateFond(groupeId, fondId, cycleId, data);
      await loadFondsByGroupe(groupeId, cycleId);
      return true;
    } catch (e) {
      _setError(e.toString());
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // Supprimer un fond
  Future<bool> deleteFond(
    String groupeId,
    String fondId,
    String cycleId,
  ) async {
    _setLoading(true);
    _clearError();

    try {
      await repository.deleteFond(groupeId, fondId, cycleId);
      await loadFondsByGroupe(groupeId, cycleId);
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

  // Charger tous les fonds (selon le rôle) pour le tableau de bord
  Future<void> loadAllFonds({String? cluster, String? email}) async {
    _setLoading(true);
    _clearError();

    try {
      _fonds = await repository.getAllFonds(cluster: cluster, email: email);
      notifyListeners();
    } catch (e) {
      _setError(e.toString());
    } finally {
      _setLoading(false);
    }
  }
}
