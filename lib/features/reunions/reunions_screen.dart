import 'package:datas_collection/Services/FirestoreHelper.dart';
import 'package:datas_collection/Widgets/bottom_navigation.dart';
import 'package:datas_collection/theme/colors.dart';
import 'package:datas_collection/features/reunions/add_meeting.dart';
import 'package:datas_collection/features/reunions/reunions_by_group.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:open_filex/open_filex.dart';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:syncfusion_flutter_xlsio/xlsio.dart' as xlsio;
import 'package:url_launcher/url_launcher.dart';

class CotisationsScreen extends StatefulWidget {
  const CotisationsScreen({super.key});

  @override
  State<CotisationsScreen> createState() => _CotisationsScreenState();
}

class _CotisationsScreenState extends State<CotisationsScreen>
    with TickerProviderStateMixin {
  int _groupeCount = 0;
  late FirestoreHelper handler;
  String userEmail = "";
  String userCluster = "";
  String userRole = "";
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  bool _isLoading = false;
  Stream<QuerySnapshot>? groupesStream;

  @override
  void initState() {
    super.initState();
    handler = FirestoreHelper.instance;

    // Animation setup
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );

    fetchUserData();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void fetchUserData() async {
    User? currentUser = FirebaseAuth.instance.currentUser;

    if (currentUser != null) {
      var userData = await FirebaseFirestore.instance
          .collection('users')
          .doc(currentUser.uid)
          .get();

      setState(() {
        userRole = userData['role'] ?? 'utilisateur';
        userCluster = userData['cluster'] ?? "";
        userEmail = userData['email'] ?? currentUser.email ?? "";
        print("Rôle: $userRole, Cluster: $userCluster, Email: $userEmail");
      });

      fetchGroupesData();
      _getGroupeCount();
      _animationController.forward();
    } else {
      print("Utilisateur non connecté.");
    }
  }

  void fetchGroupesData() {
    Query baseQuery = FirebaseFirestore.instance.collection('groupes');

    if (userRole == 'admin') {
      // Admin: pas de filtre, tous les groupes
      groupesStream = baseQuery.snapshots();
      print("Filtre ADMIN: affichage de tous les groupes");
    } else if (userRole == 'editeur') {
      // Éditeur: groupes du même cluster
      if (userCluster.isNotEmpty) {
        groupesStream = baseQuery
            .where('cluster', isEqualTo: userCluster)
            .snapshots();
        print("Filtre EDITEUR: groupes du cluster $userCluster");
      } else {
        print("Erreur: userCluster vide pour l'éditeur");
        groupesStream = const Stream<QuerySnapshot>.empty();
      }
    } else if (userRole == 'utilisateur') {
      // Utilisateur: groupes qui ont des réunions avec son email
      if (userEmail.isNotEmpty) {
        // Pour l'utilisateur, on filtre les groupes qui ont son email (créateur)
        // ou qui ont des réunions avec son email
        // On utilise d'abord un filtre simple sur l'email du groupe
        groupesStream = baseQuery
            .where('email', isEqualTo: userEmail)
            .snapshots();
        print("Filtre UTILISATEUR: groupes pour l'email $userEmail");
      } else {
        print("Erreur: userEmail vide pour l'utilisateur");
        groupesStream = const Stream<QuerySnapshot>.empty();
      }
    } else {
      // Rôle inconnu
      print("Rôle inconnu: $userRole");
      groupesStream = const Stream<QuerySnapshot>.empty();
    }
    setState(() {});
  }

  Future<void> _getGroupeCount() async {
    if (userRole == 'admin') {
      // Admin: compter tous les groupes
      QuerySnapshot snapshot = await FirebaseFirestore.instance
          .collection("groupes")
          .get();
      _groupeCount = snapshot.docs.length;
    } else if (userRole == 'editeur') {
      // Éditeur: compter les groupes de son cluster
      _groupeCount = await handler.getGroupeCount(userCluster);
    } else if (userRole == 'utilisateur') {
      // Utilisateur: compter les groupes qui ont des réunions avec son email
      if (userEmail.isNotEmpty) {
        // Récupérer les réunions avec son email
        QuerySnapshot reunionsSnapshot = await FirebaseFirestore.instance
            .collection('reunions')
            .where('email', isEqualTo: userEmail)
            .get();

        // Extraire les groupeIds uniques
        Set<String> groupeIds = reunionsSnapshot.docs
            .map((doc) => doc['groupeId'] as String)
            .toSet();

        _groupeCount = groupeIds.length;
      } else {
        _groupeCount = 0;
      }
    }
    setState(() {});
  }

  // Méthode pour obtenir le total des épargnes
  Future<double> _getTotalEpargnes() async {
    if (userRole == 'admin') {
      // Admin: total de toutes les épargnes
      QuerySnapshot groupesSnapshot = await FirebaseFirestore.instance
          .collection('groupes')
          .get();
      double totalEpargne = 0.0;
      for (var groupeDoc in groupesSnapshot.docs) {
        double valeurEpargnes = (groupeDoc['valeurEpargnes'] ?? 0).toDouble();
        totalEpargne += valeurEpargnes;
      }
      return totalEpargne;
    } else if (userRole == 'editeur') {
      // Éditeur: total des épargnes de son cluster
      return await handler.getTotalEpargneByCluster(userCluster);
    } else if (userRole == 'utilisateur') {
      // Utilisateur: total des épargnes de ses groupes (qui ont des réunions avec son email)
      if (userEmail.isNotEmpty) {
        // Récupérer les réunions avec son email
        QuerySnapshot reunionsSnapshot = await FirebaseFirestore.instance
            .collection('reunions')
            .where('email', isEqualTo: userEmail)
            .get();

        // Extraire les groupeIds uniques
        Set<String> groupeIds = reunionsSnapshot.docs
            .map((doc) => doc['groupeId'] as String)
            .toSet();

        if (groupeIds.isEmpty) return 0.0;

        // Limiter à 10 groupes à la fois si nécessaire (limite Firestore whereIn)
        List<String> groupeIdsList = groupeIds.toList();
        double totalEpargne = 0.0;

        // Traiter par lots de 10
        for (int i = 0; i < groupeIdsList.length; i += 10) {
          List<String> batch = groupeIdsList.skip(i).take(10).toList();
          QuerySnapshot groupesSnapshot = await FirebaseFirestore.instance
              .collection('groupes')
              .where(FieldPath.documentId, whereIn: batch)
              .get();

          for (var groupeDoc in groupesSnapshot.docs) {
            double valeurEpargnes = (groupeDoc['valeurEpargnes'] ?? 0)
                .toDouble();
            totalEpargne += valeurEpargnes;
          }
        }
        return totalEpargne;
      }
    }
    return 0.0;
  }

  // Méthode pour récupérer les groupes par leurs IDs (gère la limite de 10 pour whereIn)
  Future<List<DocumentSnapshot>> _getGroupesByIds(
    List<String> groupeIds,
  ) async {
    List<DocumentSnapshot> allGroupes = [];

    // Traiter par lots de 10 (limite Firestore whereIn)
    for (int i = 0; i < groupeIds.length; i += 10) {
      List<String> batch = groupeIds.skip(i).take(10).toList();
      QuerySnapshot batchSnapshot = await FirebaseFirestore.instance
          .collection('groupes')
          .where(FieldPath.documentId, whereIn: batch)
          .get();
      allGroupes.addAll(batchSnapshot.docs);
    }

    return allGroupes;
  }

  Future<double> _getFondsDeCredit(String groupeId) async {
    double fondsDeCredit = 0.0;

    try {
      QuerySnapshot snapshot = await FirebaseFirestore.instance
          .collection('reunions')
          .where('groupeId', isEqualTo: groupeId)
          .get();

      // Filtrer en mémoire selon le rôle (car on ne peut pas faire plusieurs where sans index composite)
      List<QueryDocumentSnapshot> filteredDocs = snapshot.docs;

      if (userRole == 'editeur') {
        filteredDocs = snapshot.docs
            .where((doc) => doc['cluster'] == userCluster)
            .toList();
      } else if (userRole == 'utilisateur') {
        filteredDocs = snapshot.docs
            .where((doc) => doc['email'] == userEmail)
            .toList();
      }
      // Pour admin, on garde tous les documents

      if (filteredDocs.isNotEmpty) {
        // Prendre le fonds de crédit de la dernière réunion (triée par date si disponible)
        fondsDeCredit = filteredDocs.last['fondsDeCredit'] ?? 0.0;
      }
    } catch (e) {
      print("Erreur lors de la récupération du fonds de crédit: $e");
    }

    return fondsDeCredit;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: _buildAppBar(),
      bottomNavigationBar: BottomNav(indexSelection: 2),

      body: _buildBody(),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      elevation: 0,
      backgroundColor: primaryColor,
      iconTheme: const IconThemeData(color: Colors.white),
      title: const Text(
        'Suivi des Groupes',
        style: TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w600,
          fontSize: 20,
        ),
      ),
      actions: [
        ?userRole == 'utilisateur'
            ? null
            : _buildActionButton(
                icon: _isLoading ? null : Icons.file_download,

                label: _isLoading
                    ? Center(
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 5,
                        ),
                      )
                    : Text(
                        "Exporter",
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                          fontSize: 12,
                        ),
                      ),
                color: Colors.green,
                onPressed: _isLoading
                    ? null
                    : () async {
                        await exportToExcel().then((_) {
                          _showSnackBar('Exportation terminée', Colors.green);
                        });
                      },
              ),
       
      ],
    );
  }

  Widget _buildActionButton({
    required IconData? icon,
    required Widget label,
    required Color color,
    required Function()? onPressed,
  }) {
    return Container(
      height: 36,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.3),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: onPressed,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, color: Colors.white, size: 18),
                const SizedBox(width: 4),
                label,
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBody() {
    // Pour l'utilisateur, on doit filtrer les groupes basés sur les réunions avec son email
    if (userRole == 'utilisateur' && userEmail.isNotEmpty) {
      return StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('reunions')
            .where('email', isEqualTo: userEmail)
            .snapshots(),
        builder: (context, reunionsSnapshot) {
          if (reunionsSnapshot.connectionState == ConnectionState.waiting) {
            return Center(
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(primaryColor),
              ),
            );
          } else if (reunionsSnapshot.hasError) {
            return _buildErrorWidget("Erreur: ${reunionsSnapshot.error}");
          } else if (!reunionsSnapshot.hasData ||
              reunionsSnapshot.data!.docs.isEmpty) {
            return _buildEmptyState();
          } else {
            // Extraire les groupeIds uniques des réunions
            Set<String> groupeIds = reunionsSnapshot.data!.docs
                .map((doc) => doc['groupeId'] as String)
                .toSet();

            // Récupérer les groupes correspondants (en gérant la limite de 10 pour whereIn)
            return FutureBuilder<List<DocumentSnapshot>>(
              future: _getGroupesByIds(groupeIds.toList()),
              builder: (context, groupesSnapshot) {
                if (groupesSnapshot.connectionState ==
                    ConnectionState.waiting) {
                  return Center(
                    child: CircularProgressIndicator(
                      valueColor: AlwaysStoppedAnimation<Color>(primaryColor),
                    ),
                  );
                } else if (groupesSnapshot.hasError) {
                  return _buildErrorWidget("Erreur: ${groupesSnapshot.error}");
                } else if (!groupesSnapshot.hasData ||
                    groupesSnapshot.data!.isEmpty) {
                  return _buildEmptyState();
                } else {
                  final items = groupesSnapshot.data!;
                  return FadeTransition(
                    opacity: _fadeAnimation,
                    child: Column(
                      children: [
                        _buildStatsCard(),
                        const SizedBox(height: 16),
                        Expanded(child: _buildGroupsList(items)),
                      ],
                    ),
                  );
                }
              },
            );
          }
        },
      );
    }

    // Pour admin et éditeur, utiliser le stream normal
    return StreamBuilder<QuerySnapshot>(
      stream: groupesStream,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Center(
            child: CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(primaryColor),
            ),
          );
        } else if (snapshot.hasError) {
          return _buildErrorWidget("Erreur: ${snapshot.error}");
        } else if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return _buildEmptyState();
        } else {
          final items = snapshot.data!.docs;
          return FadeTransition(
            opacity: _fadeAnimation,
            child: Column(
              children: [
                _buildStatsCard(),
                const SizedBox(height: 16),
                Expanded(child: _buildGroupsList(items)),
              ],
            ),
          );
        }
      },
    );
  }

  Widget _buildStatsCard() {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: primaryGradient,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: primaryColor.withOpacity(0.3),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Total Épargnes',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 8),
                FutureBuilder<double>(
                  future: _getTotalEpargnes(),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      );
                    }
                    return Text(
                      '${snapshot.data?.toStringAsFixed(0) ?? '0'} FCFA',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              children: [
                const Icon(Icons.group, color: Colors.white, size: 24),
                const SizedBox(height: 4),
                Text(
                  '$_groupeCount Groupes',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGroupsList(List<DocumentSnapshot> items) {
    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemCount: items.length,
      itemBuilder: (context, index) {
        final DocumentSnapshot ds = items[index];
        return _buildGroupCard(ds, index);
      },
    );
  }

  Widget _buildGroupCard(DocumentSnapshot ds, int index) {
    final String groupeName = ds['nom'];
    final int nombreMembres = ds['nombreMembres'] ?? 0;
    final double valeurEpargnes = (ds['valeurEpargnes'] ?? 0).toDouble();

    return AnimatedBuilder(
      animation: _animationController,
      builder: (context, child) {
        final animationValue = Curves.easeOutBack.transform(
          (_animationController.value - (index * 0.1)).clamp(0.0, 1.0),
        );

        return Transform.translate(
          offset: Offset(0, 50 * (1 - animationValue)),
          child: Container(
            margin: const EdgeInsets.only(bottom: 16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.08),
                  blurRadius: 20,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: () {
                  // Navigation vers les détails du groupe
                },
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildGroupHeader(groupeName, nombreMembres),
                      const SizedBox(height: 16),
                      _buildGroupStats(valeurEpargnes, ds.id),
                      const SizedBox(height: 16),
                      _buildActionButtons(ds.id),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildGroupHeader(String groupeName, int nombreMembres) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: primaryColor.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(Icons.group, color: primaryColor, size: 24),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                groupeName,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              Text(
                '$nombreMembres membres',
                style: TextStyle(fontSize: 14, color: Colors.grey[600]),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildGroupStats(double valeurEpargnes, String groupeId) {
    return Row(
      children: [
        Expanded(
          child: _buildStatItem(
            icon: Icons.savings,
            label: 'Épargnes',
            value: '${valeurEpargnes.toStringAsFixed(0)} FCFA',
            color: Colors.green,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: FutureBuilder<double>(
            future: _getFondsDeCredit(groupeId),
            builder: (context, snapshot) {
              return _buildStatItem(
                icon: Icons.credit_card,
                label: 'Fonds Crédit',
                value: '${(snapshot.data ?? 0).toStringAsFixed(0)} FCFA',
                color: Colors.orange,
                isLoading: snapshot.connectionState == ConnectionState.waiting,
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildStatItem({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
    bool isLoading = false,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        // border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: color, size: 16),
              const SizedBox(width: 4),
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  color: color,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          if (isLoading)
            const SizedBox(
              width: 16,
              height: 16,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          else
            Text(
              value,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildActionButtons(String groupeId) {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton.icon(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => ReunionsByGroup(groupeId: groupeId),
                ),
              );
            },
            icon: const Icon(Icons.event_note, size: 18),
            label: const Text('Voir réunions'),
            style: OutlinedButton.styleFrom(
              foregroundColor: primaryColor,
              side: BorderSide(color: primaryColor),
              padding: const EdgeInsets.symmetric(vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: ElevatedButton.icon(
            onPressed: () {
              showDialog(
                context: context,
                builder: (context) => AddMeeting(groupeId: groupeId),
              ).then((_) {
                // Rafraîchir les données après l'ajout
                if (mounted) {
                  _getGroupeCount();
                  setState(() {});
                }
              });
            },
            icon: const Icon(Icons.add, size: 18),
            label: const Text('Ajouter Réunion'),
            style: ElevatedButton.styleFrom(
              backgroundColor: primaryColor,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              elevation: 2,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildErrorWidget(String message) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.error_outline, size: 64, color: Colors.grey[400]),
          const SizedBox(height: 16),
          Text(
            message,
            style: TextStyle(fontSize: 16, color: Colors.grey[600]),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SvgPicture.asset("assets/images/empty.svg", height: 150),
          const SizedBox(height: 24),
          Text(
            "Aucune  réunion trouvée",
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w600,
              color: Colors.grey[700],
            ),
          ),
          // const SizedBox(height: 8),
          // Text(
          //   "Commencez par créer votre premier groupe",
          //   style: TextStyle(fontSize: 14, color: Colors.grey[500]),
          // ),
          // const SizedBox(height: 24),
          // ElevatedButton.icon(
          //   onPressed: () {
          //     Navigator.push(
          //       context,
          //       MaterialPageRoute(builder: (context) => NouveauGroupe()),
          //     );
          //   },
          //   icon: const Icon(Icons.add),
          //   label: const Text('Créer un Groupe'),
          //   style: ElevatedButton.styleFrom(
          //     backgroundColor: primaryColor,
          //     foregroundColor: Colors.white,
          //     padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          //     shape: RoundedRectangleBorder(
          //       borderRadius: BorderRadius.circular(12),
          //     ),
          //   ),
          // ),
        ],
      ),
    );
  }

  void _showSnackBar(String message, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: color,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  //Exportation
  Future<void> exportToExcel() async {
    if (mounted) {
      setState(() {
        _isLoading = true;
      });
    }

    try {
      // Create a workbook
      final xlsio.Workbook workbook = xlsio.Workbook();
      final xlsio.Worksheet sheet = workbook.worksheets[0];

      // Add headers
      List<String> headers = [
        'Groupe ID',
        'Nom du Groupe',
        'Nom du Créateur',
        'Mois',
        'Nombre Membres Présents',
        'Nombre Abandons',
        'Valeur Épargne',
        'Valeur Crédits En Cours',
        'Nombre Crédits En Cours',
        'Abandon Créances Cycle',
        'Fonds de Crédit',
        'Fonds Social',
        'Solde en Caisse',
        'Taux de Présence',
        'Taux d\'Abandon',
        'Taux d\'Utilisation des Fonds',
        'Taux de Passation en Perte',
        'Réponse S4T',
        'Réponse PRM',
        'Réponse Éducation Financière',
        'Réponse AGR',
      ];

      // Set headers in the first row
      for (int i = 0; i < headers.length; i++) {
        sheet.getRangeByIndex(1, i + 1).setValue(headers[i]);
      }

      // Get groups according to user role
      Query baseQuery = FirebaseFirestore.instance.collection('groupes');
      QuerySnapshot groupesSnapshot;

      if (userRole == 'admin') {
        // Admin: tous les groupes
        groupesSnapshot = await baseQuery.get();
      } else if (userRole == 'editeur') {
        // Éditeur: groupes de son cluster
        groupesSnapshot = await baseQuery
            .where('cluster', isEqualTo: userCluster)
            .get();
      } else if (userRole == 'utilisateur') {
        // Utilisateur: groupes avec son email
        groupesSnapshot = await baseQuery
            .where('email', isEqualTo: userEmail)
            .get();
      } else {
        groupesSnapshot = await baseQuery.get(); // Fallback
      }

      List<DocumentSnapshot<Object?>> groupesData = groupesSnapshot.docs;

      // Get reunions according to user role
      Query reunionsBaseQuery = FirebaseFirestore.instance.collection(
        'reunions',
      );
      QuerySnapshot allReunionsSnapshot;

      if (userRole == 'admin') {
        // Admin: toutes les réunions
        allReunionsSnapshot = await reunionsBaseQuery.get();
      } else if (userRole == 'editeur') {
        // Éditeur: réunions de son cluster
        allReunionsSnapshot = await reunionsBaseQuery
            .where('cluster', isEqualTo: userCluster)
            .get();
      } else if (userRole == 'utilisateur') {
        // Utilisateur: réunions avec son email
        allReunionsSnapshot = await reunionsBaseQuery
            .where('email', isEqualTo: userEmail)
            .get();
      } else {
        allReunionsSnapshot = await reunionsBaseQuery.get(); // Fallback
      }

      List<QueryDocumentSnapshot> allReunions = allReunionsSnapshot.docs;

      int rowIndex = 2; // Commence à la 2e ligne (1 = header)

      for (int i = 0; i < groupesData.length; i++) {
        String groupeId = groupesData[i].id;

        // Récupérez le nom du créateur (adaptez 'createurNom' au nom réel du champ dans Firestore)
        var groupeData = groupesData[i].data() as Map<String, dynamic>;
        String createurNom =
            groupeData['createurGroupe']?.toString() ?? 'Inconnu';

        // Filtre les réunions de ce groupe en mémoire
        var reunionsDuGroupe = allReunions.where(
          (doc) => doc['groupeId'] == groupeId,
        );

        for (var reunionDoc in reunionsDuGroupe) {
          var reunionData = reunionDoc.data() as Map<String, dynamic>;

          // Utilise rowIndex et incrémente à chaque réunion
          sheet.getRangeByIndex(rowIndex, 1).setText(groupeId);
          sheet
              .getRangeByIndex(rowIndex, 2)
              .setText(reunionData['nomGroupe'].toString());
          sheet.getRangeByIndex(rowIndex, 3).setText(createurNom);
          sheet
              .getRangeByIndex(rowIndex, 4)
              .setText(reunionData['mois'].toString());
          sheet
              .getRangeByIndex(rowIndex, 5)
              .setText(reunionData['nombreMembresPresent'].toString());
          sheet
              .getRangeByIndex(rowIndex, 6)
              .setText(reunionData['nombreAbandons'].toString());
          sheet
              .getRangeByIndex(rowIndex, 7)
              .setText(reunionData['valeurEpargne'].toString());
          sheet
              .getRangeByIndex(rowIndex, 8)
              .setText(reunionData['valeurCreditsEnCours'].toString());
          sheet
              .getRangeByIndex(rowIndex, 9)
              .setText(reunionData['nombreCreditsEnCours'].toString());
          sheet
              .getRangeByIndex(rowIndex, 10)
              .setText(reunionData['abandonCreancesCycle'].toString());
          sheet
              .getRangeByIndex(rowIndex, 11)
              .setText(reunionData['fondsDeCredit'].toString());
          sheet
              .getRangeByIndex(rowIndex, 12)
              .setText(reunionData['fondsSocial'].toString());
          sheet
              .getRangeByIndex(rowIndex, 13)
              .setText(reunionData['soldeEnCaisse'].toString());
          sheet
              .getRangeByIndex(rowIndex, 14)
              .setText(reunionData['tauxDePresence'].toString());
          sheet
              .getRangeByIndex(rowIndex, 15)
              .setText(reunionData['tauxDabandon'].toString());
          sheet
              .getRangeByIndex(rowIndex, 16)
              .setText(reunionData['tauxDutilisationDesFonds'].toString());
          sheet
              .getRangeByIndex(rowIndex, 17)
              .setText(reunionData['tauxDePassationEnPerte'].toString());
          sheet
              .getRangeByIndex(rowIndex, 18)
              .setText(reunionData['reponseS4T'].toString());
          sheet
              .getRangeByIndex(rowIndex, 19)
              .setText(reunionData['reponsePRM'].toString());
          sheet
              .getRangeByIndex(rowIndex, 20)
              .setText(reunionData['reponseEduFin'].toString());
          sheet
              .getRangeByIndex(rowIndex, 21)
              .setText(reunionData['reponseAGR'].toString());

          rowIndex++;
        }
      }

      // Save the file
      final Directory directory = await getTemporaryDirectory();
      final String path = '${directory.path}/groupes_export.xlsx';
      final List<int> bytes = workbook.saveAsStream();
      final File file = File(path);
      await file.writeAsBytes(bytes);

      // Open the file
      await OpenFilex.open(path);

      workbook.dispose();

      // Notifications
      final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
          FlutterLocalNotificationsPlugin();
      const AndroidNotificationDetails androidPlatformChannelSpecifics =
          AndroidNotificationDetails(
            'export_channel',
            'Export Notifications',
            channelDescription: 'Notifications for Excel exports',
            importance: Importance.max,
            priority: Priority.high,
          );
      const NotificationDetails platformChannelSpecifics = NotificationDetails(
        android: androidPlatformChannelSpecifics,
      );
      await flutterLocalNotificationsPlugin.show(
        0,
        'Export réussi',
        'Le fichier Excel a été exporté avec succès.',
        platformChannelSpecifics,
        payload: path,
      );

      print('Données exportées avec succès vers $path');
    } catch (e) {
      print('Erreur lors de l\'exportation vers Excel: $e');
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future _onSelectNotification(String? payload) async {
    if (payload != null) {
      // Open the file
      if (Platform.isAndroid) {
        final Uri uri = Uri.file(payload);
        await launchUrl(uri);
      } else {
        if (Platform.isWindows) {
          await Process.start('explorer', [payload]);
        } else if (Platform.isMacOS) {
          await Process.start('open', [payload]);
        } else if (Platform.isLinux) {
          await Process.start('xdg-open', [payload]);
        }
      }
    }
  }

  // Function to build TextFormFields with icons and styles
  Widget MyTextField({
    required TextEditingController controller,
    required String labelText,
    IconData? icon,
    String? Function(String?)? validator,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: TextFormField(
        validator: validator,
        controller: controller,
        keyboardType: keyboardType,
        decoration: InputDecoration(
          labelText: labelText,
          prefixIcon: icon != null ? Icon(icon) : null,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),
    );
  }
}
