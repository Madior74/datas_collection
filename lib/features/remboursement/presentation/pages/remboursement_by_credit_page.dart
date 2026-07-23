import 'package:datas_collection/core/Widgets/build_info_item.dart';
import 'package:datas_collection/core/shared/theme/colors.dart';
import 'package:datas_collection/core/shared/theme/style.dart';
import 'package:datas_collection/features/credit/data/models/model_credit.dart';
import 'package:datas_collection/features/credit/presentation/provider/credit_provider.dart';
import 'package:datas_collection/features/remboursement/data/models/model_remboursement.dart';
import 'package:datas_collection/features/remboursement/presentation/pages/ajout_remboursement_page.dart';
import 'package:datas_collection/features/remboursement/presentation/provider/remboursement_provider.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

const _remboursementColor = Color(0xFF10B981);

class GestionRemboursementPage extends StatefulWidget {
  final ModelCredit credit;
  final String groupeId;
  final String cycleId;
  final String reunionId;
  final String membreLabel;

  const GestionRemboursementPage({
    super.key,
    required this.credit,
    required this.groupeId,
    required this.cycleId,
    required this.reunionId,
    required this.membreLabel,
  });

  @override
  State<GestionRemboursementPage> createState() =>
      _GestionRemboursementPageState();
}

class _GestionRemboursementPageState extends State<GestionRemboursementPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadData());
  }

  Future<void> _loadData() async {
    final remProv = context.read<RemboursementProvider>();
    final creditProv = context.read<CreditProvider>();

    //chargement
    await remProv.loadRemboursementsByCredit(
      groupeId: widget.groupeId,
      cycleId: widget.cycleId,
      reunionId: widget.reunionId,
      creditId: widget.credit.id,
    );
    if (!mounted) return;
    await creditProv.getCreditById(
      widget.groupeId,
      widget.cycleId,
      widget.reunionId,
      widget.credit.id,
    );
  }

  Future<void> _openAjout() async {
    final added = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (context) => AjoutRemboursementPage(
          credit: widget.credit,
          groupeId: widget.groupeId,
          cycleId: widget.cycleId,
          reunionId: widget.reunionId,
          membreLabel: widget.membreLabel,
        ),
      ),
    );

    if (added == true && mounted) {
      await _loadData();
    }
  }

  Future<void> _delete(ModelRemboursement remboursement) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Supprimer le remboursement'),
        content: const Text(
          'Voulez-vous vraiment supprimer ce remboursement ?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Annuler'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text(
              'Supprimer',
              style: TextStyle(color: Color(0xFFEF4444)),
            ),
          ),
        ],
      ),
    );

    if (confirm != true || !mounted) return;

    await Provider.of<RemboursementProvider>(
      context,
      listen: false,
    ).deleteRemboursement(
      groupeId: widget.groupeId,
      cycleId: widget.cycleId,
      reunionId: widget.reunionId,
      creditId: widget.credit.id,
      remboursementId: remboursement.id,
    );
  }

  @override
  Widget build(BuildContext context) {
    final currencyFormat = NumberFormat('#,##0', 'fr_FR');
    final remboursementProvider = Provider.of<RemboursementProvider>(context);
    final creditProvider = Provider.of<CreditProvider>(context);
    final creditTotalByMembre = widget.credit?.montant;
    if (remboursementProvider.isLoading) {
      return const Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircularProgressIndicator(),
              Text("Chargement des remboursements"),
            ],
          ),
        ),
      );
    }

    if (creditProvider.isLoading) {
      return const Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircularProgressIndicator(),
              Text("Chargement des crédits"),
            ],
          ),
        ),
      );
    }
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
        title: const Text('Remboursement du crédit'),
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
      ),
      body: Container(
        margin: const EdgeInsets.only(left: 10, right: 20, top: 20),
        child: Column(
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(8.0),
                child: Column(
                  children: [
                    Row(
                      children: [
                        CircleAvatar(
                          backgroundColor: primaryColor,
                          child: Text(
                            getInitials(widget.membreLabel),
                            style: const TextStyle(color: Colors.white),
                          ),
                        ),
                        SizedBox(width: 15),
                        Expanded(child: Text(widget.membreLabel)),
                      ],
                    ),
                    const SizedBox(height: 10),

                    Row(
                      children: [
                        Expanded(
                          child: BuildInfoItem(
                            label: "Crédit empreunté",
                            value: creditTotalByMembre.toString(),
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
            Expanded(
              child: _remboursementByCredit(
                remboursementProvider,
                creditProvider,
              ),
            ),
          ],
        ),
      ),

      floatingActionButton: FloatingActionButton(
        onPressed: _openAjout,
        backgroundColor: primaryColor,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  Widget _remboursementByCredit(
    RemboursementProvider remboursementProvider,
    CreditProvider creditProvider,
  ) {
    if (remboursementProvider.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (remboursementProvider.remboursements.isEmpty) {
      return const Center(child: Text('Aucun remboursement trouvé.'));
    }
    final rembs = remboursementProvider.remboursements;
    return ListView.builder(
      itemCount: rembs.length,
      itemBuilder: (context, index) {
        final remb = rembs[index];
        final dateFormatted = DateFormat(
          'dd MMM yyyy',
        ).format(remb.dateRemboursement);

        return Card(
          child: Padding(
            padding: const EdgeInsets.all(8.0),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: BuildInfoItem(
                        label: "Montant Remboursé",
                        value: remb.montant.toString(),
                        color: Colors.blue,
                        icon: Icons.checklist_rounded,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.date_range),
                        SizedBox(width: 10),
                        Text("Date De remboursement"),
                      ],
                    ),
                    Text(dateFormatted),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
