import 'dart:io';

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
import 'package:datas_collection/features/reunions/export/export_dialog.dart';
import 'package:datas_collection/features/reunions/export/export_service.dart';
import 'package:datas_collection/features/reunions/presentation/provider/reunion_provider.dart';
import 'package:datas_collection/features/user/provider/user_provider.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:open_filex/open_filex.dart';
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';

class ReunionListPage extends StatefulWidget {
  const ReunionListPage({super.key});

  @override
  State<ReunionListPage> createState() => _ReunionListPageState();
}

class _ReunionListPageState extends State<ReunionListPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadData());
  }

  Future<void> _loadData() async {
    final reunionProvider = context.read<ReunionProvider>();
    final userProvider = context.read<UserProvider>();
    final presenceProvider = context.read<PresenceProvider>();
    final creditProvider = context.read<CreditProvider>();
    final epargneProvider = context.read<EpargneProvider>();
    await reunionProvider.getAllReunions();

    await userProvider.userData;
    final reunionIds = reunionProvider.reunions
        .map((reunion) => reunion.id)
        .toList();

    for (final reunion in reunionProvider.reunions) {
      await presenceProvider.loadPresenceCountsByGroupe(
        reunion.groupeId,
        reunion.cycleId,
        reunionIds,
      );
      await presenceProvider.loadPresencesForReunion(reunion.id);
      if (reunion.type.name == 'credit') {
        await creditProvider.loadCreditsByOnlyReunion(reunion.id);
      } else {
        await epargneProvider.loadEpargnesByOnlyReunion(reunion.id);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final reunionProvider = Provider.of<ReunionProvider>(context);
    final userProvider = Provider.of<UserProvider>(context);
    final presencesProvider = Provider.of<PresenceProvider>(context);
    final epargnesProvider = Provider.of<EpargneProvider>(context);
    final creditsProvider = Provider.of<CreditProvider>(context);

    if (reunionProvider.isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    return Scaffold(
      bottomNavigationBar: BottomNav(indexSelection: 2),
      appBar: AppBar(
        iconTheme: const IconThemeData(color: Colors.white),
        centerTitle: true,
        backgroundColor: primaryColor,
        title: const Text(
          ' Mes réunions',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),

        actions: [
          if (userProvider.userRole != 'utilisateur' &&  reunionProvider.reunions.length !=0)
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: TextButton.icon(
                style: ButtonStyle(backgroundColor: MaterialStateProperty.all<Color?>(Colors.green)),
                icon: const Icon(Icons.download, color: Colors.white),
                label: const Text(
                  'Exporter vers Excel',
                  style: TextStyle(
                    color: Colors.white,
                    fontStyle: FontStyle.italic,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                onPressed: () {
                  final allReunions = reunionProvider.reunions;
              
                  final availableClusters =
                      allReunions
                          .map((r) => r.userCluster)
                          .where((c) => c.isNotEmpty)
                          .toSet()
                          .toList()
                        ..sort();
                  final availableUsers =
                      allReunions
                          .map((r) => r.userEmail)
                          .where((e) => e.isNotEmpty)
                          .toSet()
                          .toList()
                        ..sort();
                  final availableGroups =
                      allReunions
                          .map((r) => r.groupeId)
                          .where((g) => g.isNotEmpty)
                          .toSet()
                          .toList()
                        ..sort();
                     
                  showDialog<ReunionExportSelection>(
                    context: context,
                    builder: (ctx) => ReunionExportDialog(
                      allReunions: allReunions,
                      availableClusters: availableClusters,
                      availableUsers: availableUsers,
                      availableGroups: availableGroups,
                    ),
                  ).then((selection) async {
                    if (selection == null || selection.reunions.isEmpty) {
                      return;
                    }
                    if (!context.mounted) return;
              
                    try {
                      final exportService = ExportService();
                      final bytes = exportService.exportToExcel(
                        reunions: selection.reunions,
                        presenceCounts: {
                          for (final r in selection.reunions)
                            r.id: presencesProvider.getPresenceCount(r.id),
                        },
                        epargneTotals: {
                          for (final r in selection.reunions)
                            r.id: epargnesProvider.getTotalEpargneForReunion(
                              r.id,
                            ),
                        },
                        creditTotals: {
                          for (final r in selection.reunions)
                            r.id: creditsProvider.getTotalCreditForReunion(r.id),
                        },
                        includePresence: selection.includePresence,
                      );
                      final fileName =
                          'exportation_des_reunions_${DateTime.now().millisecondsSinceEpoch}.xlsx';
                      final dir = await getApplicationDocumentsDirectory();
                      final file = File('${dir.path}/$fileName');
                      await file.writeAsBytes(bytes);
                      final result = await OpenFilex.open(file.path);
                      if (!context.mounted) return;
                      if (result.type != ResultType.done) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('Fichier enregistré : ${file.path}'),
                          ),
                        );
                      }
                    } catch (e) {
                      print("Erreur lors de l'exportation:$e");
                      if (!context.mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Erreur export : $e')),
                      );
                    }
                  });
                },
              ),
            ),
        ],
      ),

      body: Container(
        margin: const EdgeInsets.only(left: 10, right: 20, top: 20),
        child: Column(
          children: [
            Expanded(
              child: _allReunions(
                reunionProvider,
                creditsProvider,
                presencesProvider,
                epargnesProvider,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _allReunions(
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
            const Text("Chargement des épargnes ..."),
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
    if (reunionProvider.reunions.isEmpty) {
      return AppEmptyStates.meetings();
    }

    return ListView.builder(
      itemCount: reunionProvider.reunions.length,
      itemBuilder: (context, index) {
        final reunion = reunionProvider.reunions[index];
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

                    const SizedBox(width: 16),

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
}
