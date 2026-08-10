import 'package:datas_collection/core/Widgets/build_info_item.dart';
import 'package:datas_collection/features/cycle/data/models/cycle_model.dart';
import 'package:datas_collection/features/cycle/presentation/provider/cycle_provider.dart';
import 'package:datas_collection/features/cycle/presentation/pages/creer_cycle_page.dart';
import 'package:datas_collection/features/cycle/presentation/pages/detail_cycle_page.dart';
import 'package:datas_collection/core/shared/theme/colors.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

class ListeCyclesPage extends StatefulWidget {
  final String groupeId;
  final String nomGroupe;
  final DateTime dateCreationGroupe;

  const ListeCyclesPage({
    Key? key,
    required this.groupeId,
    required this.nomGroupe,
    required this.dateCreationGroupe,
  }) : super(key: key);

  @override
  State<ListeCyclesPage> createState() => _ListeCyclesPageState();
}

class _ListeCyclesPageState extends State<ListeCyclesPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<CycleProvider>(
        context,
        listen: false,
      ).loadCyclesByGroupe(widget.groupeId);
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<CycleProvider>(context);

    if (provider.isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      appBar: AppBar(
        title: Text('Cycles - ${widget.nomGroupe}'),
        backgroundColor: primaryColor,
      ),
      body: _buildBody(provider),
      floatingActionButton: FloatingActionButton(
        heroTag: null,
        onPressed: () => _navigateToCreate(context),
        backgroundColor: primaryColor,
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildBody(CycleProvider provider) {
    final cycles = provider.cycles;

    if (provider.errorMessage != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 48, color: Colors.red),
            const SizedBox(height: 16),
            Text('Erreur : ${provider.errorMessage}'),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => provider.loadCyclesByGroupe(widget.groupeId),
              child: const Text('Réessayer'),
            ),
          ],
        ),
      );
    }

    if (cycles.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.pie_chart_outline, size: 64, color: Colors.grey[400]),
            const SizedBox(height: 16),
            Text(
              'Aucun cycle',
              style: TextStyle(fontSize: 20, color: Colors.grey[700]),
            ),
            const SizedBox(height: 8),
            Text(
              'Créez votre premier cycle',
              style: TextStyle(fontSize: 14, color: Colors.grey[500]),
            ),
          ],
        ),
      );
    }
    final hasActive = cycles.any((c) => c.actif);
    if (!hasActive) {
      return Column(
        children: [
          Container(
            margin: const EdgeInsets.all(16),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.orange.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.orange.withOpacity(0.3)),
            ),
            child: Row(
              children: [
                const Icon(Icons.warning_amber_rounded, color: Colors.orange),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Aucun cycle actif. Activez un cycle pour effectuer des actions.',
                    style: TextStyle(color: Colors.orange[900]),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: cycles.length,
              itemBuilder: (context, index) {
                final cycle = cycles[index];
                return _buildCycleCard(cycle);
              },
            ),
          ),
        ],
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: cycles.length,
      itemBuilder: (context, index) {
        final cycle = cycles[index];
        return _buildCycleCard(cycle);
      },
    );
  }

  Widget _buildCycleCard(Cycle cycle) {
    final provider = Provider.of<CycleProvider>(context, listen: false);
    final isActif = cycle.actif;

    return InkWell(
      onTap: () => _navigateToDetail(context, cycle),
      borderRadius: BorderRadius.circular(16),
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.06),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: primaryColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(Icons.pie_chart, color: primaryColor, size: 24),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Cycle ${cycle.numeroCycle}',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Part: ${cycle.part}',
                          style: TextStyle(
                            fontSize: 13,
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                  ),
                  _buildStatusChip(cycle.actif),
                  const SizedBox(width: 8),
                  Icon(Icons.chevron_right, color: Colors.grey[400]),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: BuildInfoItem(
                      icon: Icons.calendar_today,
                      label: 'Créé le',
                      value: DateFormat('dd MMM yyyy').format(cycle.dateCreation),
                      color: Colors.blue,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: BuildInfoItem(
                      icon: Icons.person,
                      label: 'Créateur',
                      value: cycle.createurNom.isNotEmpty
                          ? cycle.createurNom
                          : 'Inconnu',
                      color: Colors.green,
                    ),
                  ),
                ],
              ),
              // NOUVEAU : bouton d'activation
              const SizedBox(height: 12),
              if (!isActif)
                ElevatedButton.icon(
                  onPressed: provider.isLoading
                      ? null
                      : () => _activerCycle(context, cycle),
                  icon: const Icon(Icons.play_arrow, size: 18),
                  label: const Text('Activer ce cycle'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    foregroundColor: Colors.white,
                  ),
                )
              else
                Container(
                  padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
                  decoration: BoxDecoration(
                    color: Colors.green.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Text(
                    'Cycle actif',
                    style: TextStyle(
                      color: Colors.green,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  void _navigateToDetail(BuildContext context, Cycle cycle) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => DetailCyclePage(
          groupeId: widget.groupeId,
          dateCreationGroupe: widget.dateCreationGroupe,
          cycleId: cycle.id,
          nomGroupe: widget.nomGroupe,
        ),
      ),
    ).then((deleted) {
      if (mounted && deleted == true) {
        Provider.of<CycleProvider>(
          context,
          listen: false,
        ).loadCyclesByGroupe(widget.groupeId);
      }
    });
  }

  Widget _buildStatusChip(bool actif) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: actif
            ? Colors.green.withOpacity(0.1)
            : Colors.red.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        actif ? 'Actif' : 'Inactif',
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: actif ? Colors.green : Colors.red,
        ),
      ),
    );
  }

  void _navigateToCreate(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => CreerCyclePage(groupeId: widget.groupeId),
      ),
    ).then((_) {
      if (mounted) {
        Provider.of<CycleProvider>(
          context,
          listen: false,
        ).loadCyclesByGroupe(widget.groupeId);
      }
    });
  }

  //methode
  Future<void> _activerCycle(BuildContext context, Cycle cycle) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        icon: const Icon(Icons.warning_amber_rounded, color: Colors.orange, size: 48),
        title: Text('Activer le cycle ${cycle.numeroCycle} ?'),
        content: const Text(
          'Cela désactivera le cycle actuellement actif. '
          'Cette action est irréversible. Continuer ?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
            child: const Text('Activer'),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    final provider = context.read<CycleProvider>();
    final success = await provider.activateCycle(
      widget.groupeId,
      cycle.id,
    );

    if (!mounted) return;

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Cycle ${cycle.numeroCycle} activé avec succès'),
          backgroundColor: const Color(0xFF10B981),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(provider.errorMessage ?? 'Erreur lors de l\'activation'),
          backgroundColor: const Color(0xFFEF4444),
        ),
      );
    }
  }
}
