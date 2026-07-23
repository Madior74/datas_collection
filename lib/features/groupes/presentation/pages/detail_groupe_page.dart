import 'package:datas_collection/features/cycle/presentation/pages/liste_cycles_page.dart';
import 'package:datas_collection/features/groupes/data/models/groupe_model.dart';
import 'package:datas_collection/features/groupes/presentation/provider/groupe_provider.dart';
import 'package:datas_collection/core/shared/theme/colors.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

class DetailGroupePage extends StatefulWidget {
  final String groupeId;
  final String nomGroupe;
  final String creatorId;
  final String userCluster;
    final DateTime dateCreationGroupe;


  const DetailGroupePage({
    Key? key,
    required this.groupeId,
    required this.creatorId,
    required this.userCluster,
    required this.nomGroupe, required this.dateCreationGroupe,
  }) : super(key: key);

  @override
  State<DetailGroupePage> createState() => _DetailGroupePageState();
}

class _DetailGroupePageState extends State<DetailGroupePage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = Provider.of<GroupeProvider>(context, listen: false);
      provider.loadGroupeById(widget.groupeId);
    });
  }

  @override
  Widget build(BuildContext context) {
    final groupeProvider = Provider.of<GroupeProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Détail du groupe'),
        backgroundColor: primaryColor,
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () => _modifierGroupe(context),
          ),
          IconButton(
            icon: const Icon(Icons.delete),
            onPressed: () => _supprimerGroupe(context),
          ),
        ],
      ),
      body: _buildBody(groupeProvider),
    );
  }

  Widget _buildBody(GroupeProvider provider) {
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
              onPressed: () => provider.loadGroupeById(widget.groupeId),
              child: const Text('Réessayer'),
            ),
          ],
        ),
      );
    }
    final groupe = provider.groupeActuel;
    if (groupe == null) {
      return const Center(child: Text('Groupe non trouvé'));
    }
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildInfoCard(groupe),
          const SizedBox(height: 24),
          _buildActionsCard(context),
        ],
      ),
    );
  }

  Widget _buildInfoCard(Groupe groupe) {
    final dateFormatted = DateFormat('dd MMM yyyy').format(groupe.dateCreation);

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
                    groupe.nom.isNotEmpty ? groupe.nom[0].toUpperCase() : 'G',
                    style: const TextStyle(fontSize: 24, color: Colors.white),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        groupe.nom,
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: primaryColor.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          groupe.cluster,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: primaryColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const Divider(height: 32),
            _buildInfoRow(Icons.location_on, 'Village', groupe.village),
            const SizedBox(height: 12),
            _buildInfoRow(
              Icons.person_outline,
              'Président',
              groupe.nomPresident,
            ),
            const SizedBox(height: 12),
            _buildInfoRow(
              Icons.phone_outlined,
              'Tél. Président',
              groupe.telephonePresident,
            ),
            const SizedBox(height: 16),
            _buildInfoRow(Icons.calendar_today, 'Créé le', dateFormatted),
          ],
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
            ListTile(
              leading: const Icon(Icons.pie_chart, color: Colors.purple),
              title: const Text('Gérer les cycles'),
              subtitle: const Text(
                'Créer un cycle et accéder aux membres, réunions et cotisations',
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => _gererCycles(context),
            ),
          ],
        ),
      ),
    );
  }

  void _modifierGroupe(BuildContext context) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Fonctionnalité à venir')));
  }

  void _supprimerGroupe(BuildContext context) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Supprimer le groupe'),
        content: const Text(
          'Êtes-vous sûr de vouloir supprimer ce groupe ? Cette action est irréversible.',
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

    if (confirm == true) {
      final provider = context.read<GroupeProvider>();
      final success = await provider.deleteGroupe(
        widget.groupeId,
        widget.creatorId,
      );

      if (success && context.mounted) {
        Navigator.pop(context, true);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Groupe supprimé avec succès')),
        );
      }
    }
  }

  void _gererCycles(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ListeCyclesPage(
          groupeId: widget.groupeId,
          dateCreationGroupe: widget.dateCreationGroupe,
          nomGroupe: widget.nomGroupe,
        ),
      ),
    );
  }
}
