import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:datas_collection/features/activity/data/models/activity_model.dart';
import 'package:datas_collection/features/activity/data/models/activity_type.dart';
import 'package:datas_collection/features/activity/data/repo/activity_repository_interface.dart';
import 'package:datas_collection/features/credit/data/models/model_credit.dart';
import 'package:datas_collection/features/credit/data/models/statut_credit.dart';
import 'package:datas_collection/features/credit/data/repositories/credit_repo_impl.dart';
import 'package:datas_collection/features/user/provider/user_provider.dart';
import 'package:flutter/foundation.dart';

class CreditProvider extends ChangeNotifier {
  final CreditRepoImpl repoImpl;
  final UserProvider userProvider;
  List<ModelCredit> _credits = [];
  List<ModelCredit> _allCredits = [];
  List<ModelCredit> _creditsByGroupeCycleReunion = [];
  List<ModelCredit> _creditsByReunion = [];
  ModelCredit? _creditActuel;
  bool _isLoading = false;
  String? _errorMessage;
  final Map<String, double> _totauxParMembre = {};
  final Map<String, double> _creditMembreParReunion = {};
    final ActivityRepositoryInterface? activityRepository;

  CreditProvider({required this.repoImpl, required this.userProvider, this.activityRepository,});

  List<ModelCredit> get credits => _credits;
  List<ModelCredit> get allCredits => _allCredits;
  List<ModelCredit> get creditsByGroupeCycleReunion =>
      _creditsByGroupeCycleReunion;
  List<ModelCredit> get creditsByReunion => _creditsByReunion;
  ModelCredit? get creditActuel => _creditActuel;
  double get totalCreditsAccordes =>
      _allCredits.fold(0.0, (total, c) => total + c.montant);
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  Map<String, double> get totauxParMembre => _totauxParMembre;
  Map<String, double> get creditMembreParReunion => _creditMembreParReunion;

  double getCreditTotalByMembre(String membreId) =>
      _totauxParMembre[membreId] ?? 0.0;

  Future<bool> createCredit({
    required String groupeId,
    required String cycleId,
    required String reunionId,
    required String membreId,
    required double montant,
    required int benefice,
    required String motif,
    required StatutCredit statutCredit,
    required double montantRestant,
  }) async {
    _isLoading = true;
    notifyListeners();

    try {
      final credit = ModelCredit(
        groupeId: groupeId,
        reunionId: reunionId,
        membreId: membreId,
        montant: montant,
        benefice: benefice,
        montantRestant: montantRestant,
        motif: motif,
        statut: statutCredit,
        createdAt: DateTime.now(),
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        cycleId: cycleId,
      );
      await repoImpl.createCredit(groupeId, cycleId, reunionId, credit);
      _credits.add(credit);
      //logger l'activité
      if(activityRepository!= null){
        await activityRepository!.logActivity(ActivityModel(id: '', 
        userId: userProvider.userData?['id']?? '',
         userEmail: userProvider.userEmail, type: ActivityType.create, entity: 'credit', metadata: {
          'montant':credit.montant,
          'benefice':credit.benefice,
          'status':credit.statut

          
        },timestamp: DateTime.now()));
      }

      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  //Crediy by groupe , cycle and reunion
  Future<void> loadCreditByGroupeCycleReunion(
    String groupeId,
    String cycleId,
    String reunionId,
  ) async {
    _setLoading(true);
    _clearError();

    try {
      _creditsByGroupeCycleReunion = await repoImpl
          .getCreditsByGroupeCycleReunion(groupeId, cycleId, reunionId);
      notifyListeners();
    } catch (e) {
     
      _setError(e.toString());
    } finally {
      _setLoading(false);
    }
  }

  double getTotalCreditForReunion(String reunionId) {
    return _creditsByReunion
        .where((credit) => credit.reunionId == reunionId)
        .fold(0.0, (total, credit) => total + credit.montant);
  }

  Future<void> loadCreditsByGroupe(
    String groupeId,
    String cycleId,
    List<String> reunionIds,
  ) async {
    _setLoading(true);
    _clearError();

    try {
      _credits = await repoImpl.getCreditsByGroupe(
        groupeId,
        cycleId,
        reunionIds.first,
      );
      notifyListeners();
    } catch (e) {
      _setError(e.toString());
    } finally {
      _setLoading(false);
    }
  }

  Future<void> loadCreditTotalsByMembre(
    String groupeId,
    String cycleId,
    List<String> membreIds,
  ) async {
    _setLoading(true);
    _clearError();

    try {
      for (final membreId in membreIds) {
    

        final credits = await repoImpl.getCreditsByMembre(
          groupeId,
          cycleId,
          membreId,
        );

        final total = credits.fold(0.0, (sum, credit) => sum + credit.montant);
        _totauxParMembre[membreId] = total;
      }

      notifyListeners();
    } catch (e) {
      _setError(e.toString());
    } finally {
      _setLoading(false);
    }
  }

  Future<void> loadCreditTotalsByGroupe(
    String groupeId,
    String cycleId,
    List<String> reunionIds,
  ) async {
    _setLoading(true);
    _clearError();

    try {
      final allCredits = <ModelCredit>[];
      for (final reunionId in reunionIds) {
        final credits = await repoImpl.getCreditsByGroupe(
          groupeId,
          cycleId,
          reunionId,
        );
        allCredits.addAll(credits);
      }
      _credits = allCredits;
      notifyListeners();
    } catch (e) {
      _setError(e.toString());
    } finally {
      _setLoading(false);
    }
  }

  //recuperation des credit de chaque mambre pour chaque reunion
  Future<void> getMontantCreditByMembreByReunion(
    String groupeId,
    String cycleId,
    String membreId,
  ) async {
    _setLoading(true);
    _clearError();
    try {
      final snapshot = await FirebaseFirestore.instance
          .collectionGroup('credits')
          .where('groupeId', isEqualTo: groupeId)
          .where('cycleId', isEqualTo: cycleId)
          .where('membreId', isEqualTo: membreId)
          .get();

      final credits = snapshot.docs
          .map((e) => ModelCredit.fromMap(e.data()))
          .toList();
      //Remplisage du map
      _creditMembreParReunion.clear();
      for (final credit in credits) {
        _creditMembreParReunion[credit.reunionId.toString()] = credit.montant;
      }
      notifyListeners();
    } catch (e) {
      _setError(e.toString());
    }
  }

  // get credit by id
  Future<void> getCreditById(
    String groupeId,
    String cycleId,
    String reunionId,
    String creditId,
  ) async {
    _setLoading(true);
    _clearError();
    try {
      _creditActuel = await repoImpl.getCreditById(
        groupeId,
        cycleId,
        reunionId,
        creditId,
      );
    } catch (e) {
      _setError(e.toString());
    } finally {
      _setLoading(false);
    }
  }

  //get credit by only the reunion id
  Future<void> loadCreditsByOnlyReunion(String reunionId) async {
    _setLoading(true);
    _clearError();

    try {
      _creditsByReunion = await repoImpl.getCreditsByOnlyReunion(reunionId);
      notifyListeners();
    } catch (e) {
      print("Erreur loadCreditsByOnlyReunion :$e");
      _setError(e.toString());
    } finally {
      _setLoading(false);
    }
  }

  //update credit
  Future<void> updateCredit(
    String groupeId,
    String cycleId,
    String reunionId,
    String creditId,
    double montantRestant,
    StatutCredit statut,
  ) async {
    _setLoading(true);
    _clearError();

    try {
      await repoImpl.updateMontantRestantEtStatut(
        groupeId,
        cycleId,
        reunionId,
        creditId,
        montantRestant,
        statut,
      );
    } catch (e) {
      _setError(e.toString());
    } finally {
      _setLoading(false);
    }
  }

  // Charger tous les crédits (selon le rôle) pour le tableau de bord
  Future<void> loadAllCredits() async {
    Query<Map<String, dynamic>> reunionsQuery = FirebaseFirestore.instance
        .collectionGroup('reunions');
    final isAdmin = userProvider.isAdmin;
    final isEditeur = userProvider.isEditeur;
    final userCluster = userProvider.userCluster;
    final userEmail = userProvider.userEmail;
 
    try {
      if (!isAdmin) {
        if (isEditeur && userCluster.isNotEmpty) {
          reunionsQuery = reunionsQuery.where(
            'userCluster',
            isEqualTo: userCluster,
          );
        } else if (userEmail.isNotEmpty) {
          reunionsQuery = reunionsQuery.where(
            'userEmail',
            isEqualTo: userEmail,
          );
        }
      }

      final reunionSnap = await reunionsQuery.get();
      final reunionIds = reunionSnap.docs.map((d) => d.id).toList();
      final List<ModelCredit> all = [];

      for (final reunionDoc in reunionSnap.docs) {
        final reunionDocRef = reunionDoc.reference;
        final creditsSnap = await reunionDocRef.collection('credits').get();

        all.addAll(
          creditsSnap.docs.map((doc) {
            final data = doc.data();
            data['id'] = doc.id;
            return ModelCredit.fromMap(data);
          }),
        );
      }

      _allCredits = all;
      notifyListeners();
    } catch (e) {
      print("loadAllCredits error:${e.toString()}");
      _setError('Erreur lors de la  recupération des credits: $e');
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

  void clearTotals() {
    _totauxParMembre.clear();
    notifyListeners();
  }
}
