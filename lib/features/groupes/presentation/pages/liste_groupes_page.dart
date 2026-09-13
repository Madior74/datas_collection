import 'package:datas_collection/core/Widgets/app_empty_states.dart';
import 'package:datas_collection/core/Widgets/bottom_navigation.dart';
import 'package:datas_collection/core/Widgets/groupe_card.dart';
import 'package:datas_collection/core/shared/theme/colors.dart';
import 'package:datas_collection/features/groupes/presentation/pages/creer_groupe_page.dart';
import 'package:datas_collection/features/groupes/presentation/pages/detail_groupe_page.dart';
import 'package:datas_collection/features/groupes/presentation/provider/groupe_provider.dart';
import 'package:datas_collection/features/membres/presentation/provider/membre_provider.dart';
import 'package:datas_collection/features/reunions/presentation/provider/reunion_provider.dart';
import 'package:datas_collection/features/user/provider/user_provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class ListeGroupesPage extends StatefulWidget {
  const ListeGroupesPage({super.key});

  @override
  State<ListeGroupesPage> createState() => _ListeGroupesPageState();
}

class _ListeGroupesPageState extends State<ListeGroupesPage> {
  bool _isDataLoading = true;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadData());
  }

  Future<void> _loadData() async {
    try {
      final userProv = context.read<UserProvider>();
      final groupeProv = context.read<GroupeProvider>();
      final membreProv = context.read<MembreProvider>();
      final reunionProv = context.read<ReunionProvider>();

      // 1. Charger l'utilisateur
      await userProv.loadUserData();

      // 2. Charger les groupes
      await groupeProv.getAllGroupes();
    } catch (e) {
      debugPrint("Erreur lors du chargement : $e");
    } finally {
      if (mounted) {
        setState(() {
          _isDataLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final userProvider = Provider.of<UserProvider>(context);
    final groupeProvider = Provider.of<GroupeProvider>(context);
    final reunionsProvider = Provider.of<ReunionProvider>(context);
    final membreProvider = Provider.of<MembreProvider>(context);

    // On attend que l'initialisation soit complètement terminée
    if (_isDataLoading || userProvider.isLoading || groupeProvider.isLoading) {
      return Scaffold(
        appBar: AppBar(title: const Text('Groupes')),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mes Groupes'),
        backgroundColor: primaryColor,
      ),
      bottomNavigationBar: BottomNav(indexSelection: 1),
      body: Container(
        margin: const EdgeInsets.only(left: 10, right: 20, top: 20),
        child: Column(
          children: [
            Expanded(
              child: allGroupes(
                groupeProvider,
                membreProvider,
                reunionsProvider,
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: (userProvider.userRole == 'utilisateur')
          ? FloatingActionButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const CreerGroupePage(),
                  ),
                );
              },
              backgroundColor: primaryColor,
              child: const Icon(Icons.add),
            )
          : null,
    );
  }

  Widget allGroupes(
    GroupeProvider groupeProvider,
    MembreProvider membreProvider,
    ReunionProvider reunionProvider,
  ) {
    if (groupeProvider.groupes.isEmpty) {
      return AppEmptyStates.groups();
    }

    return ListView.builder(
      itemCount: groupeProvider.groupes.length,
      itemBuilder: (context, index) {
        final groupe = groupeProvider.groupes[index];

        return FutureBuilder(
          future: membreProvider.countMembresByGroupe(groupe.id),
          builder: (context, asyncSnapshot) {
            final nbreMembre = asyncSnapshot.data ?? 0;

            return FutureBuilder(
              future: reunionProvider.countReunionByGroupe(groupe.id),
              builder: (context, asyncSnapshot) {
                final nbreReunions = asyncSnapshot.data ?? 0;
                return GroupeCard(
                  nbreReunion: nbreReunions,
                  nbreMembre: nbreMembre,
                  groupe: groupe,
                  detail: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => DetailGroupePage(
                          nomGroupe: groupe.nom,
                          dateCreationGroupe: groupe.dateCreation,
                          groupeId: groupe.id,
                          creatorId: groupe.creatorId,
                          userCluster: Provider.of<UserProvider>(
                            context,
                            listen: false,
                          ).userCluster,
                        ),
                      ),
                    );
                  },
                );
              },
            );
          },
        );
      },
    );
  }
}
