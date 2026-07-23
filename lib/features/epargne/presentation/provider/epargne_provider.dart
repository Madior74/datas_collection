import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:datas_collection/features/epargne/data/models/model_epargne.dart';
import 'package:datas_collection/features/epargne/data/repositories/epargne_repo_impl.dart';
import 'package:datas_collection/features/user/provider/user_provider.dart';
import 'package:flutter/foundation.dart';

class EpargneProvider extends ChangeNotifier {
  final EpargneRepoImpl repoImpl;
  final UserProvider userProvider;

  List<ModelEpargne> _epargnes = [];
  List<ModelEpargne> _epargnesByGroupe = [];
  List<ModelEpargne> _epargnesByUser = [];
  List<ModelEpargne> _epargnesByReunion = [];
  ModelEpargne? _epargneActuel;
  bool _isLoading = false;
  String? _errorMessage;
  final Map<String, double> _epargneMembreParReuion = {};
  final Map<String, double> _totauxParMembre = {};

  EpargneProvider({required this.repoImpl, required this.userProvider});

  List<ModelEpargne> get epargnes => _epargnes;
  List<ModelEpargne> get epargnesByGroupe => _epargnesByGroupe;
  List<ModelEpargne> get epargnesByMembre => _epargnesByUser;
  List<ModelEpargne> get epargnesByReunion => _epargnesByReunion;
  ModelEpargne? get epargneActuel => _epargneActuel;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  Map<String, double> get epargneMembreParReuion => _epargneMembreParReuion;
  Map<String, double> get totauxParMembre => _totauxParMembre;

  double getEpargneTotalByMembre(String membreId) =>
      _totauxParMembre[membreId] ?? 0.0;

  double get totalEpargne =>
      _epargnes.fold(0.0, (total, e) => total + e.montant);
  double get epargneByUser =>
      _epargnesByUser.fold(0.0, (total, e) => total + e.montant);

  Future<bool> createEpargne({
    required String groupeId,
    required String cycleId,
    required String reunionId,
    required String membreId,
    required double montant,
  }) async {
    _isLoading = true;
    notifyListeners();

    try {
      final epargne = ModelEpargne(
        groupeId: groupeId,
        reunionId: reunionId,
        membreId: membreId,
        montant: montant,
        createdAt: DateTime.now(),
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        cycleId: cycleId,
      );
      await repoImpl.createPargne(groupeId, cycleId, reunionId, epargne);
      _epargnes.add(epargne);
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

  //Epargne list by reunion
  Future<void> loadEpargneByReunion(
    String groupeId,
    String cycleId,
    String reunionId,
  ) async {
    print("loadEpargneByReunion called with reunionId: $reunionId");
    _setLoading(true);
    _clearError();

    try {
      _epargnes = await repoImpl.getEpargnesByReunion(
        groupeId,
        cycleId,
        reunionId,
      );
      notifyListeners();
    } catch (e) {
      print(e);
      _setError(e.toString());
    } finally {
      _setLoading(false);
    }
  }

  //Montant total d'épargne pour une réunion spécifique
  double getTotalEpargneForReunion(String reunionId) {
    return _epargnesByReunion
        .where((epargne) => epargne.reunionId == reunionId)
        .fold(0.0, (total, epargne) => total + epargne.montant);
  }

  //
  Future<void> loadEpargnesByGroupe(
    String groupeId,
    String cycleId,
    List<String> reunionIds,
  ) async {
    print("loadEpargnesByGroupe called with ${reunionIds.length} reunionIds");
    _setLoading(true);
    _clearError();

    try {
      print("tentative d'acces");
      _epargnes = await repoImpl.getEpargnesByGroupe(
        groupeId,
        cycleId,
        reunionIds.first,
      );
      notifyListeners();
    } catch (e) {
      print("Error in loadEpargnesByGroupe: $e");
      _setError(e.toString());
    } finally {
      _setLoading(false);
    }
  }

  // loadEpargneTotalsByGroupe
  Future<Map<String, double>> loadEpargneTotalsByGroupe(
    String groupeId,
    String cycleId,
    List<String> reunionIds,
  ) async {
    print(
      "loadEpargneTotalsByGroupe called with ${reunionIds.length} reunionIds",
    );
    _setLoading(true);
    _clearError();

    try {
      final epargnes = await repoImpl.getEpargnesByGroupe(
        groupeId,
        cycleId,
        reunionIds.first,
      );
      final Map<String, double> totals = {};

      for (final reunionId in reunionIds) {
        final total = epargnes
            .where((epargne) => epargne.reunionId == reunionId)
            .fold(0.0, (sum, epargne) => sum + epargne.montant);
        totals[reunionId] = total;
      }

      return totals;
    } catch (e) {
      print("Error in loadEpargneTotalsByGroupe: $e");
      _setError(e.toString());
      return {};
    } finally {
      _setLoading(false);
    }
  }

  //Epargne total by membre
  Future<void> loadEpargneTotalsByMembre(
    String groupeId,
    String cycleId,
    List<String> membreIds,
  ) async {
    print("loadEpargneTotalsByMembre called with ${membreIds.length} members");
    _setLoading(true);
    _clearError();
    try {
      for (final membreId in membreIds) {
        final epargnes = await FirebaseFirestore.instance
            .collectionGroup('epargnes')
            .where('groupeId', isEqualTo: groupeId)
            .where('cycleId', isEqualTo: cycleId)
            .where('membreId', isEqualTo: membreId)
            .get()
            .then((querySnapshot) {
              return querySnapshot.docs
                  .map((doc) => ModelEpargne.fromMap(doc.data()))
                  .toList();
            });
        final total = epargnes.fold(
          0.0,
          (sum, epargne) => sum + epargne.montant,
        );
        _totauxParMembre[membreId] = total;
      }
      notifyListeners();
    } catch (e) {
      print("Error in loadEpargneTotalsByMembre: $e");
      _setError(e.toString());
    } finally {
      _setLoading(false);
    }
  }

  // Epargne by membre
  Future<void> loadEpargnesByMembre(
    String cycleId,
    List<String> membreIds,
  ) async {
    _setLoading(true);
    _clearError();
    try {
      await FirebaseFirestore.instance
          .collectionGroup('epargnes')
          .where('cycleId', isEqualTo: cycleId)
          .where('membreId', whereIn: membreIds)
          .get()
          .then((querySnapshot) {
            _epargnes = querySnapshot.docs
                .map((doc) => ModelEpargne.fromMap(doc.data()))
                .toList();
          });
      print(" Total $_epargnes");
      print(" MembreId: $membreIds, ");
      print("Documents: ${epargnes.length}, ");

      notifyListeners();
    } catch (e) {
      _setError(e.toString());
    } finally {
      _setLoading(false);
    }
  }

  //get epargne by only the reunion id
  Future<void> loadEpargnesByOnlyReunion(String reunionId) async {
    _setLoading(true);
    _clearError();

    try {
      print("calling loadEpargnesByOnlyReunion");
      _epargnesByReunion = await repoImpl.getEpargnesByOnlyReunion(reunionId);
      notifyListeners();
    } catch (e) {
      print("Erreur loadEpargnesByOnlyReunion :$e");
      _setError(e.toString());
    } finally {
      _setLoading(false);
    }
  }

  //recuperation des epargnes de chaque mambre pour chaque reunion
  Future<void> getMontantEpargneByReunion(
    String groupeId,
    String cycleId,
    String membreId,
  ) async {
    _setLoading(true);
    _clearError();
    try {
      final snapshot = await FirebaseFirestore.instance
          .collectionGroup("epargnes")
          .where('groupeId', isEqualTo: groupeId)
          .where('cycleId', isEqualTo: cycleId)
          .where('membreId', isEqualTo: membreId)
          .get();

      final epargnes = snapshot.docs
          .map((e) => ModelEpargne.fromMap((e.data())))
          .toList();

      _epargneMembreParReuion.clear();
      for (final epargne in epargnes) {
        _epargneMembreParReuion[epargne.reunionId.toString()] = epargne.montant;
      }
      print(
        "Epargne by reunion for membre $membreId: $_epargneMembreParReuion",
      );
      notifyListeners();
    } catch (e) {
      print("Error in getMontantEpargneByReunion: $e");
      _setError(e.toString());
    } finally {
      _setLoading(false);
    }
  }

  Future<void> loadAllEpargnes() async {
    Query<Map<String, dynamic>> reunionsQuery = FirebaseFirestore.instance
        .collectionGroup('reunions');
    final isAdmin = userProvider.isAdmin;
    final isEditeur = userProvider.isEditeur;
    final userCluster = userProvider.userCluster;
    final userEmail = userProvider.userEmail;
    print("isAdmin:$isAdmin");
    print("isEditeur:$isEditeur");
    print("User Cluster :$userCluster");
    print("User email :$userEmail");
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
      final List<ModelEpargne> all = [];

      for (final reunionDoc in reunionSnap.docs) {
        final reunionDocRef = reunionDoc.reference;
        final epargnesSnap = await reunionDocRef.collection('epargnes').get();

        all.addAll(
          epargnesSnap.docs.map((doc) {
            final data = doc.data();
            data['id'] = doc.id;
            return ModelEpargne.fromMap(data);
          }),
        );
      }

      _epargnesByUser = all;
      notifyListeners();
    } catch (e) {
      print("loadAllepargnes error:${e.toString()}");
      _setError('Erreur lors de la  recupération des epargnes: $e');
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

  // Charger toutes les épargnes (selon le rôle) pour le tableau de bord
}
