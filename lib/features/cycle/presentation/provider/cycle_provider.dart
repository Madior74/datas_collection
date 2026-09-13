import 'package:datas_collection/features/cycle/data/models/cycle_model.dart';
import 'package:datas_collection/features/cycle/data/repo/cycle_repo_impl.dart';
import 'package:flutter/material.dart';

class CycleProvider extends ChangeNotifier {
  final CycleRepoImpl repository;

  List<Cycle> _cycles = [];
  Cycle? _cycleActuel;
  bool _isLoading = false;
  String? _errorMessage;

  CycleProvider({required this.repository});

  List<Cycle> get cycles => _cycles;
  Cycle? get cycleActuel => _cycleActuel;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
    bool get hasActiveCycle => _cycleActuel != null && _cycleActuel!.actif;


  Future<bool> createCycle({
    required String groupeId,
    required int numeroCycle,
    required int part,
    required String createurNom,
    required String createurEmail,
    required String creatorId,
  }) async {
    _setLoading(true);
    _clearError();

    try {
      final cycle = Cycle(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        groupeId: groupeId,
        numeroCycle: numeroCycle,
        actif: false,
        part: part,
        dateCreation: DateTime.now(),
        createurNom: createurNom,
        createurEmail: createurEmail,
        creatorId: creatorId,
      );
      await repository.createCycle(groupeId, cycle);
      await loadCyclesByGroupe(groupeId);
      return true;
    } catch (e) {
      _setError('Erreur lors de la création du cycle: $e');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<void> loadCyclesByGroupe(String groupeId) async {
    _setLoading(true);
    _clearError();

    try {
      _cycles = await repository.getcyClesByGroupe(groupeId);
      notifyListeners();
    } catch (e) {
      _setError(e.toString());
    } finally {
      _setLoading(false);
    }
  }

  Future<void> loadCycleById(String groupeId, String cycleId) async {
    _setLoading(true);
    _clearError();

    try {
      _cycleActuel = await repository.getcyCleById(groupeId, cycleId);
      notifyListeners();
    } catch (e) {
      _setError(e.toString());
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> activateCycle(String groupeId, String cycleId) async {
    _setLoading(true);
    _clearError();

    try {
      await repository.activateCycle(groupeId, cycleId);
      await loadCyclesByGroupe(groupeId);
      await loadCycleActif(groupeId);
      return true;
    } catch (e) {
      _setError('Erreur lors de l\'activation du cycle: $e');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> updateCycle(Cycle cycle) async {
    _setLoading(true);
    _clearError();

    try {
      await repository.updateycle(cycle);
      await loadCyclesByGroupe(cycle.groupeId);
      return true;
    } catch (e) {
      _setError(e.toString());
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> deleteCycle(String groupeId, String cycleId) async {
    _setLoading(true);
    _clearError();

    try {
      await repository.deleteCycle(groupeId, cycleId);
      await loadCyclesByGroupe(groupeId);
      return true;
    } catch (e) {
      _setError(e.toString());
      return false;
    } finally {
      _setLoading(false);
    }
  }

  //get cycle actif
  Future<void> loadCycleActif(String groupeId) async {
    _setLoading(true);
    _clearError();

    try {
      _cycleActuel = await repository.getCycleActif(groupeId);
      notifyListeners();
    } catch (e) {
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
