import 'package:datas_collection/features/cotisation_fonds/data/models/cotisation_fond.dart';
import 'package:datas_collection/features/cotisation_fonds/presentation/provider/cotisation_fonds_provider.dart';
import 'package:datas_collection/features/fond_soecial/data/models/fond_special_model.dart';
import 'package:datas_collection/features/fond_soecial/presentation/provider/fond_social_provider.dart';
import 'package:datas_collection/core/shared/theme/colors.dart';
import 'package:datas_collection/features/membres/presentation/provider/membre_provider.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

class DetailFondSocialPage extends StatefulWidget {
  final String groupeId;
  final String cycleId;
  final String fondId;
  final String nomFond;

  const DetailFondSocialPage({
    Key? key,
    required this.groupeId,
    required this.cycleId,
    required this.fondId,
    required this.nomFond,
  }) : super(key: key);

  @override
  State<DetailFondSocialPage> createState() => _DetailFondSocialPageState();
}

class _DetailFondSocialPageState extends State<DetailFondSocialPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadFond());
  }

  Future<void> _loadFond() async {
    await Provider.of<FondSocialProvider>(
      context,
      listen: false,
    ).loadFondById(widget.groupeId, widget.cycleId, widget.fondId);

    await Provider.of<CotisationFondsProvider>(
      context,
      listen: false,
    ).loadCotisationsByFond(widget.groupeId, widget.cycleId, widget.fondId);

    await Provider.of<MembreProvider>(
      context,
      listen: false,
    ).loadMembresByGroupe(widget.groupeId, widget.cycleId);

    if (mounted) return;
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<FondSocialProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.nomFond),
        backgroundColor: primaryColor,
        actions: [
          IconButton(
            icon: const Icon(Icons.delete),
            onPressed: () => _supprimerFond(context, provider),
          ),
        ],
      ),
      body: _buildBody(provider),
    );
  }

  Widget _buildBody(FondSocialProvider provider) {
    if (provider.isLoading && provider.fondActuel == null) {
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
              onPressed: () => provider.loadFondById(
                widget.groupeId,
                widget.cycleId,
                widget.fondId,
              ),
              child: const Text('Réessayer'),
            ),
          ],
        ),
      );
    }

    final fond = provider.fondActuel;
    if (fond == null) {
      return const Center(child: Text('Fond non trouvé'));
    }

    final dateFormatted = DateFormat('dd MMM yyyy').format(fond.dateCreation);
    print("Status fond:${fond.actif}");
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildInfoCard(fond, dateFormatted),
          const SizedBox(height: 24),
          _buildCotisationsSection(context, provider),
          const SizedBox(height: 24),
          _buildActionsCard(context, fond),
        ],
      ),
    );
  }

  Widget _buildInfoCard(FondSocial fond, String dateFormatted) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: primaryColor,
                  radius: 30,
                  child: Text(
                    fond.nom.isNotEmpty ? fond.nom[0].toUpperCase() : 'F',
                    style: const TextStyle(fontSize: 24, color: Colors.white),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        fond.nom,
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: fond.actif
                              ? Colors.green.withOpacity(0.1)
                              : Colors.red.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          fond.actif ? 'Actif' : 'Inactif',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: fond.actif ? Colors.green : Colors.red,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const Divider(height: 32),
            _buildInfoRow(
              Icons.money,
              'Montant obligatoire',
              '${fond.montantObligatoire.toStringAsFixed(0)} FCFA',
            ),
            const SizedBox(height: 12),
            _buildInfoRow(
              Icons.verified_user,
              'Type',
              fond.estObligatoire ? 'Obligatoire' : 'Optionnel',
            ),
            const SizedBox(height: 12),
            if (fond.description.isNotEmpty)
              _buildInfoRow(Icons.description, 'Description', fond.description),
            if (fond.description.isNotEmpty) const SizedBox(height: 12),
            _buildInfoRow(Icons.person, 'Créé par', fond.creePar),
            const SizedBox(height: 12),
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
          width: 140,
          child: Text(
            label,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ),
        Expanded(child: Text(value)),
      ],
    );
  }

  Widget _buildCotisationsSection(
    BuildContext context,
    FondSocialProvider fondProvider,
  ) {
    final cotisationsProvider = context.watch<CotisationFondsProvider>();
    final membreProvider = context.watch<MembreProvider>();

    final cotisations = cotisationsProvider.cotisationsParFond;

    if (cotisationsProvider.isLoading) {
      return const Card(
        child: Padding(
          padding: EdgeInsets.all(16),
          child: Center(child: CircularProgressIndicator()),
        ),
      );
    }

    if (cotisations.isEmpty) {
      return Card(
        elevation: 4,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Text(
            'Aucune cotisation enregistrée pour ce fond.',
            style: TextStyle(color: textSecondaryColor),
          ),
        ),
      );
    }

    final membresById = {
      for (final membre in membreProvider.membres) membre.id: membre,
    };

    final groupedByMembre = <String, List<CotisationFond>>{};
    for (final cotisation in cotisations) {
      groupedByMembre
          .putIfAbsent(cotisation.membreId, () => [])
          .add(cotisation);
    }

    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Cotisations du fond',
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            ...groupedByMembre.entries.map((entry) {
              final membre = membresById[entry.key];
              final membreName = membre != null
                  ? '${membre.prenom} ${membre.nom}'
                  : 'Membre ${entry.key}';

              final total = entry.value.fold<double>(
                0,
                (sum, cotisation) => sum + cotisation.montant,
              );

              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.grey.shade50,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      membreName,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                      ),
                    ),
                    const SizedBox(height: 8),
                    ...entry.value.map((cotisation) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 6),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                DateFormat(
                                  'dd MMM yyyy',
                                ).format(cotisation.dateCotisation),
                              ),
                            ),
                            Text(
                              '${cotisation.montant.toStringAsFixed(0)} FCFA',
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                    const Divider(),
                    Align(
                      alignment: Alignment.centerRight,
                      child: Text(
                        'Total : ${total.toStringAsFixed(0)} FCFA',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ],
        ),
      ),
    );
  }

  Widget _buildActionsCard(BuildContext context, FondSocial fond) {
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
              leading: const Icon(Icons.edit, color: Colors.blue),
              title: const Text('Modifier'),
              subtitle: const Text('Modifier les informations du fond'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => _modifierFond(context, fond),
            ),
            const Divider(),
            ListTile(
              leading: Icon(
                fond.actif ? Icons.toggle_on : Icons.toggle_off,
                color: fond.actif ? Colors.green : errorColor,
              ),
              title: Text(fond.actif ? 'Activé' : 'Désactivé'),
              subtitle: Text(
                fond.actif ? 'Désactiver ce fond' : 'Réactiver ce fond',
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: () {
                _toggleActif(fond);
                _loadFond();
              },
            ),
          ],
        ),
      ),
    );
  }

  void _modifierFond(BuildContext context, FondSocial fond) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Fonctionnalité à venir')));
  }

  Future<void> _toggleActif(FondSocial fond) async {
    final provider = context.read<FondSocialProvider>();
    final success = await provider.updateFond(
      widget.groupeId,
      widget.cycleId,
      fond.id!,
      {'actif': !fond.actif},
    );

    if (!mounted) return;
    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(fond.actif ? 'Fond désactivé' : 'Fond activé')),
      );
    } else if (provider.errorMessage != null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(provider.errorMessage!)));
    }
  }

  Future<void> _supprimerFond(
    BuildContext context,
    FondSocialProvider provider,
  ) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Supprimer le fond'),
        content: const Text(
          'Êtes-vous sûr de vouloir supprimer ce fond ? Cette action est irréversible.',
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
      final success = await provider.deleteFond(
        widget.groupeId,
        widget.fondId,
        widget.cycleId,
      );

      if (!mounted) return;
      if (success) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Fond supprimé avec succès')),
        );
      }
    }
  }
}
