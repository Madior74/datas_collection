import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:datas_collection/core/Widgets/bottom_navigation.dart';
import 'package:datas_collection/features/authentication/model/role.dart';
import 'package:datas_collection/features/cycle/presentation/provider/cycle_provider.dart';
import 'package:datas_collection/features/credit/presentation/provider/credit_provider.dart';
import 'package:datas_collection/features/epargne/presentation/provider/epargne_provider.dart';
import 'package:datas_collection/features/fond_soecial/presentation/provider/fond_social_provider.dart';
import 'package:datas_collection/features/groupes/presentation/pages/liste_groupes_page.dart';
import 'package:datas_collection/features/reunions/presentation/pages/reunion_list_page.dart';
import 'package:datas_collection/features/user/provider/user_provider.dart';
import 'package:datas_collection/features/user/utilisateur_screen.dart';
import 'package:datas_collection/features/cluster/cluster_list_screen.dart';
import 'package:datas_collection/core/shared/theme/colors.dart';
import 'package:datas_collection/core/services/firestore_helper.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen>
    with TickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  // Statistiques globales
  int totalGroupes = 0;
  int totalUtilisateurs = 0;
  int totalReunions = 0;
  int nbreCycles = 0;

  // Métriques de performance
  double tauxPresence = 0.0;
  double tauxAbandon = 0.0;
  double tauxUtilisationFonds = 0.0;
  double evolutionMensuelle = 0.0;

  // Totaux issus des providers (chargés selon le rôle)
  double totalCredits = 0.0;
  double totalEpargnes = 0.0;

  bool _statsLoaded = false;
  bool _isRefreshing = false;

  final FirestoreHelper handler = FirestoreHelper.instance;

  UserProvider? _userProviderForLoad;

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

    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  Future<void> fetchGlobalStats(UserProvider userProvider) async {
    try {
      if (userProvider.userEmail.isEmpty) {
        throw Exception("Utilisateur introvable");
      }
      QuerySnapshot groupesSnapshot;
      QuerySnapshot usersSnapshot;
      QuerySnapshot reunionsSnapshot;

      if (userProvider.isAdmin) {
        // Admin: toutes les données
        groupesSnapshot = await FirebaseFirestore.instance
            .collection('groupes')
            .get();
        usersSnapshot = await FirebaseFirestore.instance
            .collection('users')
            .get();
        reunionsSnapshot = await FirebaseFirestore.instance
            .collectionGroup('reunions')
            .get();
      } else if (userProvider.isEditeur) {
        if (userProvider.userCluster.isNotEmpty) {
          groupesSnapshot = await FirebaseFirestore.instance
              .collection('groupes')
              .where('cluster', isEqualTo: userProvider.userCluster)
              .get();
          usersSnapshot = await FirebaseFirestore.instance
              .collection('users')
              .where('cluster', isEqualTo: userProvider.userCluster)
              .get();
          reunionsSnapshot = await FirebaseFirestore.instance
              .collectionGroup('reunions')
              .where('userCluster', isEqualTo: userProvider.userCluster)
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
              .collectionGroup('reunions')
              .limit(0)
              .get();
        }
      } else {
        // Utilisateur: pas d'accès aux statistiques globales
        groupesSnapshot = await FirebaseFirestore.instance
            .collection('groupes')
            .where('email', isEqualTo: userProvider.userEmail)
            .get();
        usersSnapshot = await FirebaseFirestore.instance
            .collection('users')
            .where('email', isEqualTo: userProvider.userEmail)
            .get();
        reunionsSnapshot = await FirebaseFirestore.instance
            .collectionGroup('reunions')
            .where('userEmail', isEqualTo: userProvider.userEmail)
            .get();
      }

      if (mounted) {
        setState(() {
          totalGroupes = groupesSnapshot.docs.length;
          totalUtilisateurs = usersSnapshot.docs.length;
          totalReunions = reunionsSnapshot.docs.length;
        });
      }
    } catch (e) {
      print('Erreur lors du chargement des statistiques: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final userProvider = Provider.of<UserProvider>(context);
    final cycleProvider = Provider.of<CycleProvider>(context);
    final creditProvider = Provider.of<CreditProvider>(context);
    final epargneProvider = Provider.of<EpargneProvider>(context);

    if (userProvider.isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (cycleProvider.isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (!_statsLoaded && !userProvider.isLoading && !cycleProvider.isLoading) {
      _statsLoaded = true;
      _userProviderForLoad = userProvider;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          _refreshDashboard(_userProviderForLoad!);
        }
      });
    }

    return Scaffold(
      bottomNavigationBar: BottomNav(indexSelection: 0),
      backgroundColor: backgroundColor,
      appBar: _buildAppBar(userProvider),
      body: _buildBody(
        userProvider,
        cycleProvider,
        creditProvider,
        epargneProvider,
      ),
    );
  }

  Future<void> _loadDashboardStats(UserProvider userProvider) async {
    String? cluster;
    String? email;
    if (userProvider.isEditeur && userProvider.userCluster.isNotEmpty) {
      cluster = userProvider.userCluster;
    } else if (userProvider.isUtilisateur) {
      email = userProvider.userEmail;
    }

    try {
      await Future.wait([
        context.read<FondSocialProvider>().loadAllFonds(
          cluster: cluster,
          email: email,
        ),
        context.read<CreditProvider>().loadAllCredits(),
        context.read<EpargneProvider>().loadAllEpargnes(),
      ]);
    } catch (e) {
      debugPrint('Erreur lors du chargement des stats dashboard: $e');
    }
  }

  Future<void> _refreshDashboard(UserProvider userProvider) async {
    if (_isRefreshing) return;

    if (!mounted) return;
    setState(() => _isRefreshing = true);

    try {
      await fetchGlobalStats(userProvider);
      await _loadDashboardStats(userProvider);
    } catch (e) {
      debugPrint('Erreur lors du refresh dashboard: $e');
    } finally {
      if (mounted) {
        setState(() => _isRefreshing = false);
      }
    }
  }

  PreferredSizeWidget _buildAppBar(UserProvider userProvider) {
    return AppBar(
      automaticallyImplyLeading: false,
      elevation: 0,
      centerTitle: true,
      backgroundColor: primaryColor,
      iconTheme: const IconThemeData(color: Colors.white),
      actions: [
        IconButton(
          onPressed: _isRefreshing
              ? null
              : () async => _refreshDashboard(userProvider),
          tooltip: 'Actualiser',
          icon: _isRefreshing
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
              : const Icon(Icons.refresh),
        ),
      ],
      title: Text(
        _getHeaderTitle(userProvider),
        style: const TextStyle(
          color: Colors.white,
          fontSize: 20,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _buildBody(
    UserProvider userProvider,
    CycleProvider cycleProvider,
    CreditProvider creditProvider,
    EpargneProvider epargneProvider,
  ) {
    return FadeTransition(
      opacity: _fadeAnimation,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildUserProfile(userProvider),
            const SizedBox(height: 24),
            _buildUserGlobalStats(
              cycleProvider,
              creditProvider,
              epargneProvider,
              userProvider,
            ),
            const SizedBox(height: 24),
            _buildPerformanceMetrics(),
            const SizedBox(height: 24),
            _buildAdminActions(userProvider),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildUserProfile(UserProvider userProvider) {
    final userData = userProvider.userData;
    final userRole = userProvider.userRole;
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

  Widget _buildUserGlobalStats(
    CycleProvider cycleProvider,
    CreditProvider creditProvider,
    EpargneProvider epargneProvider,
    UserProvider userProvider,
  ) {
    final cycles = cycleProvider.cycles;
    nbreCycles = cycles.length;
    final userRole = userProvider.userRole;
    // Taux d'utilisation des fonds : (crédits accordés / fonds disponibles) * 100
    final montantCreditsAccordes = creditProvider.totalCreditsAccordes;
tauxUtilisationFonds = 0;                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                         
    if (totalEpargnes > 0) {
      tauxUtilisationFonds = (montantCreditsAccordes / totalEpargnes) * 100;
    }
    totalCredits = montantCreditsAccordes;
    totalEpargnes = epargneProvider.epargneByUser;

    final NumberFormat currencyFormat = NumberFormat('#,##0', 'fr_FR');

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
                  MaterialPageRoute(builder: (context) => ListeGroupesPage()),
                );
              },
            ),
            if (userProvider.userRole == 'admin')
              _buildStatCard(
                'Utilisateurs',
                totalUtilisateurs.toString(),
                Icons.people,
                () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => UtilisateurScreen(),
                    ),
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
                  MaterialPageRoute(builder: (context) => ReunionListPage()),
                );
              },
            ),
            _buildStatCard(
              'Taux utilisation fonds',
              '${tauxUtilisationFonds.toStringAsFixed(1)} %',
              Icons.account_balance_wallet,
              () {},
            ),
            _buildStatCard(
              'Somme des crédits',
              '${currencyFormat.format(totalCredits)} F',
              Icons.credit_card,
              () {},
            ),
            _buildStatCard(
              'Somme des épargnes',
              '${currencyFormat.format(totalEpargnes)} F',
              Icons.savings,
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

  String _getHeaderTitle(UserProvider userProvider) {
    if (userProvider.isAdmin) return 'Tableau de Bord Admin';
    if (userProvider.isEditeur) return 'Tableau de Bord Éditeur';
    return 'Tableau de Bord';
  }

  Widget _buildAdminActions(UserProvider userProvider) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (userProvider.isAdmin)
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
            if (userProvider.isAdmin)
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
            if (userProvider.isAdmin)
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


}
