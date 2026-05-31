import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:datas_collection/features/groupes/group_by_cluster.dart';
import 'package:datas_collection/theme/colors.dart';
import 'package:datas_collection/Widgets/bottom_navigation.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

class ClusterListScreen extends StatefulWidget {
  const ClusterListScreen({super.key});

  @override
  State<ClusterListScreen> createState() => _ClusterListScreenState();
}

class _ClusterListScreenState extends State<ClusterListScreen>
    with TickerProviderStateMixin {
  Stream<List<Map<String, dynamic>>>? clustersStream;
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  String userRole = 'utilisateur';
  String userCluster = '';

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
    User? currentUser = FirebaseAuth.instance.currentUser;
    if (currentUser != null) {
      var userDoc = await FirebaseFirestore.instance
          .collection('users')
          .doc(currentUser.uid)
          .get();

      if (mounted) {
        setState(() {
          userRole = userDoc.data()?['role'] ?? 'utilisateur';
          userCluster = userDoc.data()?['cluster'] ?? '';
        });
        fetchClustersData();
      }
    }
  }

  void fetchClustersData() {
    // Créer une requête de base selon le rôle
    Query baseQuery = FirebaseFirestore.instance.collection('groupes');

    // Filtrage selon le rôle
    if (userRole == 'admin') {
      // Admin: tous les groupes
      clustersStream = baseQuery.snapshots().map((snapshot) {
        return _processClusters(snapshot);
      });
    } else if (userRole == 'editeur') {
      // Éditeur: seulement son cluster
      if (userCluster.isNotEmpty) {
        clustersStream = baseQuery
            .where('cluster', isEqualTo: userCluster)
            .snapshots()
            .map((snapshot) {
          return _processClusters(snapshot);
        });
      } else {
        clustersStream = Stream.value([]);
      }
    } else {
      // Utilisateur: pas d'accès aux clusters
      clustersStream = Stream.value([]);
    }

    setState(() {});
  }

  List<Map<String, dynamic>> _processClusters(QuerySnapshot snapshot) {
    // Créer une map pour compter les groupes par cluster
    Map<String, int> clusterCounts = {};

    for (var doc in snapshot.docs) {
      String cluster = doc['cluster'] ?? 'Non défini';
      clusterCounts[cluster] = (clusterCounts[cluster] ?? 0) + 1;
    }

    // Convertir la map en liste triée
    List<Map<String, dynamic>> clusters = clusterCounts.entries
        .map(
          (entry) => {'cluster': entry.key, 'nombreGroupes': entry.value},
        )
        .toList();

    // Trier par nombre de groupes (décroissant)
    clusters.sort(
      (a, b) => b['nombreGroupes'].compareTo(a['nombreGroupes']),
    );

    return clusters;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: _buildAppBar(),
      bottomNavigationBar: BottomNav(indexSelection: 1),
      body: _buildBody(),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      elevation: 0,
      backgroundColor: primaryColor,
      iconTheme: const IconThemeData(color: Colors.white),
      title: const Text(
        'Liste des Clusters',
        style: TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w600,
          fontSize: 20,
        ),
      ),
      actions: [
        IconButton(
          onPressed: () {
            if (mounted) {
              setState(() {
                fetchClustersData();
              });
            }
          },
          icon: const Icon(Icons.refresh, color: Colors.white),
          tooltip: 'Actualiser',
        ),
        const SizedBox(width: 8),
      ],
    );
  }

  Widget _buildBody() {
    return Column(
      children: [
        _buildHeader(),
        const SizedBox(height: 16),
        Expanded(child: _buildClustersList()),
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
            child: const Icon(
              Icons.location_city,
              color: Colors.white,
              size: 24,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Vue d\'ensemble des Clusters',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                StreamBuilder<List<Map<String, dynamic>>>(
                  stream: clustersStream,
                  builder: (context, snapshot) {
                    if (snapshot.hasData && snapshot.data != null) {
                      int totalClusters = snapshot.data!.length;
                      int totalGroupes = snapshot.data!.fold(
                        0,
                        (sum, cluster) =>
                            sum + (cluster['nombreGroupes'] as int),
                      );
                      return Text(
                        '$totalClusters clusters • $totalGroupes groupes au total',
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 14,
                        ),
                      );
                    }
                    return const Text(
                      'Chargement...',
                      style: TextStyle(color: Colors.white70, fontSize: 14),
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildClustersList() {
    return StreamBuilder<List<Map<String, dynamic>>>(
      stream: clustersStream,
      builder: (context, AsyncSnapshot<List<Map<String, dynamic>>> snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Center(
            child: CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(primaryColor),
            ),
          );
        } else if (snapshot.hasError) {
          return _buildErrorWidget('Erreur: ${snapshot.error}');
        } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return _buildEmptyState();
        } else {
          return FadeTransition(
            opacity: _fadeAnimation,
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: snapshot.data!.length,
              itemBuilder: (context, index) {
                Map<String, dynamic> cluster = snapshot.data![index];
                return _buildClusterCard(cluster, index);
              },
            ),
          );
        }
      },
    );
  }

  Widget _buildClusterCard(Map<String, dynamic> cluster, int index) {
    String clusterName = cluster['cluster'] ?? 'Non défini';
    int nombreGroupes = cluster['nombreGroupes'] ?? 0;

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
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) =>
                          GroupByCluster(cluster: clusterName),
                    ),
                  );
                },
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          gradient: secondaryGradient,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.location_city,
                          color: Colors.white,
                          size: 28,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              clusterName,
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: textPrimaryColor,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 4),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                color: primaryColor.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                  color: primaryColor.withOpacity(0.3),
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.groups,
                                    color: primaryColor,
                                    size: 18,
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    '$nombreGroupes',
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                      color: primaryColor,
                                    ),
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    nombreGroupes > 1 ? 'groupes' : 'groupe',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: textSecondaryColor,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(width: 8),
                      Icon(Icons.chevron_right, color: textSecondaryColor),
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
            "Aucun Cluster Trouvé",
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w600,
              color: Colors.grey[700],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            "Aucun groupe n'a été trouvé dans la base de données",
            style: TextStyle(fontSize: 14, color: Colors.grey[500]),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
