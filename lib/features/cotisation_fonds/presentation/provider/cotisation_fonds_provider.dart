import 'package:datas_collection/features/cotisation_fonds/data/models/cotisation_fond.dart';
import 'package:datas_collection/features/cotisation_fonds/data/repositories/cotisation_fonds_repo_impl.dart';
import 'package:flutter/material.dart';

class CotisationFondsProvider extends ChangeNotifier {
  final CotisationFondsRepoImpl repository;

  List<CotisationFond> _cotisatisationFonds = [];
  List<CotisationFond> _cotisationsParFond = [];
  CotisationFond? _cotisationFondActel;
  bool _isLoading = false;
  String? _errorMessage;

  CotisationFondsProvider({required this.repository});

  List<CotisationFond> get cotisatisationFonds => _cotisatisationFonds;
  List<CotisationFond> get cotisationsParFond => _cotisationsParFond;
  CotisationFond? get cotisationFondActel => _cotisationFondActel;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  //generer une cotisation
  Future<List<CotisationFond>> generateCotisation({
    required String groupeId,
    required String reunionId,
    required String cycleId,
    required List<String> membresIds,
  }) async {
    _setLoading(true);
    _clearError();

    try {
      final cotisation = await repository.genererCotisationsReunion(
        groupeId: groupeId,
        reunionId: reunionId,
        cycleId: cycleId,
        membresIds: membresIds,
      );
      _cotisatisationFonds = cotisation;
      return cotisation;
    } catch (e) {
      _setError(e.toString());
      rethrow;
    } finally {
      _setLoading(false);
    }
  }

  //getCotisationsByReunion
  Future<void> getCotisationsByReunion(
    String groupeId,
    String cycleId,
    String reunionId,
  ) async {
    _setLoading(true);
    _clearError();

    try {
      _cotisatisationFonds = await repository.getCotisationsByReunion(
        groupeId,
        cycleId,
        reunionId,
      );
    } catch (e) {
      print("Erreur lors de recuperation des cotisations  du grouppe $e");

      _setError(e.toString());
    } finally {
      _setLoading(false);
    }
  }

  Future<void> loadCotisationsByFond(
    String groupeId,
    String cycleId,
    String fondId,
  ) async {
    _setLoading(true);
    _clearError();

    try {
      _cotisationsParFond = await repository.getCotisationsByFondEtCycle(
        groupeId: groupeId,
        cycleId: cycleId,
        fondId: fondId,
      );
      notifyListeners();
    } catch (e) {
      print("Erreur lors de recuperation des cotisations du fond $e");
      _setError(e.toString());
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
