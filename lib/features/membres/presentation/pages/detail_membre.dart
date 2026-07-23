import 'package:datas_collection/core/shared/theme/style.dart';
import 'package:datas_collection/features/credit/presentation/provider/credit_provider.dart';
import 'package:datas_collection/features/epargne/presentation/provider/epargne_provider.dart';
import 'package:datas_collection/features/membres/data/models/membre_model.dart';
import 'package:datas_collection/features/membres/presentation/provider/membre_provider.dart';
import 'package:datas_collection/core/shared/theme/colors.dart';
import 'package:datas_collection/features/reunions/data/models/reunion_model.dart';
import 'package:datas_collection/features/reunions/data/models/type_reunion.dart';
import 'package:datas_collection/features/reunions/presentation/provider/reunion_provider.dart';
import 'package:datas_collection/features/presence/presentation/provider/presence_provider.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

class DetailMembre extends StatefulWidget {
  final String membreId;
  final String groupeId;
  final String cycleId;
  const DetailMembre({
    super.key,
    required this.membreId,
    required this.groupeId,
    required this.cycleId,
  });

  @override
  State<DetailMembre> createState() => _DetailMembreState();
}

class _DetailMembreState extends State<DetailMembre> {
  List<ReunionModel> _reunions = [];
  Map<String, bool?> _reunionPresenceStatus = {};
  bool _isLoadingReunions = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadData();
    });
  }

  Future<void> _loadData() async {
    final membreProvider = Provider.of<MembreProvider>(context, listen: false);
    await membreProvider.loadMembreById(
      widget.groupeId,
      widget.cycleId,
      widget.membreId,
    );
    if (!mounted) return;
    final creditProvider = Provider.of<CreditProvider>(context, listen: false);
    await creditProvider.getMontantCreditByMembreByReunion(
      widget.groupeId,
      widget.cycleId,
      widget.membreId,
    );
    if (!mounted) return;
    final epargneProvider = Provider.of<EpargneProvider>(
      context,
      listen: false,
    );

    await epargneProvider.getMontantEpargneByReunion(
      widget.groupeId,
      widget.cycleId,
      widget.membreId,
    );
    if (!mounted) return;

    await _loadReunions();
  }

  Future<void> _loadReunions() async {
    setState(() => _isLoadingReunions = true);
    try {
      final reunionProvider = Provider.of<ReunionProvider>(
        context,
        listen: false,
      );
      await reunionProvider.loadReunionByGroupe(
        widget.groupeId,
        widget.cycleId,
      );

      if (!mounted) return;

      final membre = Provider.of<MembreProvider>(
        context,
        listen: false,
      ).membreActuel;
      if (membre != null) {
        final presenceProvider = Provider.of<PresenceProvider>(
          context,
          listen: false,
        );
        final Map<String, bool?> statuses = {};

        for (final reunion in reunionProvider.reunions) {
          statuses[reunion.id] = await presenceProvider.checkPresence(
            groupeId: widget.groupeId,
            cycleId: widget.cycleId,
            reunionId: reunion.id,
            membreId: membre.id,
          );
        }

        if (mounted) {
          setState(() {
            _reunions = reunionProvider.reunions;
            _reunionPresenceStatus = statuses;
          });
        }
      }
    } finally {
      if (mounted) {
        setState(() => _isLoadingReunions = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final membreProvider = Provider.of<MembreProvider>(context);
    final creditProvider = Provider.of<CreditProvider>(context);
    final epargneProvider = Provider.of<EpargneProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Détail de la personne'),
        backgroundColor: primaryColor,
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () => _modifierPersonne(context),
          ),
          IconButton(
            icon: const Icon(Icons.delete),
            onPressed: () => _supprimerPersonne(context),
          ),
        ],
      ),
      body: _buildBody(membreProvider, creditProvider, epargneProvider),
    );
  }

  void _modifierPersonne(BuildContext context) {}

  void _supprimerPersonne(BuildContext context) {}

  Widget? _buildBody(
    MembreProvider membreProvider,
    CreditProvider creditProvider,
    EpargneProvider epargneProvider,
  ) {
    if (membreProvider.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (membreProvider.errorMessage != null) {
      print(
        "Erreur lors du chargement du membre : ${membreProvider.errorMessage}",
      );
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 48, color: Colors.red),
            const SizedBox(height: 16),
            Text('Erreur : ${membreProvider.errorMessage}'),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => membreProvider.loadMembreById(
                widget.groupeId,
                widget.cycleId,
                widget.membreId,
              ),
              child: const Text('Réessayer'),
            ),
          ],
        ),
      );
    }

    final membre = membreProvider.membreActuel;
    if (membre == null) {
      return const Center(child: Text('Membre non trouvé'));
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildInfoCard(membre),
          const SizedBox(height: 24),
          _buildReunionsCard(creditProvider, epargneProvider),
        ],
      ),
    );
  }

  _buildInfoCard(MembreModel membre) {
    final dateFormatted = DateFormat('dd MMM yyyy').format(membre.dateAdhesion);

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
                    getInitials('${membre.prenom} ${membre.nom}'),
                    style: const TextStyle(fontSize: 24, color: Colors.white),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${membre.prenom} ${membre.nom}',
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            // _buildInfoRow(Icons.phone, 'Téléphone', membre.telephone),
            const Divider(height: 32),
            _buildInfoRow(Icons.phone, 'Télephone', '${membre.telephone}'),
            const SizedBox(height: 16),
            _buildInfoRow(
              Icons.calendar_today,
              'Date d\'adhesion',
              dateFormatted,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildReunionsCard(
    CreditProvider creditProvider,
    EpargneProvider epargneProvider,
  ) {
    if (_isLoadingReunions) {
      return Card(
        elevation: 4,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: const Padding(
          padding: EdgeInsets.all(16),
          child: Center(child: CircularProgressIndicator()),
        ),
      );
    }

    if (_reunions.isEmpty) {
      return Card(
        elevation: 4,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: const Padding(
          padding: EdgeInsets.all(16),
          child: Text('Aucune réunion pour ce groupe.'),
        ),
      );
    }

    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Liste des réunions',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: textPrimaryColor,
              ),
            ),
            const SizedBox(height: 16),
            ..._reunions.asMap().entries.map((entry) {
              final reunion = entry.value;
              final isPresent = _reunionPresenceStatus[reunion.id];
              final dateFormatted = DateFormat(
                'dd MMM yyyy',
              ).format(reunion.date);
              final typeLabel =
                  reunion.type.name[0].toUpperCase() +
                  reunion.type.name.substring(1);
              final typeReunion = reunion.type;
              final creditMap = creditProvider.creditMembreParReunion;
              final epargneMap = epargneProvider.epargneMembreParReuion;
              final montantCredit = creditMap[reunion.id.toString()];
              final montantEpargne = epargneMap[reunion.id.toString()];

              return Column(
                children: [
                  Row(
                    children: [
                      Icon(Icons.meeting_room, color: primaryColor, size: 20),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Réunion de $typeLabel',
                              style: TextStyle(
                                fontWeight: FontWeight.w500,
                                color: textPrimaryColor,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                Text(
                                  'Date: $dateFormatted',
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: textSecondaryColor,
                                  ),
                                ),
                              ],
                            ),

                            //Motant du credit
                            Row(
                              children: [
                                Text(
                                  "Montant:",
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: textSecondaryColor,
                                  ),
                                ),
                                SizedBox(width: 15),
                                if (typeReunion == TypeReunion.credit)
                                  Text(montantCredit.toString())
                                else
                                  Text(montantEpargne.toString()),
                              ],
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: isPresent == true
                              ? Colors.green.withOpacity(0.1)
                              : isPresent == false
                              ? Colors.red.withOpacity(0.1)
                              : Colors.grey.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          isPresent == true
                              ? 'Présent'
                              : isPresent == false
                              ? 'Absent'
                              : 'N/A',
                          style: TextStyle(
                            color: isPresent == true
                                ? Colors.green
                                : isPresent == false
                                ? Colors.red
                                : Colors.grey,
                            fontWeight: FontWeight.w500,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (entry.key < _reunions.length - 1)
                    const Divider(height: 32, thickness: 0.5),

                  //
                ],
              );
            }),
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
}
