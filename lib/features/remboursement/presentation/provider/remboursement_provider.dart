import 'package:datas_collection/features/remboursement/data/models/model_remboursement.dart';
import 'package:datas_collection/features/remboursement/data/repositories/remboursement_repo_impl.dart';
import 'package:flutter/foundation.dart';

class RemboursementProvider extends ChangeNotifier {
  final RemboursementRepoImpl repoImpl;

  List<ModelRemboursement> _remboursements = [];
  bool _isLoading = false;
  String? _errorMessage;

  RemboursementProvider({required this.repoImpl});

  List<ModelRemboursement> get remboursements => _remboursements;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  double get totalRembourse =>
      _remboursements.fold(0.0, (total, r) => total + r.montant);

  double totalRembourseByCredit(String creditId) => _remboursements
      .where((r) => r.creditId == creditId)
      .fold(0.0, (total, r) => total + r.montant);

  double restantPourCredit({
    required double montantCredit,
    required String creditId,
  }) {
    final rembourse = totalRembourseByCredit(creditId);
    final restant = montantCredit - rembourse;
    return restant < 0 ? 0 : restant;
  }

  bool estSolde({required double montantCredit, required String creditId}) =>
      restantPourCredit(montantCredit: montantCredit, creditId: creditId) <= 0;

  Future<bool> createRemboursement({
    required String groupeId,
    required String cycleId,
    required String reunionId,
    required String creditId,
    required String membreId,
    required double montant,
    required DateTime dateRemboursement,
  }) async {
    _setLoading(true);
    _clearError();

    try {
      final remboursement = ModelRemboursement(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        creditId: creditId,
        reunionId: reunionId,
        membreId: membreId,
        groupeId: groupeId,
        cycleId: cycleId,
        montant: montant,
        dateRemboursement: dateRemboursement,
        createdAt: DateTime.now(),
      );
      await repoImpl.effectuerRemboursement(
        groupeId,
        cycleId,
        reunionId,
        creditId,
        remboursement,
      );
      _remboursements.add(remboursement);
      notifyListeners();
      return true;
    } catch (e) {
      _setError(e.toString());
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<void> loadRemboursementsByCredit({
    required String groupeId,
    required String cycleId,
    required String reunionId,
    required String creditId,
  }) async {
    _setLoading(true);
    _clearError();

    try {
      _remboursements = await repoImpl.getRemboursementsByCredit(
        groupeId,
        cycleId,
        reunionId,
        creditId,
      );
      notifyListeners();
    } catch (e) {
      print(
        "Erreur lors de la recuperation  des remboursements $_remboursements",
      );
      _setError(e.toString());
    } finally {
      _setLoading(false);
    }
  }

  Future<void> loadRemboursementsByReunion({
    required String groupeId,
    required String cycleId,
    required String reunionId,
  }) async {
    _setLoading(true);
    _clearError();

    try {
      _remboursements = await repoImpl.getRemboursementsByReunion(
        groupeId,
        cycleId,
        reunionId,
      );
      notifyListeners();
    } catch (e) {
      _setError(e.toString());
    } finally {
      _setLoading(false);
    }
  }

  Future<void> loadRemboursementsByMembre({
    required String groupeId,
    required String cycleId,
    required String membreId,
  }) async {
    _setLoading(true);
    _clearError();

    try {
      _remboursements = await repoImpl.getRemboursementsByMembre(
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

  Future<bool> deleteRemboursement({
    required String groupeId,
    required String cycleId,
    required String reunionId,
    required String creditId,
    required String remboursementId,
  }) async {
    _setLoading(true);
    _clearError();

    try {
      await repoImpl.deleteRemboursement(
        groupeId,
        cycleId,
        reunionId,
        creditId,
        remboursementId,
      );
      _remboursements.removeWhere((r) => r.id == remboursementId);
      notifyListeners();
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
