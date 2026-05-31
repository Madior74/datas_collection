import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:datas_collection/features/reunions/reunions_screen.dart';
import 'package:datas_collection/features/groupes/list_groupe.dart';
import 'package:datas_collection/features/user/utilisateur_screen.dart';
import 'package:datas_collection/features/cluster/cluster_list_screen.dart';
import 'package:datas_collection/theme/colors.dart';
import 'package:datas_collection/Services/FirestoreHelper.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class DashboardScreen extends StatefulWidget {
  final String userRole;
  final String userCluster;
  const DashboardScreen({
    super.key,
    required this.userRole,
    required this.userCluster,
  });

  @override
  State<DashboardScreen> createState() => _AdminScreenState();
}

class _AdminScreenState extends State<DashboardScreen>
    with TickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  // Statistiques globales
  int totalGroupes = 0;
  int totalUtilisateurs = 0;
  int totalReunions = 0;
  double totalEpargnes = 0.0;

  // Métriques de performance
  double tauxPresence = 0.0;
  double tauxAbandon = 0.0;
  double tauxUtilisationFonds = 0.0;
  double evolutionMensuelle = 0.0;

  // Données utilisateur
  Map<String, dynamic>? userData;
  bool isLoadingUserData = true;

  final FirestoreHelper handler = FirestoreHelper.instance;

  @override
  void initState() {
    super.initState();

    // Animation setup
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );

    fetchUserData();
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void fetchUserData() async {
    try {
      if (mounted) {
        setState(() {
          isLoadingUserData = true;
        });
      }

      User? currentUser = FirebaseAuth.instance.currentUser;
      if (currentUser != null) {
        var userDoc = await FirebaseFirestore.instance
            .collection('users')
            .doc(currentUser.uid)
            .get();

        if (mounted) {
          setState(() {
            if (userDoc.exists && userDoc.data() != null) {
              userData = userDoc.data();
            } else {
              print('Document utilisateur non trouvé ou vide');
              userData = null;
            }
            isLoadingUserData = false;
          });
          fetchGlobalStats();
        }
      } else {
        print('Utilisateur non connecté');
        if (mounted) {
          setState(() {
            userData = null;
            isLoadingUserData = false;
          });
        }
      }
    } catch (e) {
      print('Erreur lors du chargement des données utilisateur: $e');
      if (mounted) {
        setState(() {
          userData = null;
          isLoadingUserData = false;
        });
      }
    }
  }

  void fetchGlobalStats() async {
    try {
      QuerySnapshot groupesSnapshot;
      QuerySnapshot usersSnapshot;
      QuerySnapshot reunionsSnapshot;

      // Filtrage selon le rôle
      if (widget.userRole == 'admin') {
        // Admin: toutes les données
        groupesSnapshot = await FirebaseFirestore.instance
            .collection('groupes')
            .get();
        usersSnapshot = await FirebaseFirestore.instance
            .collection('users')
            .get();
        reunionsSnapshot = await FirebaseFirestore.instance
            .collection('reunions')
            .get();
      } else if (widget.userRole == 'editeur') {
        // Éditeur: données de son cluster
        if (widget.userCluster.isNotEmpty) {
          groupesSnapshot = await FirebaseFirestore.instance
              .collection('groupes')
              .where('cluster', isEqualTo: widget.userCluster)
              .get();
          usersSnapshot = await FirebaseFirestore.instance
              .collection('users')
              .where('cluster', isEqualTo: widget.userCluster)
              .get();
          reunionsSnapshot = await FirebaseFirestore.instance
              .collection('reunions')
              .where('cluster', isEqualTo: widget.userCluster)
              .get();
        } else {
          // Si pas de cluster, retourner des valeurs vides
          groupesSnapshot = await FirebaseFirestore.instance
              .collection('groupes')
              .limit(0)
              .get();
          usersSnapshot = await FirebaseFirestore.instance
              .collection('users')
              .limit(0)
              .get();
          reunionsSnapshot = await FirebaseFirestore.instance
              .collection('reunions')
              .limit(0)
              .get();
        }
      } else {
        // Utilisateur: pas d'accès aux statistiques globales
        groupesSnapshot = await FirebaseFirestore.instance
            .collection('groupes')
            .limit(0)
            .get();
        usersSnapshot = await FirebaseFirestore.instance
            .collection('users')
            .limit(0)
            .get();
        reunionsSnapshot = await FirebaseFirestore.instance
            .collection('reunions')
            .limit(0)
            .get();
      }

      // Calcul du total des épargnes
      double totalEpargnesCalc = 0.0;
      for (var doc in groupesSnapshot.docs) {
        double valeurEpargnes = (doc['valeurEpargnes'] ?? 0).toDouble();
        totalEpargnesCalc += valeurEpargnes;
      }

      // Calcul des métriques moyennes
      double totalPresence = 0.0;
      double totalAbandon = 0.0;
      double totalUtilisation = 0.0;
      int countReunions = 0;

      for (var doc in reunionsSnapshot.docs) {
        double presence = (doc['tauxDePresence'] ?? 0).toDouble();
        double abandon = (doc['tauxDabandon'] ?? 0).toDouble();
        double utilisation = (doc['tauxDutilisationDesFonds'] ?? 0).toDouble();

        if (presence.isFinite && abandon.isFinite && utilisation.isFinite) {
          totalPresence += presence;
          totalAbandon += abandon;
          totalUtilisation += utilisation;
          countReunions++;
        }
      }

      if (mounted) {
        setState(() {
          totalGroupes = groupesSnapshot.docs.length;
          totalUtilisateurs = usersSnapshot.docs.length;
          totalReunions = reunionsSnapshot.docs.length;
          totalEpargnes = totalEpargnesCalc;

          if (countReunions > 0) {
            tauxPresence = totalPresence / countReunions;
            tauxAbandon = totalAbandon / countReunions;
            tauxUtilisationFonds = totalUtilisation / countReunions;
          }

          // Simulation de l'évolution mensuelle (vous pouvez adapter selon vos besoins)
          evolutionMensuelle =
              tauxPresence * 0.12; // 12% de la présence moyenne
        });
      }
    } catch (e) {
      print('Erreur lors du chargement des statistiques: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: _buildAppBar(),
      body: _buildBody(),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      elevation: 0,
      centerTitle: true,
      backgroundColor: primaryColor,
      iconTheme: const IconThemeData(color: Colors.white),
      title: Text(
        _getHeaderTitle(),
        style: const TextStyle(
          color: Colors.white,
          fontSize: 20,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _buildBody() {
    return FadeTransition(
      opacity: _fadeAnimation,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildUserProfile(),
            const SizedBox(height: 24),
            _buildGlobalStats(),
            const SizedBox(height: 24),
            _buildPerformanceMetrics(),
            const SizedBox(height: 24),
            // _buildSavingsEvolution(),
            // const SizedBox(height: 24),
            _buildAdminActions(),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildUserProfile() {
    if (isLoadingUserData) {
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: primaryGradient,
          borderRadius: BorderRadius.circular(borderRadius),
          boxShadow: [
            BoxShadow(
              color: primaryColor.withOpacity(0.3),
              offset: shadowOffset,
              blurRadius: shadowBlurRadius,
            ),
          ],
        ),
        child: Row(
          children: [
            CircleAvatar(
              radius: 30,
              backgroundColor: Colors.white.withOpacity(0.2),
              child: const Icon(Icons.person, color: Colors.white, size: 30),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(
                    height: 20,
                    width: 150,
                    child: LinearProgressIndicator(
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                      backgroundColor: Colors.white30,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const SizedBox(
                    height: 16,
                    width: 100,
                    child: LinearProgressIndicator(
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white70),
                      backgroundColor: Colors.white30,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    final userRole = userData != null ? '${userData!['role']}' : "inconnu";
    String role;
    switch (userRole) {
      case 'admin':
        role = "Administrateur";
        break;
      case 'editeur':
        role = "Éditeur";
        break;
      case 'utilisateur':
        role = "Utilisateur";
        break;
      default:
        role = "Inconnu";
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: primaryGradient,
        borderRadius: BorderRadius.circular(borderRadius),
        boxShadow: [
          BoxShadow(
            color: primaryColor.withOpacity(0.3),
            offset: shadowOffset,
            blurRadius: shadowBlurRadius,
          ),
        ],
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 30,
            backgroundColor: Colors.white.withOpacity(0.2),
            child: const Icon(Icons.person, color: Colors.white, size: 30),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  userData != null
                      ? '${userData!['prenom'] ?? ''} ${userData!['nom'] ?? ''}'
                                .trim()
                                .isEmpty
                            ? 'Utilisateur'
                            : '${userData!['prenom'] ?? ''} ${userData!['nom'] ?? ''}'
                                  .trim()
                      : 'Utilisateur',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  role,
                  style: const TextStyle(color: Colors.white70, fontSize: 14),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGlobalStats() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Statistiques Globales',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: textPrimaryColor,
          ),
        ),
        const SizedBox(height: 16),
        GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 2,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: 1.5,
          children: [
            _buildStatCard(
              'Total Groupes',
              totalGroupes.toString(),
              Icons.groups,
              () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => GroupesScreen()),
                );
              },
            ),
            _buildStatCard(
              'Utilisateurs',
              totalUtilisateurs.toString(),
              Icons.people,
              () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => UtilisateurScreen()),
                );
              },
            ),
            _buildStatCard(
              'Réunions',
              totalReunions.toString(),
              Icons.event,
              () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => CotisationsScreen()),
                );
              },
            ),
            _buildStatCard(
              'Epargnes',
              '${totalEpargnes.toStringAsFixed(0)}F',
              Icons.account_balance_wallet,
              () {},
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildPerformanceMetrics() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Métriques de Performance',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: textPrimaryColor,
          ),
        ),
        const SizedBox(height: 16),
        GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 2,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: 1.5,
          children: [
            _buildMetricCard(
              'Taux de Présence',
              '${tauxPresence.toStringAsFixed(1)}%',
              Icons.people,
              successColor,
            ),
            _buildMetricCard(
              'Taux d\'Abandon',
              '${tauxAbandon.toStringAsFixed(1)}%',
              Icons.person_off,
              errorColor,
            ),
            _buildMetricCard(
              'Utilisation des Fonds',
              '${tauxUtilisationFonds.toStringAsFixed(1)}%',
              Icons.account_balance,
              accentColor,
            ),
            _buildMetricCard(
              'Evolution Mensuelle',
              '+${evolutionMensuelle.toStringAsFixed(1)}%',
              Icons.trending_up,
              successColor,
            ),
          ],
        ),
      ],
    );
  }

  String _getHeaderTitle() {
    switch (widget.userRole) {
      case 'admin':
        return 'Vue Globale des Réunions';
      case 'editeur':
        return 'Réunions du Cluster';
      case 'utilisateur':
      default:
        return 'Mes Réunions';
    }
  }



  Widget _buildAdminActions() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (widget.userRole == 'admin')
          Column(
            children: [
              Text(
                'Actions Administratives',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: textPrimaryColor,
                ),
              ),
            ],
          ),
        const SizedBox(height: 16),
        Column(
          children: [
            if (widget.userRole == 'admin')
              _buildActionButton(
                'Gestion des Utilisateurs',
                primaryColor,
                Colors.white,
                Icons.people,
                () {
                  // Navigation vers gestion utilisateurs
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => UtilisateurScreen(),
                    ),
                  );
                },
              ),
            const SizedBox(height: 12),
            if (widget.userRole == 'admin')
              _buildActionButton(
                'Gestion des Clusters',
                primaryColor,
                Colors.white,
                Icons.location_city,
                () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const ClusterListScreen(),
                    ),
                  );
                },
              ),
          ],
        ),
      ],
    );
  }

  Widget _buildStatCard(
    String title,
    String value,
    IconData icon,
    void Function()? onTap,
  ) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: surfaceColor,
          borderRadius: BorderRadius.circular(borderRadius),
          boxShadow: [
            BoxShadow(
              color: shadowColor,
              offset: shadowOffset,
              blurRadius: shadowBlurRadius,
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: primaryColor, size: 24),
            const SizedBox(height: 8),
            Text(
              value,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: textPrimaryColor,
              ),
            ),
            Text(
              title,
              style: TextStyle(fontSize: 12, color: textSecondaryColor),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMetricCard(
    String title,
    String value,
    IconData icon,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: surfaceColor,
        borderRadius: BorderRadius.circular(borderRadius),
        boxShadow: [
          BoxShadow(
            color: shadowColor,
            offset: shadowOffset,
            blurRadius: shadowBlurRadius,
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [Icon(icon, color: color, size: 20)],
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: textPrimaryColor,
            ),
          ),
          Text(
            title,
            style: TextStyle(fontSize: 10, color: textSecondaryColor),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton(
    String title,
    Color bgColor,
    Color textColor,
    IconData icon,
    VoidCallback onTap,
  ) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        onPressed: onTap,
        icon: Icon(icon, color: textColor),
        label: Text(
          title,
          style: TextStyle(color: textColor, fontWeight: FontWeight.w600),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: bgColor,
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(borderRadius),
          ),
          elevation: 0,
        ),
      ),
    );
  }

  void _showSnackBar(String message, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: color,
        duration: const Duration(seconds: 2),
      ),
    );
  }
}
