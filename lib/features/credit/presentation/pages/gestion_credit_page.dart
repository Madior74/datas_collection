import 'package:datas_collection/core/shared/theme/colors.dart';
import 'package:datas_collection/features/credit/data/models/model_credit.dart';
import 'package:datas_collection/features/credit/presentation/pages/ajout_credit_page.dart';
import 'package:datas_collection/features/credit/presentation/provider/credit_provider.dart';
import 'package:datas_collection/features/credit/presentation/widgets/credit_card.dart';
import 'package:datas_collection/features/presence/data/models/presence_model.dart';
import 'package:datas_collection/features/presence/presentation/provider/presence_provider.dart';
import 'package:datas_collection/features/remboursement/presentation/pages/remboursement_by_credit_page.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class GestionCreditPage extends StatefulWidget {
  final String groupeId;
  final String cycleId;
  final String reunionId;
  final List<PresenceModel> membresPresents;

  const GestionCreditPage({
    super.key,
    required this.groupeId,
    required this.cycleId,
    required this.reunionId,
    required this.membresPresents,
  });

  @override
  State<GestionCreditPage> createState() => _GestionCreditPageState();
}

class _GestionCreditPageState extends State<GestionCreditPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadData());
  }

  Future<void> _loadData() async {
    final creditProvider = context.read<CreditProvider>();

    await creditProvider.loadCreditByGroupeCycleReunion(
      widget.groupeId,
      widget.cycleId,
      widget.reunionId,
    );
    if (!mounted) return;

    final presenceProvider = context.read<PresenceProvider>();
    presenceProvider.loadPresencesForReunion(widget.reunionId);
  }

  Future<void> _openAjoutCredit() async {
    final added = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (context) => AjoutCreditPage(
          groupeId: widget.groupeId,
          cycleId: widget.cycleId,
          reunionId: widget.reunionId,
          membresPresents: widget.membresPresents,
        ),
      ),
    );

    if (added == true && mounted) {
      await _loadData();
    }
  }

  String _membreLabel(String membreId) {
    for (final membre in widget.membresPresents) {
      if (membre.membreId == membreId) {
        return '${membre.prenomMembre} ${membre.nomMembre}';
      }
    }
    return 'Membre $membreId';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        actions: [
          IconButton(
            onPressed: () => _loadData(),
            icon: const Icon(Icons.refresh, color: Colors.white),
            tooltip: 'Actualiser',
          ),
          const SizedBox(width: 8),
        ],
        title: const Text('Gestion des crédits'),
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
      ),
      body: Consumer<CreditProvider>(
        builder: (context, provider, _) {
          if (provider.isLoading &&
              provider.creditsByGroupeCycleReunion.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }

          if (provider.creditsByGroupeCycleReunion.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.credit_card_outlined,
                      size: 56,
                      color: Colors.grey.shade400,
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Aucun crédit enregistré',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Appuyez sur + pour ajouter les crédits de cette réunion.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: textSecondaryColor),
                    ),
                  ],
                ),
              ),
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: provider.creditsByGroupeCycleReunion.length,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (context, index) {
              final credit = provider.creditsByGroupeCycleReunion[index];
              final prenomMembre = _membreLabel(credit.membreId);
              final membre = widget.membresPresents.map((mem) => mem.membreId);
              print(
                "membreId:${credit.membreId}  and membre.membreId :${widget.membresPresents}",
              );
              return CreditCard(
                membre: prenomMembre,
                credit: credit,
                onTap: () =>
                    _navigateToRemboursement(context, credit, prenomMembre),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _openAjoutCredit,
        backgroundColor: primaryColor,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  void _navigateToRemboursement(
    BuildContext context,
    ModelCredit credit,
    String prenomMembre,
  ) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => GestionRemboursementPage(
          groupeId: widget.groupeId,
          cycleId: widget.cycleId,
          credit: credit,
          reunionId: widget.reunionId,
          membreLabel: prenomMembre,
        ),
      ),
    );
  }
}
