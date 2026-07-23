import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:datas_collection/features/presence/data/models/presence_model.dart';
import 'package:datas_collection/features/presence/data/repositories/presence_repo_impl.dart';
import 'package:datas_collection/features/user/provider/user_provider.dart';
import 'package:flutter/material.dart';
import 'package:datas_collection/features/membres/data/models/membre_model.dart';

class PresenceProvider extends ChangeNotifier {
  final PresenceRepository repository;
  final UserProvider userProvider;

  // ── État ──────────────────────────────────────────────
  List<PresenceModel> _presences = [];
  List<PresenceModel> _allPresences = [];
  bool _isLoading = false;
  bool _isInitializing = false;
  String? _errorMessage;
  Map<String, int> _presenceCountsParReunion = {};

  PresenceProvider({required this.repository, required this.userProvider});

  // ── Getters ───────────────────────────────────────────
  List<PresenceModel> get presences => _presences;
  List<PresenceModel> get allPresences => _allPresences;
  bool get isLoading => _isLoading;
  bool get isInitializing => _isInitializing;
  String? get errorMessage => _errorMessage;
  int getPresenceCount(String reunionId) =>
      _presenceCountsParReunion[reunionId] ?? 0;

  List<PresenceModel> get presents =>
      _presences.where((p) => p.present).toList();

  List<PresenceModel> get absents =>
      _presences.where((p) => !p.present).toList();

  int get total => _presences.length;
  double get tauxPresence => total == 0 ? 0 : (presents.length / total) * 100;

  // ── Initialisation ────────────────────────────────────

  /// Crée les documents de présence pour tous les membres (absent par défaut).
  /// À appeler UNE SEULE FOIS à la création d'une réunion.
  Future<bool> initPresences({
    required String groupeId,
    required String cycleId,
    required String reunionId,
    required List<MembreModel> membres,
  }) async {
    if (membres.isEmpty) {
      _setError('Aucun membre trouvé pour ce groupe.');
      return false;
    }

    _setInitializing(true);
    _clearError();

    try {
      await repository.initPresences(groupeId, cycleId, reunionId, membres);
      return true;
    } catch (e) {
      _setError(e.toString());
      return false;
    } finally {
      _setInitializing(false);
    }
  }

  // ── Écoute en temps réel ──────────────────────────────

  /// Ouvre un Stream Firestore et met à jour [_presences] automatiquement.
  /// À appeler dans initState() de la page de présence.
  // void listesPresences({
  //   required String groupeId,
  //   required String cycleId,
  //   required String reunionId,
  // }) {
  //   _presenceSubscription?.cancel();

  //   _setLoading(true);
  //   _clearError();

  //   _presenceSubscription = repository.getPresences(
  //     groupeId,
  //     cycleId,
  //     reunionId,
  //   );
  // }

  // ── Modifier une présence ─────────────────────────────

  /// Marque tous les membres comme présents.
  Future<void> markAllPresent({
    required String groupeId,
    required String cycleId,
    required String reunionId,
  }) async {
    _clearError();

    final updated = _presences
        .map(
          (p) => PresenceModel(
            membreId: p.membreId,
            prenomMembre: p.prenomMembre,
            nomMembre: p.nomMembre,
            reunionId: p.reunionId,
            present: true,
          ),
        )
        .toList();

    final previous = List<PresenceModel>.from(_presences);
    _presences = updated;
    notifyListeners();

    try {
      for (final presence in updated) {
        await repository.setPresence(groupeId, cycleId, reunionId, presence);
      }
    } catch (e) {
      _presences = previous;
      _setError(e.toString());
      notifyListeners();
    }
  }

  ///
  Future<bool> togglePresence({
    required String groupeId,
    required String cycleId,
    required String reunionId,
    required String membreId,
  }) async {
    final index = _presences.indexWhere((p) => p.membreId == membreId);
    if (index == -1) {
      _setError('Membre introuvable dans la liste.');
      return false;
    }

    final ancienne = _presences[index];
    final nouvelle = PresenceModel(
      nomMembre: ancienne.nomMembre,
      prenomMembre: ancienne.prenomMembre,
      membreId: ancienne.membreId,
      reunionId: ancienne.reunionId,
      present: !ancienne.present,
      motifAbsence: !ancienne.present ? null : ancienne.motifAbsence,
    );

    _presences[index] = nouvelle;
    notifyListeners();

    try {
      await repository.setPresence(groupeId, cycleId, reunionId, nouvelle);
      return true;
    } catch (e) {
      _presences[index] = ancienne;
      _setError(e.toString());
      notifyListeners();
      return false;
    }
  }

  /// Définit explicitement la valeur présent/absent + motif d'absence.
  Future<bool> setPresence({
    required String groupeId,
    required String cycleId,
    required String reunionId,
    required String membreId,
    required String nomMembre,
    required String prenomMembre,
    required bool present,
    String? motifAbsence,
  }) async {
    _clearError();

    final presence = PresenceModel(
      membreId: membreId,
      prenomMembre: prenomMembre,
      nomMembre: nomMembre,
      reunionId: reunionId,
      present: present,
      motifAbsence: present ? null : motifAbsence,
    );

    final index = _presences.indexWhere((p) => p.membreId == membreId);
    PresenceModel? ancienne;
    if (index != -1) {
      ancienne = _presences[index];
      _presences[index] = presence;
      notifyListeners();
    }

    try {
      await repository.setPresence(groupeId, cycleId, reunionId, presence);
      return true;
    } catch (e) {
      if (index != -1 && ancienne != null) {
        _presences[index] = ancienne;
        notifyListeners();
      }
      _setError(e.toString());
      return false;
    }
  }

  /// Ajoute ou met à jour le motif d'absence d'un membre.
  Future<bool> setMotifAbsence({
    required String groupeId,
    required String cycleId,
    required String reunionId,
    required String membreId,
    required String nomMembre,
    required String prenomMembre,
    required String motif,
  }) async {
    return setPresence(
      groupeId: groupeId,
      cycleId: cycleId,
      reunionId: reunionId,
      nomMembre: nomMembre,
      prenomMembre: prenomMembre,
      membreId: membreId,
      present: false,
      motifAbsence: motif,
    );
  }

  //get all presences for each role
  Future<List<PresenceModel>> getAllPresences() async {
    Query<Map<String, dynamic>> baseQuery = FirebaseFirestore.instance
        .collectionGroup('presences');
    final isAdmin = userProvider.isAdmin;
    final isEditeur = userProvider.isEditeur;
    final _userCluster = userProvider.userCluster;
    final _userEmail = userProvider.userEmail;

    try {
      if (isAdmin) {
        // admin sees all presences
      } else if (isEditeur && _userCluster.isNotEmpty) {
        baseQuery = baseQuery.where('userCluster', isEqualTo: _userCluster);
      } else if (_userEmail.isNotEmpty) {
        baseQuery = baseQuery.where('userEmail', isEqualTo: _userEmail);
      }

      final snapshot = await baseQuery.get();

      _allPresences = snapshot.docs.map((doc) {
        final data = doc.data();
        return PresenceModel.fromMap(data);
      }).toList();

      return _allPresences;
    } catch (e) {
      _setError(e.toString());
      return [];
    }
  }
  // ── get loadPresencesForReunion

  Future<void> loadPresencesForReunion(String reunionId) async {
    _setLoading(true);
    _clearError();

    try {
      _presences = await repository.getPresencesByReunionId(reunionId);
      notifyListeners();
    } catch (e) {
      print("calling loadPresencesForReunion erreur $e");
      _setError(e.toString());
    } finally {
      _setLoading(false);
    }
  }

  // nombre de presences par reunion
  Future<void> loadPresenceCountsByGroupe(
    String groupeId,
    String cycleId,
    List<String> reunionIds,
  ) async {
    _setLoading(true);
    _clearError();
    try {
      final Map<String, int> comptes = {};

      await Future.wait(
        reunionIds.map((reunionId) async {
          final count = await repository.getPresenceCount(
            groupeId,
            cycleId,
            reunionId,
          );
          comptes[reunionId] = count;
        }),
      );

      _presenceCountsParReunion = comptes;
      notifyListeners();
    } on Exception catch (e) {
      print("Error calling loadPresencesForReunion  $e");
    } finally {
      _setLoading(false);
    }
  }

  // ─Presence d'un membre

  PresenceModel? getPresenceByMembre(String membreId) {
    try {
      return _presences.firstWhere((p) => p.membreId == membreId);
    } catch (_) {
      return null;
    }
  }

  Future<bool?> checkPresence({
    required String groupeId,
    required String cycleId,
    required String reunionId,
    required String membreId,
  }) async {
    try {
      final presence = await repository.getPresence(
        groupeId,
        cycleId,
        reunionId,
        membreId,
      );
      return presence?.present;
    } catch (e) {
      _setError(e.toString());
      return null;
    }
  }

  void clearPresences() {
    _presences = [];
    _errorMessage = null;
    notifyListeners();
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  void _setInitializing(bool value) {
    _isInitializing = value;
    notifyListeners();
  }

  void _setError(String message) {
    _errorMessage = message;
    notifyListeners();
  }

  void _clearError() {
    _errorMessage = null;
  }

  @override
  void dispose() {
    super.dispose();
  }
}
