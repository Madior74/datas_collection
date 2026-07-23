import 'package:datas_collection/core/Widgets/build_info_item.dart';
import 'package:datas_collection/core/shared/theme/style.dart';
import 'package:datas_collection/features/credit/presentation/provider/credit_provider.dart';
import 'package:datas_collection/features/epargne/presentation/provider/epargne_provider.dart';
import 'package:datas_collection/features/membres/presentation/pages/ajout_membre.dart';
import 'package:datas_collection/features/membres/presentation/pages/detail_membre.dart';
import 'package:datas_collection/features/membres/presentation/provider/membre_provider.dart';
import 'package:datas_collection/core/shared/theme/colors.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class MembreByGroupe extends StatefulWidget {
  final String groupeId;
  final String cycleId;
  const MembreByGroupe({
    super.key,
    required this.groupeId,
    required this.cycleId,
  });

  @override
  State<MembreByGroupe> createState() => _MembreByGroupeState();
}

class _MembreByGroupeState extends State<MembreByGroupe> {
  //Method load data
  Future<void> _loadData() async {
    final membreProvider = context.read<MembreProvider>();
    final epargneProvider = context.read<EpargneProvider>();
    final creditProvider = context.read<CreditProvider>();

    await membreProvider.loadMembresByGroupe(widget.groupeId, widget.cycleId);
    if (!mounted) return;

    final membresIds = membreProvider.membres.map((m) => m.id).toList();

    if (membresIds.isEmpty) {
      epargneProvider.clearTotals();
      creditProvider.clearTotals();
      return;
    }

    await Future.wait([
      epargneProvider.loadEpargneTotalsByMembre(
        widget.groupeId,
        widget.cycleId,
        membresIds,
      ),
      creditProvider.loadCreditTotalsByMembre(
        widget.groupeId,
        widget.cycleId,
        membresIds,
      ),
    ]);
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await _loadData();
    });
  }

  @override
  Widget build(BuildContext context) {
    final membreProvider = Provider.of<MembreProvider>(context);
    final epargneProvider = Provider.of<EpargneProvider>(context);
    final creditProvider = Provider.of<CreditProvider>(context);

    if (membreProvider.isLoading ||
        epargneProvider.isLoading ||
        creditProvider.isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    return Scaffold(
      appBar: AppBar(
        iconTheme: const IconThemeData(color: Colors.white),
        centerTitle: true,
        backgroundColor: primaryColor,
        title: const Text(
          'Liste des membres',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
      ),

      body: Container(
        margin: const EdgeInsets.only(left: 10, right: 20, top: 20),
        child: Column(
          children: [
            Expanded(
              child: allMembres(
                membreProvider,
                epargneProvider,
                creditProvider,
              ),
            ),
          ],
        ),
      ),

      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) =>
                  NewMembre(groupeId: widget.groupeId, cycleId: widget.cycleId),
            ),
          );

          if (!mounted) return;
          await _loadData();
        },
        backgroundColor: primaryColor,
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget allMembres(
    MembreProvider membreProvider,
    EpargneProvider epargneProvider,
    CreditProvider creditProvider,
  ) {
    final membres = membreProvider.membres;

    if (membres.isEmpty) {
      return const Center(child: Text('Aucun membre trouvé.'));
    }

    return ListView.builder(
      itemCount: membres.length,
      itemBuilder: (context, index) {
        final membre = membres[index];
        final totalEpargne = epargneProvider.getEpargneTotalByMembre(membre.id);
        final totalCredit = creditProvider.getCreditTotalByMembre(membre.id);

        return GestureDetector(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => DetailMembre(
                  groupeId: widget.groupeId,
                  cycleId: widget.cycleId,
                  membreId: membre.id,
                ),
              ),
            );
          },
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(8.0),
              child: Column(
                children: [
                  Row(
                    children: [
                      CircleAvatar(
                        backgroundColor: primaryColor,
                        child: Text(
                          getInitials('${membre.prenom} ${membre.nom}'),
                          style: const TextStyle(color: Colors.white),
                        ),
                      ),
                      SizedBox(width: 15),
                      Expanded(child: Text('${membre.prenom} ${membre.nom}')),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: BuildInfoItem(
                          label: "Épargne",
                          value: totalEpargne.toStringAsFixed(2),
                          color: Colors.blue,
                          icon: Icons.checklist_rounded,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: BuildInfoItem(
                          label: "Crédit",
                          value: totalCredit.toStringAsFixed(2),
                          color: Colors.orange,
                          icon: Icons.account_balance_wallet,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  //function initial
}
