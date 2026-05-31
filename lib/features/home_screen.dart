import 'package:datas_collection/Widgets/bottom_navigation.dart';
import 'package:datas_collection/Widgets/logout_button.dart';
import 'package:datas_collection/theme/colors.dart';
import 'package:datas_collection/features/dashboard/dashboard_screen.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_svg/flutter_svg.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  Stream<QuerySnapshot>? reunionStream;
  String userEmail = "";
  String userCluster = "";
  String userRole = "";
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  DateTime? _lastPressed;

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

      if (mounted) {
        setState(() {
          userEmail = userData['email'] ?? "";
          userCluster = userData['cluster'] ?? "";
          userRole = userData['role'] ?? "utilisateur";
        });

        fetchData();
        _animationController.forward();
      }
    } else {
      print("Utilisateur non connecté.");
    }
  }

  void fetchData() {
    if (userEmail.isNotEmpty) {
      Query query = FirebaseFirestore.instance.collection('reunions');

      // Filtrage selon le rôle
      switch (userRole) {
        case 'admin':
          // Admin voit toutes les réunions
          reunionStream = query.snapshots();
          break;
        case 'editeur':
          // Éditeur voit les réunions de son cluster
          reunionStream = query
              .where('cluster', isEqualTo: userCluster)
              .snapshots();
          break;
        case 'utilisateur':
        default:
          // Utilisateur voit seulement ses réunions
          reunionStream = query
              .where('email', isEqualTo: userEmail)
              .snapshots();
          break;
      }
    } else {
      print("userEmail est vide, impossible de récupérer les groupes.");
    }
  }

  String _getAppBarTitle() {
    switch (userRole) {
      case 'admin':
        return "Tableau de Bord Admin";
      case 'editeur':
        return "Tableau de Bord Éditeur";
      case 'utilisateur':
      default:
        return "Tableau de Bord";
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvoked: (didPop) {
        if (didPop) return;

        //Quitter l'appli si appuyer deux fois
        final now = DateTime.now();
        if (_lastPressed == null ||
            now.difference(_lastPressed!) > const Duration(seconds: 2)) {
          _lastPressed = now;

          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text("Appuyer à nouveau pour quitter l'application"),
              duration: Duration(seconds: 2),
            ),
          );
        } else {
          //Quitter
          Navigator.of(context).maybePop();
        }
      },
      child: Scaffold(
        backgroundColor: backgroundColor,
        appBar: _buildAppBar(),
        bottomNavigationBar: BottomNav(indexSelection: 0),
        body: _buildBody(),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      automaticallyImplyLeading: false,
      elevation: 0,
      backgroundColor: primaryColor,
      iconTheme: const IconThemeData(color: Colors.white),
      title: Text(
        _getAppBarTitle(),
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w600,
          fontSize: 20,
        ),
      ),
      actions: [
        // Bouton Admin (visible uniquement si le rôle est admin)
        if (userRole == 'admin' || userRole == 'editeur')
          IconButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => DashboardScreen(
                    userRole: userRole,
                    userCluster: userCluster,
                  ),
                ),
              );
            },
            icon: const Icon(Icons.admin_panel_settings, color: Colors.white),
            tooltip: 'Page Admin',
          ),

        IconButton(
          onPressed: () {
            // Action de rafraîchissement
            if (mounted) {
              setState(() {
                fetchData();
              });
            }
          },
          icon: const Icon(Icons.refresh, color: Colors.white),
        ),
        const LogoutButton(),
        const SizedBox(width: 8),
      ],
    );
  }

  Widget _buildBody() {
    return Column(
      children: [
        _buildHeader(),
        const SizedBox(height: 16),
        Expanded(child: _buildReunionsList()),
      ],
    );
  }

  Widget _buildHeader() {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(20),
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
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.analytics, color: Colors.white, size: 24),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _getHeaderTitle(),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  _getHeaderSubtitle(),
                  style: const TextStyle(color: Colors.white70, fontSize: 14),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _getHeaderTitle() {
    switch (userRole) {
      case 'admin':
        return 'Vue Globale des Réunions';
      case 'editeur':
        return 'Réunions du Cluster';
      case 'utilisateur':
      default:
        return 'Mes Réunions';
    }
  }

  String _getHeaderSubtitle() {
    switch (userRole) {
      case 'admin':
        return 'Toutes les réunions de l\'application';
      case 'editeur':
        return 'Cluster: $userCluster';
      case 'utilisateur':
      default:
        return 'Vos réunions personnelles';
    }
  }

  Widget _buildReunionsList() {
    return StreamBuilder<QuerySnapshot>(
      stream: reunionStream,
      builder: (context, AsyncSnapshot<QuerySnapshot> snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Center(
            child: CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(primaryColor),
            ),
          );
        } else if (snapshot.hasError) {
          return _buildErrorWidget('Erreur: ${snapshot.error}');
        } else if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return _buildEmptyState();
        } else {
          return FadeTransition(
            opacity: _fadeAnimation,
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: snapshot.data!.docs.length,
              itemBuilder: (context, index) {
                DocumentSnapshot ds = snapshot.data!.docs[index];
                return _buildReunionCard(ds, index);
              },
            ),
          );
        }
      },
    );
  }

  Widget _buildReunionCard(DocumentSnapshot ds, int index) {
    var tauxDePresence = ds["tauxDePresence"] ?? 0.0;
    var tauxDabandon = ds["tauxDabandon"] ?? 0.0;
    var tauxDutilisationFonds = ds["tauxDutilisationDesFonds"] ?? 0.0;
    var nomGroupe = ds["nomGroupe"] ?? 'Groupe Inconnu';
    var mois = ds["mois"] ?? 'Mois inconnu';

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
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: BorderRadius.circular(borderRadius),
                onTap: () {
                  // Navigation vers les détails
                },
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildReunionHeader(nomGroupe, mois),
                      const SizedBox(height: 16),
                      _buildReunionStats(
                        tauxDePresence,
                        tauxDabandon,
                        tauxDutilisationFonds,
                      ),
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

  Widget _buildReunionHeader(String nomGroupe, String mois) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            gradient: secondaryGradient,
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Icon(Icons.meeting_room, color: Colors.white, size: 24),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                nomGroupe,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: textPrimaryColor,
                ),
                overflow: TextOverflow.ellipsis,
                maxLines: 1,
              ),
              Text(
                mois,
                style: TextStyle(fontSize: 14, color: textSecondaryColor),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildReunionStats(
    double tauxDePresence,
    double tauxDabandon,
    double tauxDutilisationFonds,
  ) {
    // Protection contre les valeurs NaN/Infinity
    final safePresence = tauxDePresence.isFinite ? tauxDePresence : 0.0;
    final safeAbandon = tauxDabandon.isFinite ? tauxDabandon : 0.0;
    final safeUtilisation = tauxDutilisationFonds.isFinite
        ? tauxDutilisationFonds
        : 0.0;

    return Row(
      children: [
        Expanded(
          child: _buildStatItem(
            icon: Icons.people,
            label: 'Présence',
            value: '${safePresence.toStringAsFixed(1)}%',
            color: successColor,
            progress: (safePresence / 100).clamp(0.0, 1.0),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildStatItem(
            icon: Icons.person_off,
            label: 'Abandon',
            value: '${safeAbandon.toStringAsFixed(1)}%',
            color: errorColor,
            progress: (safeAbandon / 100).clamp(0.0, 1.0),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildStatItem(
            icon: Icons.account_balance_wallet,
            label: 'Utilisation',
            value: '${safeUtilisation.toStringAsFixed(1)}%',
            color: accentColor,
            progress: (safeUtilisation / 100).clamp(0.0, 1.0),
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
    required double progress,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Icon(icon, color: color, size: 16),
              const SizedBox(width: 4),
              Text(
                label,
                style: TextStyle(
                  fontSize: 10,
                  color: color,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: textPrimaryColor,
            ),
          ),
          const SizedBox(height: 4),
          LinearProgressIndicator(
            value: progress,
            backgroundColor: color.withOpacity(0.2),
            valueColor: AlwaysStoppedAnimation<Color>(color),
            borderRadius: BorderRadius.circular(4),
          ),
        ],
      ),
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
          SvgPicture.asset("assets/images/sorry.svg", height: 120),
          const SizedBox(height: 24),
          Text(
            "Aucune Réunion Trouvée",
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w600,
              color: Colors.grey[700],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            "Commencez par ajouter des réunions à vos groupes",
            style: TextStyle(fontSize: 14, color: Colors.grey[500]),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
