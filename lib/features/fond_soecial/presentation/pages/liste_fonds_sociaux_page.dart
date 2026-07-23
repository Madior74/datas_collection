import 'package:datas_collection/features/fond_soecial/data/models/fond_special_model.dart';
import 'package:datas_collection/features/fond_soecial/presentation/provider/fond_social_provider.dart';
import 'package:datas_collection/features/fond_soecial/presentation/pages/creer_fond_social_page.dart';
import 'package:datas_collection/features/fond_soecial/presentation/pages/detail_fond_social_page.dart';
import 'package:datas_collection/core/shared/theme/colors.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class ListeFondsSociauxPage extends StatefulWidget {
  final String groupeId;
  final String cycleId;
  final String nomGroupe;

  const ListeFondsSociauxPage({
    Key? key,
    required this.groupeId,
    required this.cycleId,
    required this.nomGroupe,
  }) : super(key: key);

  @override
  State<ListeFondsSociauxPage> createState() => _ListeFondsSociauxPageState();
}

class _ListeFondsSociauxPageState extends State<ListeFondsSociauxPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<FondSocialProvider>(
        context,
        listen: false,
      ).loadFondsByGroupe(widget.groupeId, widget.cycleId);
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<FondSocialProvider>(context);

    if (provider.isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      appBar: AppBar(
        title: Text('Fonds Sociaux - ${widget.nomGroupe}'),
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

  Widget _buildBody(FondSocialProvider fondprovider) {
    final fonsSociaux = fondprovider.fonds;

    if (fondprovider.errorMessage != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 48, color: Colors.red),
            const SizedBox(height: 16),
            Text('Erreur : ${fondprovider.errorMessage}'),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => fondprovider.loadFondsByGroupe(widget.groupeId, widget.cycleId),
              child: const Text('Réessayer'),
            ),
          ],
        ),
      );
    }

    if (fonsSociaux.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.account_balance_wallet_outlined,
              size: 64,
              color: Colors.grey[400],
            ),
            const SizedBox(height: 16),
            Text(
              'Aucun fond social',
              style: TextStyle(fontSize: 20, color: Colors.grey[700]),
            ),
            const SizedBox(height: 8),
            Text(
              'Créez votre premier fond social',
              style: TextStyle(fontSize: 14, color: Colors.grey[500]),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: fonsSociaux.length,
      itemBuilder: (context, index) {
        final fond = fonsSociaux[index];
        return _buildFondCard(fond, fondprovider);
      },
    );
  }

  Widget _buildFondCard(FondSocial fond, FondSocialProvider provider) {
    return Container(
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
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () => _navigateToDetail(fond),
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
                      child: Icon(
                        Icons.account_balance_wallet,
                        color: primaryColor,
                        size: 24,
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
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            fond.description.isEmpty
                                ? 'Aucune description'
                                : fond.description,
                            style: TextStyle(
                              fontSize: 13,
                              color: Colors.grey[600],
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    _buildStatusChip(fond.actif),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: _buildInfoItem(
                        icon: Icons.money,
                        label: 'Montant',
                        value:
                            '${fond.montantObligatoire.toStringAsFixed(0)} FCFA',
                        color: Colors.green,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildInfoItem(
                        icon: Icons.verified_user,
                        label: 'Type',
                        value: fond.estObligatoire
                            ? 'Obligatoire'
                            : 'Optionnel',
                        color: fond.estObligatoire
                            ? Colors.orange
                            : Colors.blue,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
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
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: actif ? Colors.green : Colors.red,
        ),
      ),
    );
  }

  Widget _buildInfoItem({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 14, color: color),
              const SizedBox(width: 4),
              Text(
                label,
                style: TextStyle(
                  fontSize: 11,
                  color: color,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
        ],
      ),
    );
  }

  void _navigateToCreate(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => CreerFondSocialPage(groupeId: widget.groupeId, cycleId: widget.cycleId),
      ),
    );
  }

  void _navigateToDetail(FondSocial fond) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => DetailFondSocialPage(
          cycleId: widget.cycleId,
          groupeId: widget.groupeId,
          fondId: fond.id!,
          nomFond: fond.nom,
        ),
      ),
    );
  }
}
