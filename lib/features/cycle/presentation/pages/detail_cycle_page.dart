import 'package:datas_collection/core/shared/theme/colors.dart';
import 'package:datas_collection/features/cycle/data/models/cycle_model.dart';
import 'package:datas_collection/features/cycle/presentation/provider/cycle_provider.dart';
import 'package:datas_collection/features/fond_soecial/presentation/pages/liste_fonds_sociaux_page.dart';
import 'package:datas_collection/features/membres/presentation/pages/membre_by_groupe.dart';
import 'package:datas_collection/features/reunions/presentation/pages/reunion_by_groupe.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

class DetailCyclePage extends StatefulWidget {
  final String groupeId;
  final String cycleId;
  final DateTime dateCreationGroupe;
  final String nomGroupe;

  const DetailCyclePage({
    super.key,
    required this.groupeId,
    required this.cycleId,
    required this.nomGroupe,
    required this.dateCreationGroupe,
  });

  @override
  State<DetailCyclePage> createState() => _DetailCyclePageState();
}

class _DetailCyclePageState extends State<DetailCyclePage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<CycleProvider>(
        context,
        listen: false,
      ).loadCycleById(widget.groupeId, widget.cycleId);
    });
  }

  @override
  Widget build(BuildContext context) {
    final cycleProvider = Provider.of<CycleProvider>(context);
    final cycle = cycleProvider.cycleActuel;

    return Scaffold(
      appBar: AppBar(
        title: Text('Cycle - ${widget.nomGroupe}'),
        backgroundColor: primaryColor,
        actions: [
          if (cycle != null && !cycle.actif)
            IconButton(
              icon: const Icon(Icons.play_arrow),
              tooltip: 'Activer ce cycle',
              onPressed: () => _activerCycle(context),
            ),
          IconButton(
            icon: const Icon(Icons.delete),
            onPressed: () => _supprimerCycle(context),
          ),
        ],
      ),
      body: _buildBody(cycleProvider),
    );
  }

  Widget _buildBody(CycleProvider provider) {
    if (provider.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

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
              onPressed: () =>
                  provider.loadCycleById(widget.groupeId, widget.cycleId),
              child: const Text('Réessayer'),
            ),
          ],
        ),
      );
    }

    final cycle = provider.cycleActuel;
    if (cycle == null) {
      return const Center(child: Text('Cycle non trouvé'));
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildInfoCard(cycle),
          const SizedBox(height: 24),
          _buildActionsCard(context),
        ],
      ),
    );
  }

  Widget _buildInfoCard(Cycle cycle) {
    final dateFormatted = DateFormat('dd MMM yyyy').format(cycle.dateCreation);

    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: primaryColor,
                  radius: 30,
                  child: Text(
                    '${cycle.numeroCycle}',
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Cycle ${cycle.numeroCycle}',
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      _buildStatusChip(cycle.actif),
                    ],
                  ),
                ),
              ],
            ),
            const Divider(height: 32),
            _buildInfoRow(Icons.pie_chart, 'Part', '${cycle.part}'),
            const SizedBox(height: 12),
            _buildInfoRow(Icons.person, 'Créateur', cycle.createurNom),
            const SizedBox(height: 12),
            _buildInfoRow(Icons.calendar_today, 'Créé le', dateFormatted),
          ],
        ),
      ),
    );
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
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: actif ? Colors.green : Colors.red,
        ),
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, size: 20, color: Colors.green),
        const SizedBox(width: 12),
        SizedBox(
          width: 100,
          child: Text(
            label,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ),
        Expanded(child: Text(value)),
      ],
    );
  }

  Widget _buildActionsCard(BuildContext context) {
    final cycle = context.read<CycleProvider>().cycleActuel;
    final isActif = cycle?.actif ?? false;

    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Actions',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            _buildActionTile(
              context,
              icon: Icons.people,
              color: Colors.blue,
              title: 'Gérer les membres',
              subtitle: 'Ajouter ou supprimer des membres',
              onTap: isActif ? () => _gererMembres(context) : null,
            ),
            const Divider(),
            _buildActionTile(
              context,
              icon: Icons.event,
              color: Colors.orange,
              title: 'Gérer les réunions',
              subtitle: 'Planifier et voir les réunions',
              onTap: isActif ? () => _gererReunions(context) : null,
            ),
            const Divider(),
            _buildActionTile(
              context,
              icon: Icons.payments,
              color: Colors.green,
              title: 'Gérer les contributions',
              subtitle: 'Suivi des cotisations et fonds sociaux',
              onTap: isActif ? () => _gererContributions(context) : null,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionTile(
    BuildContext context, {
    required IconData icon,
    required Color color,
    required String title,
    required String subtitle,
    VoidCallback? onTap,
  }) {
    final isDisabled = onTap == null;

    return ListTile(
      leading: Icon(icon, color: isDisabled ? Colors.grey : color),
      title: Text(
        title,
        style: TextStyle(
          color: isDisabled ? Colors.grey : null,
          fontWeight: isDisabled ? FontWeight.normal : FontWeight.w500,
        ),
      ),
      subtitle: Text(
        isDisabled
            ? 'Le cycle doit être actif pour accéder à cette fonctionnalité'
            : subtitle,
        style: TextStyle(
          color: isDisabled ? Colors.grey[400] : null,
          fontSize: isDisabled ? 12 : null,
        ),
      ),
      trailing: isDisabled
          ? const Icon(Icons.lock, color: Colors.grey, size: 18)
          : const Icon(Icons.chevron_right),
      onTap: onTap,
    );
  }

  void _gererMembres(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) =>
            MembreByGroupe(groupeId: widget.groupeId, cycleId: widget.cycleId),
      ),
    );
  }

  void _gererReunions(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ReunionByGroupe(
          dateCreationGroupe: widget.dateCreationGroupe,

          groupeId: widget.groupeId,
          cycleId: widget.cycleId,
          nomGroupe: widget.nomGroupe,
        ),
      ),
    );
  }

  void _gererContributions(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ListeFondsSociauxPage(
          cycleId: widget.cycleId,
          groupeId: widget.groupeId,
          nomGroupe: widget.nomGroupe,
        ),
      ),
    );
  }

  Future<void> _supprimerCycle(BuildContext context) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Supprimer le cycle'),
        content: const Text(
          'Êtes-vous sûr de vouloir supprimer ce cycle ? Cette action est irréversible.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Annuler'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );

    if (confirm != true || !context.mounted) return;

    final provider = context.read<CycleProvider>();
    final success = await provider.deleteCycle(widget.groupeId, widget.cycleId);

    if (success && context.mounted) {
      Navigator.pop(context, true);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Cycle supprimé avec succès')),
      );
    }
  }

  //methode
  Future<void> _activerCycle(BuildContext context) async {
    final cycle = context.read<CycleProvider>().cycleActuel;
    if (cycle == null) return;

    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        icon: const Icon(
          Icons.warning_amber_rounded,
          color: Colors.orange,
          size: 48,
        ),
        title: Text('Activer le cycle ${cycle.numeroCycle} ?'),
        content: const Text(
          'Cela désactivera le cycle actuellement actif. Continuer ?',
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
    final success = await provider.activateCycle(widget.groupeId, cycle.id);

    if (!mounted) return;

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Cycle ${cycle.numeroCycle} activé'),
          backgroundColor: const Color(0xFF10B981),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(provider.errorMessage ?? 'Erreur'),
          backgroundColor: const Color(0xFFEF4444),
        ),
      );
    }
  }
}
