import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:datas_collection/core/shared/theme/colors.dart';
import 'package:flutter/material.dart';

class UpdateGroupPage extends StatefulWidget {
  final String groupeId;

  const UpdateGroupPage({super.key, required this.groupeId});

  @override
  _UpdateGroupPageState createState() => _UpdateGroupPageState();
}

class _UpdateGroupPageState extends State<UpdateGroupPage> {
  // Contrôleurs pour les informations générales
  final TextEditingController _nomController = TextEditingController();
  final TextEditingController _villageController = TextEditingController();
  final TextEditingController _communeController = TextEditingController();
  final TextEditingController _nombreDeMembresController =
      TextEditingController();

  // Président et Secrétaire
  final TextEditingController _nomDuPresidentController =
      TextEditingController();
  final TextEditingController _numeroTelDuPresidentController =
      TextEditingController();
  String? _selectedGender;
  final TextEditingController _nomSecretaireController =
      TextEditingController();
  final TextEditingController _numeroSecretaireController =
      TextEditingController();

  // Cluster
  String? selectedCluster;
  final List<String> clusters = [
    'Kaffrine',
    'Koungheul',
    'Tamba',
    'Kedougou',
    'Saraya',
    'Tambacounda',
    'Kolda',
    'Oussouye',
  ];

  // Membres
  final TextEditingController _nombreDeMembresFemmesController =
      TextEditingController();
  final TextEditingController _membresDeMoinsDe12AnsController =
      TextEditingController();
  final TextEditingController _membresDe12AMoinsDe18AnsController =
      TextEditingController();
  final TextEditingController _membresDe18AMoinsDe35AnsController =
      TextEditingController();

  // final TextEditingController _membresAyantRecuLaFormationController =
  //     TextEditingController();

  // // Réunions et cycles
  // final TextEditingController _numeroDuCycleController =
  //     TextEditingController();
  final TextEditingController _nombreDeCyclesController =
      TextEditingController();
  final TextEditingController _nbredeMembrePresentAlaReunionController =
      TextEditingController();
  final TextEditingController _memmbreAbandonneController =
      TextEditingController();

  // Finances
  final TextEditingController _valeurDesEconomiesDeCeCycleController =
      TextEditingController();
  final TextEditingController _epargneMoyenneAnnuelleController =
      TextEditingController();
  final TextEditingController _valeurDesPretsEnCoursController =
      TextEditingController();
  final TextEditingController _dividendesVersesController =
      TextEditingController();
  final TextEditingController _retourSurLesEconomiesController =
      TextEditingController();
  final TextEditingController _soldeBancaireController =
      TextEditingController();
  final TextEditingController _soldeDuFondsSocialController =
      TextEditingController();
  final TextEditingController _dettesExterieuresController =
      TextEditingController();

  // Enfants et familles
  final TextEditingController _membreAyantEnChargeDesEnfantsController =
      TextEditingController();
  final TextEditingController _membresParentsDEnfantsRCController =
      TextEditingController();
  final TextEditingController _enfants0A18AnsPrisEnChargeController =
      TextEditingController();
  final TextEditingController _enfantsRCPrisEnChargeController =
      TextEditingController();
  final TextEditingController _enfants0A5AnsPrisEnChargeController =
      TextEditingController();
  final TextEditingController _enfants5A14AnsPrisEnChargeController =
      TextEditingController();
  final TextEditingController _femmeAyantBeneficieDuProgrammeRCController =
      TextEditingController();

  // Activités et partenariats
  final TextEditingController
  _membresQuiMenentDesActivitesGeneratricesDeRevenusController =
      TextEditingController();
  final TextEditingController _groupeEnConnectionAvecImfController =
      TextEditingController();
  final TextEditingController _membresBeneficiantDeLimfController =
      TextEditingController();

  // Autres
  final TextEditingController _ageDuGroupeEnMoisController =
      TextEditingController();
  final TextEditingController _autresCaracteristiquesController =
      TextEditingController();

  bool _isLoading = false;
  final _formKey = GlobalKey<FormState>();
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _loadGroupData();
  }

  @override
  void dispose() {
    _nomController.dispose();
    _villageController.dispose();
    _communeController.dispose();
    _nombreDeMembresController.dispose();
    _nomDuPresidentController.dispose();
    _numeroTelDuPresidentController.dispose();
    _nomSecretaireController.dispose();
    _numeroSecretaireController.dispose();
    _nombreDeMembresFemmesController.dispose();
    _membresDeMoinsDe12AnsController.dispose();
    _membresDe12AMoinsDe18AnsController.dispose();
    _membresDe18AMoinsDe35AnsController.dispose();
    // _membresAyantRecuLaFormationController.dispose();
    // _numeroDuCycleController.dispose();
    _nombreDeCyclesController.dispose();
    _nbredeMembrePresentAlaReunionController.dispose();
    _memmbreAbandonneController.dispose();
    _valeurDesEconomiesDeCeCycleController.dispose();
    _epargneMoyenneAnnuelleController.dispose();
    _valeurDesPretsEnCoursController.dispose();
    _dividendesVersesController.dispose();
    _retourSurLesEconomiesController.dispose();
    _soldeBancaireController.dispose();
    _soldeDuFondsSocialController.dispose();
    _dettesExterieuresController.dispose();
    _membreAyantEnChargeDesEnfantsController.dispose();
    _membresParentsDEnfantsRCController.dispose();
    _enfants0A18AnsPrisEnChargeController.dispose();
    _enfantsRCPrisEnChargeController.dispose();
    _enfants0A5AnsPrisEnChargeController.dispose();
    _enfants5A14AnsPrisEnChargeController.dispose();
    _femmeAyantBeneficieDuProgrammeRCController.dispose();
    _membresQuiMenentDesActivitesGeneratricesDeRevenusController.dispose();
    _groupeEnConnectionAvecImfController.dispose();
    _membresBeneficiantDeLimfController.dispose();
    _ageDuGroupeEnMoisController.dispose();
    _autresCaracteristiquesController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _loadGroupData() async {
    try {
      DocumentSnapshot doc = await FirebaseFirestore.instance
          .collection('groupes')
          .doc(widget.groupeId)
          .get();

      if (doc.exists) {
        setState(() {
          _nomController.text = doc['nom'] ?? '';
          _villageController.text = doc['village'] ?? '';
          _communeController.text = doc['commune'] ?? '';
          _nombreDeMembresController.text =
              doc['nombreMembres']?.toString() ?? '';
          _nomDuPresidentController.text = doc['nomPresident'] ?? '';
          _numeroTelDuPresidentController.text =
              doc['numeroTelPresident'] ?? '';
          _selectedGender = doc['genrePresident'] ?? 'Masculin';
          _nomSecretaireController.text = doc['nomSecretaire'] ?? '';
          _numeroSecretaireController.text =
              doc['numeroSecretaire']?.toString() ?? '';
          selectedCluster = doc['cluster'] ?? '';

          _nombreDeMembresFemmesController.text =
              doc['nombreMembresFemmes']?.toString() ?? '';
          _membresDeMoinsDe12AnsController.text =
              doc['membresDeMoinsDe12Ans']?.toString() ?? '';
          _membresDe12AMoinsDe18AnsController.text =
              doc['membresDe12AMoinsDe18Ans']?.toString() ?? '';
          _membresDe18AMoinsDe35AnsController.text =
              doc['membresDe18AMoinsDe35Ans']?.toString() ?? '';

          // _membresAyantRecuLaFormationController.text =
          //     doc['membresAyantRecuLaFormation']?.toString() ?? '';

          // _numeroDuCycleController.text =
          //     doc['numeroDuCycle']?.toString() ?? '';
          _nombreDeCyclesController.text =
              doc['nombreCycles']?.toString() ?? '';
          // _nbredeMembrePresentAlaReunionController.text =
          //     doc['nombredeMembrePresentAlaReunion']?.toString() ?? '';
          _memmbreAbandonneController.text =
              doc['membreAbsents']?.toString() ?? '';

          _valeurDesEconomiesDeCeCycleController.text =
              doc['valeurDesEconomies']?.toString() ?? '';
          _epargneMoyenneAnnuelleController.text =
              doc['epargneMoyenneAnnuelle']?.toString() ?? '';
          _valeurDesPretsEnCoursController.text =
              doc['valeurDesPretsEnCours']?.toString() ?? '';
          _dividendesVersesController.text =
              doc['dividendesVersés']?.toString() ?? '';
          _retourSurLesEconomiesController.text =
              doc['retourSurLesEconomies']?.toString() ?? '';
          _soldeBancaireController.text =
              doc['soldeBancaire']?.toString() ?? '';
          _soldeDuFondsSocialController.text =
              doc['soldeDuFondsSocial']?.toString() ?? '';
          _dettesExterieuresController.text =
              doc['dettesExterieures']?.toString() ?? '';

          _membreAyantEnChargeDesEnfantsController.text =
              doc['membreAyantEnChargeDesEnfants']?.toString() ?? '';
          _membresParentsDEnfantsRCController.text =
              doc['membresParentsDEnfantsRC']?.toString() ?? '';
          _enfants0A18AnsPrisEnChargeController.text =
              doc['enfants0A18AnsPrisEnCharge']?.toString() ?? '';
          _enfantsRCPrisEnChargeController.text =
              doc['enfantsRCPrisEnCharge']?.toString() ?? '';
          _enfants0A5AnsPrisEnChargeController.text =
              doc['enfants0A5AnsPrisEnCharge']?.toString() ?? '';
          _enfants5A14AnsPrisEnChargeController.text =
              doc['enfants5A14AnsPrisEnCharge']?.toString() ?? '';
          _femmeAyantBeneficieDuProgrammeRCController.text =
              doc['femmeAyantBeneficieDuProgrammeRC']?.toString() ?? '';

          _membresQuiMenentDesActivitesGeneratricesDeRevenusController.text =
              doc['membresQuiMenentDesActivitesGeneratricesDeRevenus']
                  ?.toString() ??
              '';
          _groupeEnConnectionAvecImfController.text =
              doc['groupeEnConnectionAvecVison Fund']?.toString() ?? '';
          _membresBeneficiantDeLimfController.text =
              doc['membresBeneficiantDeVisonFund']?.toString() ?? '';

          _ageDuGroupeEnMoisController.text =
              doc['ageDuGroupeEnMois']?.toString() ?? '';
          _autresCaracteristiquesController.text =
              doc['autresCaracteristiques'] ?? '';
        });
      }
    } catch (e) {
      print("Erreur lors du chargement des données: $e");
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Erreur lors du chargement: $e")),
        );
      }
    }
  }

  Future<void> _updateGroup() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      int totalMembres = int.tryParse(_nombreDeMembresController.text) ?? 0;
      int femmesMembres =
          int.tryParse(_nombreDeMembresFemmesController.text) ?? 0;
      int membresPresent =
          int.tryParse(_nbredeMembrePresentAlaReunionController.text) ?? 0;
      int membresAbandons = int.tryParse(_memmbreAbandonneController.text) ?? 0;

      // Calculs automatiques des taux
      String tauxDePresence = totalMembres > 0
          ? "${((membresPresent / totalMembres) * 100).toStringAsFixed(2)}%"
          : "0.00%";

      String tauxDabandon = totalMembres > 0
          ? "${((membresAbandons / totalMembres) * 100).toStringAsFixed(2)}%"
          : "0.00%";

      double valeurTotaleDesPretsEnCours =
          double.tryParse(_valeurDesPretsEnCoursController.text) ?? 0.0;
      double tailleMoyennePrets = totalMembres > 0
          ? valeurTotaleDesPretsEnCours / totalMembres
          : 0.0;

      double epargneMoyenneAnnuelle =
          double.tryParse(_epargneMoyenneAnnuelleController.text) ?? 0.0;
      double tailleMoyenneEpargneParMembre = totalMembres > 0
          ? epargneMoyenneAnnuelle / totalMembres
          : 0.0;

      double valeurDesEconomiesDeCeCycle =
          double.tryParse(_valeurDesEconomiesDeCeCycleController.text) ?? 0.0;
      double valeurDesEconomiesParMembre =
          valeurDesEconomiesDeCeCycle / totalMembres;

      await FirebaseFirestore.instance
          .collection('groupes')
          .doc(widget.groupeId)
          .update({
            'nom': _nomController.text,
            'village': _villageController.text,
            'commune': _communeController.text,
            'nombreDeMembres': totalMembres,
            'nomPresident': _nomDuPresidentController.text,
            'numeroTelDuPresident': _numeroTelDuPresidentController.text,
            'genreDuPresident': _selectedGender ?? 'Masculin',
            'nomSecretaire': _nomSecretaireController.text,
            'numeroSecretaire':
                int.tryParse(_numeroSecretaireController.text) ?? 0,
            'cluster': selectedCluster ?? '',
            'nombreDeMembresFemmes': femmesMembres,
            'membresDeMoinsDe12Ans':
                int.tryParse(_membresDeMoinsDe12AnsController.text) ?? 0,
            'membresDe12AMoinsDe18Ans':
                int.tryParse(_membresDe12AMoinsDe18AnsController.text) ?? 0,
            'membresDe18AMoinsDe35Ans':
                int.tryParse(_membresDe18AMoinsDe35AnsController.text) ?? 0,
            // 'membresAyantRecuLaFormation':
            //     int.tryParse(_membresAyantRecuLaFormationController.text) ?? 0,
            // 'numeroDuCycle': int.tryParse(_numeroDuCycleController.text) ?? 0,
            'nombreCycles': int.tryParse(_nombreDeCyclesController.text) ?? 0,
            'nombredeMembrePresentAlaReunion': membresPresent,
            'membreAbsents': membresAbandons,
            'tauxDePresence': tauxDePresence,
            'tauxDabandon': tauxDabandon,
            'valeurDesEconomies': valeurDesEconomiesDeCeCycle,
            'valeurDesEconomiesParMembre': valeurDesEconomiesParMembre,
            'epargneMoyenneAnnuelle': epargneMoyenneAnnuelle,
            'tailleMoyenneEpargneParMembre': tailleMoyenneEpargneParMembre,
            'valeurDesPretsEnCours': valeurTotaleDesPretsEnCours,
            'tailleMoyenneDesPretsEnCoursParMembre': tailleMoyennePrets,
            'dividendesVersés':
                double.tryParse(_dividendesVersesController.text) ?? 0.0,
            'retourSurLesEconomies':
                double.tryParse(_retourSurLesEconomiesController.text) ?? 0.0,
            'soldeBancaire':
                double.tryParse(_soldeBancaireController.text) ?? 0.0,
            'soldeDuFondsSocial':
                double.tryParse(_soldeDuFondsSocialController.text) ?? 0.0,
            'dettesExterieures':
                double.tryParse(_dettesExterieuresController.text) ?? 0.0,
            'membreAyantEnChargeDesEnfants':
                int.tryParse(_membreAyantEnChargeDesEnfantsController.text) ??
                0,
            'membresParentsDEnfantsRC':
                int.tryParse(_membresParentsDEnfantsRCController.text) ?? 0,
            'enfants0A18AnsPrisEnCharge':
                int.tryParse(_enfants0A18AnsPrisEnChargeController.text) ?? 0,
            'enfantsRCPrisEnCharge':
                int.tryParse(_enfantsRCPrisEnChargeController.text) ?? 0,
            'enfants0A5AnsPrisEnCharge':
                int.tryParse(_enfants0A5AnsPrisEnChargeController.text) ?? 0,
            'enfants5A14AnsPrisEnCharge':
                int.tryParse(_enfants5A14AnsPrisEnChargeController.text) ?? 0,
            'femmeAyantBeneficieDuProgrammeRC':
                int.tryParse(
                  _femmeAyantBeneficieDuProgrammeRCController.text,
                ) ??
                0,
            'membresQuiMenentDesActivitesGeneratricesDeRevenus':
                int.tryParse(
                  _membresQuiMenentDesActivitesGeneratricesDeRevenusController
                      .text,
                ) ??
                0,
            'groupeEnConnectionAvecVison Fund':
                int.tryParse(_groupeEnConnectionAvecImfController.text) ?? 0,
            'membresBeneficiantDeVisonFund':
                int.tryParse(_membresBeneficiantDeLimfController.text) ?? 0,
            'ageDuGroupeEnMois':
                int.tryParse(_ageDuGroupeEnMoisController.text) ?? 0,
            'autresCaracteristiques': _autresCaracteristiquesController.text,
          });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Groupe mis à jour avec succès'),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.of(context).pop(true);
      }
    } catch (e) {
      print("Erreur lors de la mise à jour: $e");
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Erreur lors de la mise à jour: $e")),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Widget _buildSection(String title, List<Widget> children) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: primaryColor,
              ),
            ),
            const SizedBox(height: 12),
            ...children,
          ],
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    IconData? icon,
    TextInputType keyboardType = TextInputType.text,
    String? Function(String?)? validator,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        validator: validator,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: icon != null ? Icon(icon) : null,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        iconTheme: const IconThemeData(color: Colors.white),
        centerTitle: true,
        backgroundColor: primaryColor,
        title: const Text(
          'Modifier le groupe',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          controller: _scrollController,
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Section Informations Générales
              _buildSection('Informations Générales', [
                _buildTextField(
                  controller: _nomController,
                  label: "Nom du Groupe",
                  icon: Icons.group,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Le nom est obligatoire';
                    }
                    return null;
                  },
                ),
                _buildTextField(
                  controller: _villageController,
                  label: "Village",
                  icon: Icons.location_city,
                ),

                _buildTextField(
                  controller: _communeController,
                  label: "Commune",
                  icon: Icons.location_city,
                ),
                DropdownButtonFormField<String>(
                  decoration: InputDecoration(
                    labelText: 'Cluster',
                    prefixIcon: const Icon(Icons.map),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  items: clusters.map((String cluster) {
                    return DropdownMenuItem<String>(
                      value: cluster,
                      child: Text(cluster),
                    );
                  }).toList(),
                  onChanged: (value) {
                    setState(() {
                      selectedCluster = value;
                    });
                  },
                  initialValue: selectedCluster,
                ),
                _buildTextField(
                  controller: _ageDuGroupeEnMoisController,
                  label: "Âge du Groupe (en mois)",
                  icon: Icons.calendar_today,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: false,
                  ),
                ),
              ]),

              // Section Direction
              _buildSection('Direction du Groupe', [
                _buildTextField(
                  controller: _nomDuPresidentController,
                  label: "Nom du Président",
                  icon: Icons.person_pin,
                ),
                _buildTextField(
                  controller: _numeroTelDuPresidentController,
                  label: "Téléphone du Président",
                  icon: Icons.phone,
                  keyboardType: TextInputType.phone,
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8.0),
                  child: InputDecorator(
                    decoration: InputDecoration(
                      labelText: "Genre du Président",
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: RadioListTile<String>(
                            title: const Text('Masculin'),
                            value: 'Masculin',
                            groupValue: _selectedGender,
                            onChanged: (value) {
                              setState(() {
                                _selectedGender = value;
                              });
                            },
                            dense: true,
                            contentPadding: EdgeInsets.zero,
                          ),
                        ),
                        Expanded(
                          child: RadioListTile<String>(
                            title: const Text('Féminin'),
                            value: 'Féminin',
                            groupValue: _selectedGender,
                            onChanged: (value) {
                              setState(() {
                                _selectedGender = value;
                              });
                            },
                            dense: true,
                            contentPadding: EdgeInsets.zero,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                _buildTextField(
                  controller: _nomSecretaireController,
                  label: "Nom du Secrétaire",
                  icon: Icons.person,
                ),
                _buildTextField(
                  controller: _numeroSecretaireController,
                  label: "Téléphone du Secrétaire",
                  icon: Icons.phone,
                  keyboardType: TextInputType.phone,
                ),
              ]),

              // Section Membres
              _buildSection('Membres', [
                _buildTextField(
                  controller: _nombreDeMembresController,
                  label: "Nombre Total de Membres",
                  icon: Icons.groups,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: false,
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Ce champ est obligatoire';
                    }
                    return null;
                  },
                ),
                _buildTextField(
                  controller: _nombreDeMembresFemmesController,
                  label: "Nombre de Membres Femmes",
                  icon: Icons.woman,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: false,
                  ),
                ),
                _buildTextField(
                  controller: _membresDeMoinsDe12AnsController,
                  label: "Membres de moins de 12 ans",
                  icon: Icons.child_friendly,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: false,
                  ),
                ),
                _buildTextField(
                  controller: _membresDe12AMoinsDe18AnsController,
                  label: "Membres de 12 à moins de 18 ans",
                  icon: Icons.people,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: false,
                  ),
                ),
                _buildTextField(
                  controller: _membresDe18AMoinsDe35AnsController,
                  label: "Membres de 18 à moins de 35 ans",
                  icon: Icons.people_alt,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: false,
                  ),
                ),
                // _buildTextField(
                //   controller: _membresDecedesController,
                //   label: "Membres Décédés",
                //   icon: Icons.person_remove,
                //   keyboardType: const TextInputType.numberWithOptions(
                //     decimal: false,
                //   ),
                // ),
                // _buildTextField(
                //   controller: _membresAyantRecuLaFormationController,
                //   label: "Membres Ayant Reçu la Formation",
                //   icon: Icons.school,
                //   keyboardType: const TextInputType.numberWithOptions(
                //     decimal: false,
                //   ),
                // ),
              ]),

              // Section Cycles et Réunions
              _buildSection('Cycles et Réunions', [
                // _buildTextField(
                //   controller: _numeroDuCycleController,
                //   label: "Numéro du Cycle",
                //   icon: Icons.repeat,
                //   keyboardType: const TextInputType.numberWithOptions(
                //     decimal: false,
                //   ),
                // ),
                _buildTextField(
                  controller: _nombreDeCyclesController,
                  label: "Nombre de Cycles",
                  icon: Icons.sync,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: false,
                  ),
                ),
                // _buildTextField(
                //   controller: _nbredeMembrePresentAlaReunionController,
                //   label: "Membres Présents à la Réunion",
                //   icon: Icons.people_outline,
                //   keyboardType: const TextInputType.numberWithOptions(
                //     decimal: false,
                //   ),
                // ),
                _buildTextField(
                  controller: _memmbreAbandonneController,
                  label: "Membres Abandonnés",
                  icon: Icons.person_off,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: false,
                  ),
                ),
              ]),

              // Section Finances
              _buildSection('Finances', [
                _buildTextField(
                  controller: _valeurDesEconomiesDeCeCycleController,
                  label: "Valeur des Économies de ce Cycle",
                  icon: Icons.savings,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                ),
                _buildTextField(
                  controller: _epargneMoyenneAnnuelleController,
                  label: "Épargne Moyenne Annuelle",
                  icon: Icons.money,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                ),
                _buildTextField(
                  controller: _valeurDesPretsEnCoursController,
                  label: "Valeur des Prêts en Cours",
                  icon: Icons.attach_money,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                ),
                _buildTextField(
                  controller: _dividendesVersesController,
                  label: "Dividendes Versés",
                  icon: Icons.payments,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                ),
                _buildTextField(
                  controller: _retourSurLesEconomiesController,
                  label: "Retour sur les Économies",
                  icon: Icons.show_chart,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                ),
                _buildTextField(
                  controller: _soldeBancaireController,
                  label: "Solde Bancaire",
                  icon: Icons.account_balance,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                ),
                _buildTextField(
                  controller: _soldeDuFondsSocialController,
                  label: "Solde du Fonds Social",
                  icon: Icons.account_balance_wallet,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                ),
                _buildTextField(
                  controller: _dettesExterieuresController,
                  label: "Dettes Extérieures",
                  icon: Icons.account_balance_outlined,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                ),
              ]),

              // Section Enfants et Familles
              _buildSection('Enfants et Familles', [
                _buildTextField(
                  controller: _membreAyantEnChargeDesEnfantsController,
                  label: "Membres Ayant en Charge des Enfants",
                  icon: Icons.child_care,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: false,
                  ),
                ),
                _buildTextField(
                  controller: _membresParentsDEnfantsRCController,
                  label: "Membres Parents d'Enfants RC",
                  icon: Icons.family_restroom,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: false,
                  ),
                ),
                _buildTextField(
                  controller: _enfants0A18AnsPrisEnChargeController,
                  label: "Enfants 0-18 ans Pris en Charge",
                  icon: Icons.child_care,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: false,
                  ),
                ),
                _buildTextField(
                  controller: _enfantsRCPrisEnChargeController,
                  label: "Enfants RC Pris en Charge",
                  icon: Icons.child_friendly,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: false,
                  ),
                ),
                _buildTextField(
                  controller: _enfants0A5AnsPrisEnChargeController,
                  label: "Enfants 0-5 ans Pris en Charge",
                  icon: Icons.baby_changing_station,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: false,
                  ),
                ),
                _buildTextField(
                  controller: _enfants5A14AnsPrisEnChargeController,
                  label: "Enfants 5-14 ans Pris en Charge",
                  icon: Icons.child_care,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: false,
                  ),
                ),
                _buildTextField(
                  controller: _femmeAyantBeneficieDuProgrammeRCController,
                  label: "Femmes Ayant Bénéficié du Programme RC",
                  icon: Icons.support,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: false,
                  ),
                ),
              ]),

              // Section Activités et Partenariats
              _buildSection('Activités et Partenariats', [
                _buildTextField(
                  controller:
                      _membresQuiMenentDesActivitesGeneratricesDeRevenusController,
                  label: "Membres Menant des Activités Génératrices de Revenus",
                  icon: Icons.business,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: false,
                  ),
                ),
                _buildTextField(
                  controller: _groupeEnConnectionAvecImfController,
                  label: "Groupe en Connection avec VisonFund",
                  icon: Icons.connect_without_contact,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: false,
                  ),
                ),
                _buildTextField(
                  controller: _membresBeneficiantDeLimfController,
                  label: "Membres Bénéficiant de VisonFund",
                  icon: Icons.receipt_long,
                  keyboardType: TextInputType.number,
                ),
              ]),

              // Section Autres
              _buildSection('Autres Informations', [
                _buildTextField(
                  controller: _autresCaracteristiquesController,
                  label: "Autres Caractéristiques",
                  icon: Icons.list_alt,
                  keyboardType: TextInputType.multiline,
                ),
              ]),

              const SizedBox(height: 20),

              // Bouton de mise à jour
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _updateGroup,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryColor,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: _isLoading
                      ? const Center(
                          child: CircularProgressIndicator(color: Colors.white),
                        )
                      : const Text(
                          'Mettre à jour le groupe',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}
