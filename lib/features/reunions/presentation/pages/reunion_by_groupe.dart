import 'package:datas_collection/core/Widgets/app_empty_states.dart';
import 'package:datas_collection/core/Widgets/bottom_navigation.dart';
import 'package:datas_collection/core/Widgets/build_info_item.dart';
import 'package:datas_collection/core/shared/theme/colors.dart';
import 'package:datas_collection/features/credit/presentation/pages/gestion_credit_page.dart';
import 'package:datas_collection/features/credit/presentation/provider/credit_provider.dart';
import 'package:datas_collection/features/epargne/presentation/pages/gestion_epargne_page.dart';
import 'package:datas_collection/features/epargne/presentation/provider/epargne_provider.dart';
import 'package:datas_collection/features/membres/presentation/provider/membre_provider.dart';
import 'package:datas_collection/features/presence/presentation/pages/presence_page.dart';
import 'package:datas_collection/features/presence/presentation/provider/presence_provider.dart';
import 'package:datas_collection/features/reunions/presentation/pages/new_reunion_page.dart';
import 'package:datas_collection/features/reunions/presentation/provider/reunion_provider.dart';
import 'package:datas_collection/features/user/provider/user_provider.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

class ReunionByGroupe extends StatefulWidget {
  final String groupeId;
  final String cycleId;
  final String nomGroupe;
  final DateTime dateCreationGroupe;
  const ReunionByGroupe({
    super.key,
    required this.groupeId,
    required this.cycleId,
    required this.nomGroupe,
    required this.dateCreationGroupe,
  });

  @override
  State<ReunionByGroupe> createState() => _ReunionByGroupeState();
}

class _ReunionByGroupeState extends State<ReunionByGroupe> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadData());
  }

  Future<void> _loadData() async {
    final reunionProvider = context.read<ReunionProvider>();
    final presenceProvider = context.read<PresenceProvider>();
    final creditProvider = context.read<CreditProvider>();
    final epargneProvider = context.read<EpargneProvider>();
    final userProvider = context.read<UserProvider>();
    await reunionProvider.loadReunionByGroupe(widget.groupeId, widget.cycleId);
    //reunionIds
    final reunionIds = reunionProvider.reunionsByGroupes
        .map((reunion) => reunion.id)
        .toList();
    await presenceProvider.loadPresenceCountsByGroupe(
      widget.groupeId,
      widget.cycleId,
      reunionIds,
    );

    for (final reunion in reunionProvider.reunionsByGroupes) {
      await presenceProvider.loadPresencesForReunion(reunion.id);

      if (reunion.type.name == 'credit') {
        await creditProvider.loadCreditsByOnlyReunion(reunion.id);
      } else {
        await epargneProvider.loadEpargnesByOnlyReunion(reunion.id);
      }
    }

    await userProvider.userData;
  }

  @override
  Widget build(BuildContext context) {
    final reunionProvider = Provider.of<ReunionProvider>(context);
    final presencesProvider = Provider.of<PresenceProvider>(context);
    final epargnesProvider = Provider.of<EpargneProvider>(context);
    final creditsProvider = Provider.of<CreditProvider>(context);
    final userProvider = context.read<UserProvider>();

    if (reunionProvider.isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    return Scaffold(
      bottomNavigationBar: BottomNav(indexSelection: 0),
      appBar: AppBar(
        iconTheme: const IconThemeData(color: Colors.white),
        centerTitle: true,
        backgroundColor: primaryColor,
        title: Text(
          'Réunions du groupe ${widget.nomGroupe}',
          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
      ),

      body: Container(
        margin: const EdgeInsets.only(left: 10, right: 20, top: 20),
        child: Column(
          children: [
            Expanded(
              child: _reunionsByCycle(
                reunionProvider,
                creditsProvider,
                presencesProvider,
                epargnesProvider,
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: (userProvider.userRole == 'utilisateur')
          ? FloatingActionButton(
              heroTag: null,
              child: const Icon(Icons.add, color: Colors.white),
              onPressed: () => Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                  builder: (context) => NewReunionPage(
                    groupeId: widget.groupeId,
                    cycleId: widget.cycleId,
                    nomGroupe: widget.nomGroupe,
                    dateCreationGroupe: widget.dateCreationGroupe,
                  ),
                ),
              ),
            )
          : null,
    );
  }

  Widget _reunionsByCycle(
    ReunionProvider reunionProvider,
    CreditProvider creditsProvider,
    PresenceProvider presencesProvider,
    EpargneProvider epargnesProvider,
  ) {
    if (presencesProvider.isLoading) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,

          children: [
            CircularProgressIndicator(color: primaryColor),
            const SizedBox(height: 16),
            const Text("Chargement des présences ..."),
          ],
        ),
      );
    }
    if (epargnesProvider.isLoading && epargnesProvider.epargnes.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(color: primaryColor),
            const SizedBox(height: 16),
            Text("Chargement des épargnes ..."),
          ],
        ),
      );
    }
    if (creditsProvider.isLoading) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,

          children: [
            CircularProgressIndicator(color: primaryColor),
            const SizedBox(height: 16),
            const Text("Chargement des crédit ..."),
          ],
        ),
      );
    }

    if (reunionProvider.errorMessage != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 48, color: Colors.red),
            const SizedBox(height: 16),
            Text('Erreur : ${reunionProvider.errorMessage}'),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => reunionProvider.getAllReunions(),
              child: const Text('Réessayer'),
            ),
          ],
        ),
      );
    }
    if (reunionProvider.reunionsByGroupes.isEmpty) {
      return AppEmptyStates.meetings();
    }

    return ListView.builder(
      itemCount: reunionProvider.reunionsByGroupes.length,
      itemBuilder: (context, index) {
        final reunion = reunionProvider.reunionsByGroupes[index];
        // Récupérer le comptage depuis le cache

        String title;
        if (reunion.type.name == 'credit') {
          title = 'Réunion à ${reunion.type.name}';
        } else {
          title = 'Réunion d\'${reunion.type.name}';
        }
        final isCreditReunion = reunion.type.name == 'credit';
        final montantTotal = isCreditReunion
            ? creditsProvider.getTotalCreditForReunion(reunion.id)
            : epargnesProvider.getTotalEpargneForReunion(reunion.id);

        return Card(
          margin: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: primaryColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(
                        Icons.meeting_room,
                        color: primaryColor,
                        size: 18,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            title,
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 15,
                              color: textPrimaryColor,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Date: ${formatDate(reunion.date)}',
                            style: TextStyle(
                              fontSize: 13,
                              color: textSecondaryColor,
                            ),
                          ),
                          const SizedBox(height: 16),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    IconButton(
                      onPressed: () {
                        _confirmDelete(reunionProvider, reunion.id);
                      },
                      icon: Icon(Icons.delete, color: Colors.red.shade400),
                    ),
                  ],
                ),
                Row(
                  children: [
                    Expanded(
                      child: BuildInfoItem(
                        label: "Liste des présences",
                        value: presencesProvider
                            .getPresenceCount(reunion.id)
                            .toString(),
                        color: Colors.blue,
                        onTap: () async {
                          final membreProvider = context.read<MembreProvider>();
                          await membreProvider.loadMembresByGroupe(
                            reunion.groupeId,
                            reunion.cycleId,
                          );
                          if (!context.mounted) return;
                          final _membres = membreProvider.membres;
                          if (_membres.isEmpty) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Liste des membres est vides'),
                              ),
                            );
                          }
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => PresencePage(
                                reunion: reunion,
                                membres: _membres,
                              ),
                            ),
                          );
                        },
                        icon: Icons.checklist_rounded,
                      ),
                    ),

                    SizedBox(width: 16),

                    Expanded(
                      child: BuildInfoItem(
                        label: isCreditReunion ? 'Crédits' : 'Epargnes',
                        value: '${montantTotal.toStringAsFixed(2)} FCFA',
                        color: isCreditReunion
                            ? const Color(0xFF6366F1)
                            : Colors.green,
                        onTap: () async {
                          final membreProvider = context.read<MembreProvider>();
                          await membreProvider.loadMembresByGroupe(
                            reunion.groupeId,
                            reunion.cycleId,
                          );
                          if (!context.mounted) return;
                          if (reunion.type.name == 'epargne') {
                            Navigator.pushReplacement(
                              context,
                              MaterialPageRoute(
                                builder: (context) => GestionEpargnePage(
                                  cycleId: reunion.cycleId,
                                  reunionId: reunion.id,
                                  membresPresents: presencesProvider.presences,
                                  groupeId: reunion.groupeId,
                                ),
                              ),
                            );
                          } else {
                            Navigator.pushReplacement(
                              context,
                              MaterialPageRoute(
                                builder: (context) => GestionCreditPage(
                                  cycleId: reunion.cycleId,
                                  reunionId: reunion.id,
                                  membresPresents: presencesProvider.presences,
                                  groupeId: reunion.groupeId,
                                ),
                              ),
                            );
                          }
                        },
                        icon: isCreditReunion
                            ? Icons.credit_card
                            : Icons.savings,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  String formatDate(DateTime date) {
    final DateFormat formatter = DateFormat('dd MMM yyyy');
    return formatter.format(date);
  }

  // Supprimer une reunion
  void _confirmDelete(ReunionProvider reunionProvider, String reunionId) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text("Confirmation"),
          content: const Text(
            "Êtes-vous sûr de vouloir supprimer cette réunion ?",
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(dialogContext).pop();
              },
              child: const Text('Annuler'),
            ),
            TextButton(
              onPressed: () async {
                Navigator.of(dialogContext).pop();
                try {
                  final success = await reunionProvider.deleteReunion(
                    widget.groupeId,
                    widget.cycleId,
                    reunionId,
                  );
                  if (!success && mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          reunionProvider.errorMessage ??
                              "Erreur lors de la suppression",
                        ),
                      ),
                    );
                  }
                  if (mounted) {
                    _loadData();
                  }
                } catch (e) {
                  if (mounted) {
                    ScaffoldMessenger.of(
                      context,
                    ).showSnackBar(SnackBar(content: Text("Erreur: $e")));
                  }
                }
              },
              child: Text('Supprimer', style: TextStyle(color: myredColor)),
            ),
          ],
        );
      },
    );
  }
}
