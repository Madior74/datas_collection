import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:datas_collection/Services/FirestoreHelper.dart';
import 'package:datas_collection/theme/colors.dart';
import 'package:datas_collection/theme/style.dart';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:random_string/random_string.dart';
import 'package:flutter/material.dart';

class NouveauGroupe extends StatefulWidget {
  const NouveauGroupe({super.key});

  @override
  _NouveauGroupeState createState() => _NouveauGroupeState();
}

class _NouveauGroupeState extends State<NouveauGroupe> {
  late FirestoreHelper handler;
  Stream<QuerySnapshot>? GroupeStream;
  bool _isLoading = false;

  String userCluster = '';
  Future<List<DocumentSnapshot<Object?>>> _loadGroupes() async {
    final groupesData = await handler.getAllGroupes();
    return groupesData;
  }

  void fetchUserData() async {
    User? currentUser = FirebaseAuth.instance.currentUser;

    if (currentUser != null) {
      var userData = await FirebaseFirestore.instance
          .collection('users')
          .doc(currentUser.uid)
          .get();

      setState(() {
        userCluster = userData['cluster'] ?? "";
        print("Cluster est : $userCluster");
      });

      fetchDta();
    } else {
      print("Utilisateur non connecté.");
    }
  }

  void fetchDta() {
    if (userCluster.isNotEmpty) {
      GroupeStream = FirebaseFirestore.instance
          .collection('groupes')
          .where('cluster', isEqualTo: userCluster)
          .snapshots();
    } else {
      print("userCluster est vide, impossible de récupérer les groupes.");
    }
  }

  @override
  void initState() {
    super.initState();
    handler = FirestoreHelper.instance;
    _loadGroupes();
  }

  Future<void> _onRefresh() async {
    setState(() {
      _loadGroupes();
    });
  }

  String? _selectedGender;
  String? selectedRegion;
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

  final _formkey = GlobalKey<FormState>();

  final TextEditingController _nomController = TextEditingController();
  final TextEditingController _nombreDeMembresController =
      TextEditingController();
  final TextEditingController _nombreDeMembresFemmesController =
      TextEditingController();
  final TextEditingController _numeroDuCycleController =
      TextEditingController();
  final TextEditingController _valeurDesEconomiesDeCeCycleController =
      TextEditingController();
  final TextEditingController _valeurDesPretsEnCoursController =
      TextEditingController();
  final TextEditingController _epargneMoyenneAnnuelleController =
      TextEditingController();
  final TextEditingController _nbredeMembrePresentAlaReunionController =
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
  final TextEditingController _ageDuGroupeEnMoisController =
      TextEditingController();
  final TextEditingController _villageController = TextEditingController();
  final TextEditingController _membreAyantEnChargeDesEnfantsController =
      TextEditingController();
  final TextEditingController _membresParentsDEnfantsRCController =
      TextEditingController();
  final TextEditingController
  _membresQuiMenentDesActivitesGeneratricesDeRevenusController =
      TextEditingController();
  final TextEditingController _nomSecretaireController =
      TextEditingController();
  final TextEditingController _numeroSecretaireController =
      TextEditingController();
  final TextEditingController _membresDeMoinsDe12AnsController =
      TextEditingController();
  final TextEditingController _membresDe12AMoinsDe18AnsController =
      TextEditingController();
  final TextEditingController _membresDe18AMoinsDe35AnsController =
      TextEditingController();
  final TextEditingController _enfants0A18AnsPrisEnChargeController =
      TextEditingController();
  final TextEditingController _enfantsRCPrisEnChargeController =
      TextEditingController();
  final TextEditingController _enfants0A5AnsPrisEnChargeController =
      TextEditingController();
  final TextEditingController _enfants5A14AnsPrisEnChargeController =
      TextEditingController();
  final TextEditingController _groupeEnConnectionAvecImfController =
      TextEditingController();
  final TextEditingController _memmbreAbandonneController =
      TextEditingController();
  final TextEditingController _membresBeneficiantDeLimfController =
      TextEditingController();
  final TextEditingController _communeController = TextEditingController();
  final TextEditingController _departementController = TextEditingController();
  final TextEditingController _nomDuPresidentController =
      TextEditingController();
  final TextEditingController _numeroTelDuPresidentController =
      TextEditingController();
  final TextEditingController _femmeAyantBeneficieDuProgrammeRCController =
      TextEditingController();
  final TextEditingController _membresDecedesController =
      TextEditingController();
  final TextEditingController _membresAyantRecuLaFormationController =
      TextEditingController();
  final TextEditingController _nombreDeCyclesController =
      TextEditingController();
  final TextEditingController _autresCaracteristiquesController =
      TextEditingController();

  void _saveGroupe() async {
    setState(() {
      _isLoading = true;
    });

    String id = randomNumeric(10);
    print("Commence à ajouter le groupe avec ID: $id");

    try {
      if (_formkey.currentState!.validate()) {
        int totalMembres = int.tryParse(_nombreDeMembresController.text) ?? 0;
        int femmesMembres =
            int.tryParse(_nombreDeMembresFemmesController.text) ?? 0;

        double dividendes =
            double.tryParse(_dividendesVersesController.text) ?? 0;
        double totalEconomies =
            double.tryParse(_retourSurLesEconomiesController.text) ?? 0;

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

        double pourcentageDeMembresAyantDesPretsEnCours =
            (tailleMoyennePrets > 0 && totalMembres > 0)
            ? (valeurTotaleDesPretsEnCours /
                      (tailleMoyennePrets * totalMembres)) *
                  100
            : 0.0;

        String retourSurLesEconomies = totalEconomies > 0
            ? "${((dividendes / totalEconomies) * 100).toStringAsFixed(2)}%"
            : "0.00%";

        double valeurDesEconomiesDeCeCycle =
            double.tryParse(_valeurDesEconomiesDeCeCycleController.text) ?? 0.0;

        User? user = FirebaseAuth.instance.currentUser;
        if (user == null) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Vous devez être connecté pour ajouter un groupe.'),
            ),
          );
          return;
        }

        if (epargneMoyenneAnnuelle >
            (double.tryParse(_soldeDuFondsSocialController.text) ?? 0.0)) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                'La valeur de l\'épargne moyenne annuelle ne peut pas dépasser le solde du fonds social.',
              ),
            ),
          );
          return;
        }

        DocumentSnapshot userDoc = await FirebaseFirestore.instance
            .collection('users')
            .doc(user.uid)
            .get();

        Map<String, dynamic> userData = userDoc.data() as Map<String, dynamic>;
        String username = userData['prenom'];
        String userEmail = userData['email'];
        String userCluster = userData['cluster'];

        Map<String, dynamic> groupe = {
          'Id': id,
          'village': _villageController.text,
          'nom': _nomController.text,
          'createurGroupe': username,
          'nombreMembres': totalMembres,
          'nombreMembresFemmes': femmesMembres,
          'numeroDuCycle': int.tryParse(_numeroDuCycleController.text),
          'nombreCycles': int.tryParse(_nombreDeCyclesController.text),
          'retourSurLesEconomies': retourSurLesEconomies,
          'valeurDesPretsEnCours': valeurTotaleDesPretsEnCours,
          'pourcentageDeMembresAyantDesPretsEnCours':
              pourcentageDeMembresAyantDesPretsEnCours,
          'tailleMoyenneDesPretsEnCoursParMembre': tailleMoyennePrets,
          'soldeBancaire':
              double.tryParse(_soldeBancaireController.text) ?? 0.0,
          'soldeDuFondsSocial':
              double.tryParse(_soldeDuFondsSocialController.text) ?? 0.0,
          'dettesExterieures':
              double.tryParse(_dettesExterieuresController.text) ?? 0.0,
          'ageDuGroupeEnMois':
              int.tryParse(_ageDuGroupeEnMoisController.text) ?? 0,
          'membreAyantEnChargeDesEnfants':
              int.tryParse(_membreAyantEnChargeDesEnfantsController.text) ?? 0,
          'membresParentsDEnfantsRC':
              int.tryParse(_membresParentsDEnfantsRCController.text) ?? 0,
          'membresQuiMenentDesActivitesGeneratricesDeRevenus':
              int.tryParse(
                _membresQuiMenentDesActivitesGeneratricesDeRevenusController
                    .text,
              ) ??
              0,
          'dividendesVersés': dividendes,
          'nomSecretaire': _nomSecretaireController.text,
          'numeroSecretaire':
              int.tryParse(_numeroSecretaireController.text) ?? 0,
          'membresDeMoinsDe12Ans':
              int.tryParse(_membresDeMoinsDe12AnsController.text) ?? 0,
          'membresDe12AMoinsDe18Ans':
              int.tryParse(_membresDe12AMoinsDe18AnsController.text) ?? 0,
          'membresDe18AMoinsDe35Ans':
              int.tryParse(_membresDe18AMoinsDe35AnsController.text) ?? 0,
          'enfants0A18AnsPrisEnCharge':
              int.tryParse(_enfants0A18AnsPrisEnChargeController.text) ?? 0,
          'enfantsRCPrisEnCharge':
              int.tryParse(_enfantsRCPrisEnChargeController.text) ?? 0,
          'enfants0A5AnsPrisEnCharge':
              int.tryParse(_enfants0A5AnsPrisEnChargeController.text) ?? 0,
          'enfants5A14AnsPrisEnCharge':
              int.tryParse(_enfants5A14AnsPrisEnChargeController.text) ?? 0,
          'groupeEnConnectionAvecVison Fund':
              int.tryParse(_groupeEnConnectionAvecImfController.text) ?? 0,
          'membresBeneficiantDeVisonFund':
              int.tryParse(_membresBeneficiantDeLimfController.text) ?? 0,
          'membreAbsents': _memmbreAbandonneController.text,
          'epargneMoyenneAnnuelle': epargneMoyenneAnnuelle,
          'tailleMoyenneEpargneParMembre': tailleMoyenneEpargneParMembre,
          'nombredeMembrePresentAlaReunion':
              _nbredeMembrePresentAlaReunionController.text,
          'valeurDesEconomies': valeurDesEconomiesDeCeCycle,
          'departement': _departementController.text,
          'nomPresident': _nomDuPresidentController.text,
          'genrePresident': _selectedGender ?? 'Masculin',
          'numeroTelPresident': _numeroTelDuPresidentController.text,
          "commune": _communeController.text,
          'email': userEmail,
          "cluster": userCluster,
          'autresCaracteristiques': _autresCaracteristiquesController.text,
          'dateCreation': DateTime.now().toIso8601String(),
        };

        await FirebaseFirestore.instance
            .collection('groupes')
            .doc(id)
            .set(groupe);

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            backgroundColor: Colors.green,
            content: Text('Groupe ajouté avec succès'),
          ),
        );

        await _loadGroupes();
        Navigator.pop(context, true);
      }
    } catch (e) {
      print("Erreur lors de l'ajout du groupe: $e");
      Navigator.pop(context);
      _showErrorMessage(context);
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  void _showErrorMessage(BuildContext context) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Une erreur est survenue.')));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        iconTheme: const IconThemeData(color: Colors.white),
        centerTitle: true,
        backgroundColor: primaryColor,
        elevation: 0,
        title: const Text(
          "Ajouter un Groupe",
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 25,
          ),
        ),
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [primaryColor.withOpacity(0.05), Colors.white],
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: SingleChildScrollView(
            child: Form(
              key: _formkey,
              child: Column(
                children: [
                  // SECTION 1: INFORMATIONS GÉNÉRALES
                  _buildSectionHeader(
                    "INFORMATIONS GÉNÉRALES",
                    Icons.info_outline,
                  ),
                  const SizedBox(height: 12),
                  _buildCard(
                    child: Column(
                      children: [
                        _buildTextFieldWithLabel(
                          label: "Nom du Groupe",
                          controller: _nomController,
                          validator: (value) => value!.isEmpty
                              ? "Le Nom du groupe est obligatoire"
                              : null,
                          hint: "Entrer le nom du groupe",
                        ),
                        const SizedBox(height: 16),
                        _buildTwoColumnRow(
                          left: _buildTextFieldWithLabel(
                            label: "Département",
                            controller: _departementController,
                            validator: (value) => value!.isEmpty
                                ? "Le Département est obligatoire"
                                : null,
                            hint: "Département",
                          ),
                          right: _buildTextFieldWithLabel(
                            label: "Commune",
                            controller: _communeController,
                            validator: (value) => value!.isEmpty
                                ? "La Commune est obligatoire"
                                : null,
                            hint: "Commune",
                          ),
                        ),
                        const SizedBox(height: 16),
                        _buildTextFieldWithLabel(
                          label: "Village",
                          controller: _villageController,
                          validator: (value) => value!.isEmpty
                              ? "Le Village est obligatoire"
                              : null,
                          hint: "Village",
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

                  // SECTION 2: RESPONSABLES
                  _buildSectionHeader("RESPONSABLES", Icons.people_outline),
                  const SizedBox(height: 12),

                  // Président
                  _buildCard(
                    icon: Icons.person_outline,
                    iconColor: primaryColor,
                    title: "Président du Groupe",
                    child: Column(
                      children: [
                        _buildTwoColumnRow(
                          left: _buildDropdownField(
                            label: "Sexe",
                            value: _selectedGender,
                            items: ['Homme', 'Femme'],
                            onChanged: (value) =>
                                setState(() => _selectedGender = value),
                            validator: (value) => value == null
                                ? 'Veuillez sélectionner le sexe'
                                : null,
                          ),
                          right: _buildTextFieldWithLabel(
                            label: "Nom Complet",
                            controller: _nomDuPresidentController,
                            validator: (value) => value!.isEmpty
                                ? "Ce champ est obligatoire"
                                : null,
                            hint: "Nom du Président",
                          ),
                        ),
                        const SizedBox(height: 16),
                        _buildTextFieldWithLabel(
                          label: "Téléphone",
                          controller: _numeroTelDuPresidentController,
                          validator: (value) => value!.isEmpty
                              ? "Ce champ est obligatoire"
                              : null,
                          hint: "Numéro du Président",
                          keyboardType: TextInputType.phone,
                          prefixIcon: Icons.phone,
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Secrétaire
                  _buildCard(
                    icon: Icons.edit_note_outlined,
                    iconColor: primaryColor,
                    title: "Secrétaire",
                    child: Column(
                      children: [
                        _buildTextFieldWithLabel(
                          label: "Nom Complet",
                          controller: _nomSecretaireController,
                          validator: (value) => value!.isEmpty
                              ? "Ce champ est obligatoire"
                              : null,
                          hint: "Nom du Secrétaire",
                        ),
                        const SizedBox(height: 16),
                        _buildTextFieldWithLabel(
                          label: "Téléphone",
                          controller: _numeroSecretaireController,
                          validator: (value) => value!.isEmpty
                              ? "Ce champ est obligatoire"
                              : null,
                          hint: "Numéro du Secrétaire",
                          keyboardType: TextInputType.phone,
                          prefixIcon: Icons.phone,
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

                  // SECTION 3: COMPOSITION DU GROUPE
                  _buildSectionHeader(
                    "COMPOSITION DU GROUPE",
                    Icons.group_outlined,
                  ),
                  const SizedBox(height: 12),
                  _buildCard(
                    child: Column(
                      children: [
                        _buildTwoColumnRow(
                          left: _buildTextFieldWithLabel(
                            label: "Nombre Total de Membres",
                            controller: _nombreDeMembresController,
                            validator: (value) => value!.isEmpty
                                ? "Ce champ est obligatoire"
                                : null,
                            hint: "0",
                            keyboardType: TextInputType.number,
                          ),
                          right: _buildTextFieldWithLabel(
                            label: "Nombre de Femmes",
                            controller: _nombreDeMembresFemmesController,
                            validator: (value) => value!.isEmpty
                                ? "Ce champ est obligatoire"
                                : null,
                            hint: "0",
                            keyboardType: TextInputType.number,
                          ),
                        ),
                        const SizedBox(height: 20),
                        const Divider(),
                        const SizedBox(height: 12),
                        _buildSubsectionHeader("RÉPARTITION PAR ÂGE"),
                        const SizedBox(height: 12),
                        _buildThreeColumnRow(
                          left: _buildTextFieldWithLabel(
                            label: "Moins de 12 ans",
                            controller: _membresDeMoinsDe12AnsController,
                            validator: (value) => value!.isEmpty
                                ? "Ce champ est obligatoire"
                                : null,
                            hint: "0",
                            keyboardType: TextInputType.number,
                          ),
                          middle: _buildTextFieldWithLabel(
                            label: "12-18 ans",
                            controller: _membresDe12AMoinsDe18AnsController,
                            validator: (value) => value!.isEmpty
                                ? "Ce champ est obligatoire"
                                : null,
                            hint: "0",
                            keyboardType: TextInputType.number,
                          ),
                          right: _buildTextFieldWithLabel(
                            label: "18-35 ans",
                            controller: _membresDe18AMoinsDe35AnsController,
                            validator: (value) => value!.isEmpty
                                ? "Ce champ est obligatoire"
                                : null,
                            hint: "0",
                            keyboardType: TextInputType.number,
                          ),
                        ),
                        const SizedBox(height: 16),
                        _buildTextFieldWithLabel(
                          label: "Membres avec enfants en charge",
                          controller: _membreAyantEnChargeDesEnfantsController,
                          validator: (value) => value!.isEmpty
                              ? "Ce champ est obligatoire"
                              : null,
                          hint: "Nombre de parents",
                          keyboardType: TextInputType.number,
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

                  // SECTION 4: CYCLES & FINANCES
                  _buildSectionHeader("CYCLES & FINANCES", Icons.attach_money),
                  const SizedBox(height: 12),
                  _buildCard(
                    child: Column(
                      children: [
                        _buildTextFieldWithLabel(
                          label: "Valeur des Économies du Cycle",
                          controller: _valeurDesEconomiesDeCeCycleController,
                          validator: (value) => value!.isEmpty
                              ? "Ce champ est obligatoire"
                              : null,
                          hint: "0 CFA",
                          keyboardType: TextInputType.number,
                          prefixIcon: Icons.savings,
                        ),
                        const SizedBox(height: 16),
                        _buildTwoColumnRow(
                          left: _buildTextFieldWithLabel(
                            label: "Nombre de Cycles",
                            controller: _nombreDeCyclesController,
                            validator: (value) => value!.isEmpty
                                ? "Ce champ est obligatoire"
                                : null,
                            hint: "0",
                            keyboardType: TextInputType.number,
                          ),
                          right: _buildTextFieldWithLabel(
                            label: "Numéro du Cycle",
                            controller: _numeroDuCycleController,
                            validator: (value) => value!.isEmpty
                                ? "Le numéro du cycle est obligatoire"
                                : null,
                            hint: "0",
                            keyboardType: TextInputType.number,
                          ),
                        ),
                        const SizedBox(height: 16),
                        _buildTwoColumnRow(
                          left: _buildTextFieldWithLabel(
                            label: "Solde Bancaire",
                            controller: _soldeBancaireController,
                            validator: (value) => value!.isEmpty
                                ? "Ce champ est obligatoire"
                                : null,
                            hint: "CFA 0.00",
                            keyboardType: TextInputType.number,
                          ),
                          right: _buildTextFieldWithLabel(
                            label: "Retour sur Économies",
                            controller: _retourSurLesEconomiesController,
                            validator: (value) => value!.isEmpty
                                ? "Ce champ est obligatoire"
                                : null,
                            hint: "0",
                            keyboardType: TextInputType.number,
                          ),
                        ),
                        const SizedBox(height: 16),
                        _buildTwoColumnRow(
                          left: _buildTextFieldWithLabel(
                            label: "Fonds Social",
                            controller: _soldeDuFondsSocialController,
                            validator: (value) => value!.isEmpty
                                ? "Ce champ est obligatoire"
                                : null,
                            hint: "Montant",
                            keyboardType: TextInputType.number,
                          ),
                          right: _buildTextFieldWithLabel(
                            label: "Dettes Extérieures",
                            controller: _dettesExterieuresController,
                            validator: (value) => value!.isEmpty
                                ? "Ce champ est obligatoire"
                                : null,
                            hint: "Montant",
                            keyboardType: TextInputType.number,
                          ),
                        ),
                        const SizedBox(height: 16),
                        _buildTextFieldWithLabel(
                          label: "Dividendes Versés",
                          controller: _dividendesVersesController,
                          validator: (value) => value!.isEmpty
                              ? "Ce champ est obligatoire"
                              : null,
                          hint: "0 CFA",
                          keyboardType: TextInputType.number,
                          prefixIcon: Icons.trending_up,
                        ),
                        const SizedBox(height: 16),
                        _buildTextFieldWithLabel(
                          label: "Épargne Moyenne Annuelle",
                          controller: _epargneMoyenneAnnuelleController,
                          validator: (value) => value!.isEmpty
                              ? "Ce champ est obligatoire"
                              : null,
                          hint: "0 CFA",
                          keyboardType: TextInputType.number,
                          prefixIcon: Icons.account_balance_wallet,
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

                  // SECTION 5: ENFANTS EN CHARGE
                  _buildSectionHeader(
                    "ENFANTS EN CHARGE",
                    Icons.family_restroom,
                  ),
                  const SizedBox(height: 12),
                  _buildCard(
                    child: Column(
                      children: [
                        _buildTwoColumnRow(
                          left: _buildTextFieldWithLabel(
                            label: "Enfants RC",
                            controller: _enfantsRCPrisEnChargeController,
                            validator: (value) => value!.isEmpty
                                ? "Ce champ est obligatoire"
                                : null,
                            hint: "0",
                            keyboardType: TextInputType.number,
                          ),
                          right: _buildTextFieldWithLabel(
                            label: "Enfants 0-5 ans",
                            controller: _enfants0A5AnsPrisEnChargeController,
                            validator: (value) => value!.isEmpty
                                ? "Ce champ est obligatoire"
                                : null,
                            hint: "0",
                            keyboardType: TextInputType.number,
                          ),
                        ),
                        const SizedBox(height: 16),
                        _buildTextFieldWithLabel(
                          label: "Enfants de 0 à 18 ans pris en charge",
                          controller: _enfants0A18AnsPrisEnChargeController,
                          validator: (value) => value!.isEmpty
                              ? "Ce champ est obligatoire"
                              : null,
                          hint: "0",
                          keyboardType: TextInputType.number,
                        ),
                        const SizedBox(height: 12),
                        _buildTextFieldWithLabel(
                          label: "Enfants de 5 à 14 ans pris en charge",
                          controller: _enfants5A14AnsPrisEnChargeController,
                          validator: (value) => value!.isEmpty
                              ? "Ce champ est obligatoire"
                              : null,
                          hint: "0",
                          keyboardType: TextInputType.number,
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

                  // SECTION 6: STATUTS SPÉCIFIQUES
                  _buildSectionHeader(
                    "STATUTS SPÉCIFIQUES",
                    Icons.assignment_turned_in,
                  ),
                  const SizedBox(height: 12),
                  _buildCard(
                    child: Column(
                      children: [
                        _buildTextFieldWithLabel(
                          label: "Parents d'enfants RC",
                          controller: _membresParentsDEnfantsRCController,
                          validator: (value) => value!.isEmpty
                              ? "Ce champ est obligatoire"
                              : null,
                          hint: "0",
                          keyboardType: TextInputType.number,
                        ),
                        const SizedBox(height: 16),
                        _buildTextFieldWithLabel(
                          label: "Activités Génératrices de Revenus",
                          controller:
                              _membresQuiMenentDesActivitesGeneratricesDeRevenusController,
                          hint: "0",
                          keyboardType: TextInputType.number,
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

                  // SECTION 7: AUTRES INFORMATIONS
                  _buildSectionHeader("AUTRES INFORMATIONS", Icons.more_horiz),
                  const SizedBox(height: 12),
                  _buildCard(
                    child: Column(
                      children: [
                        _buildTextFieldWithLabel(
                          label: "Membres présents à la réunion",
                          controller: _nbredeMembrePresentAlaReunionController,
                          validator: (value) => value!.isEmpty
                              ? "Ce champ est obligatoire"
                              : null,
                          hint: "Nombre de membres présents",
                          keyboardType: TextInputType.number,
                        ),
                        const SizedBox(height: 16),
                        _buildTextFieldWithLabel(
                          label: "Membres abandonnés",
                          controller: _memmbreAbandonneController,
                          validator: (value) => value!.isEmpty
                              ? "Ce champ est obligatoire"
                              : null,
                          hint: "Nombre de membres abandonnés",
                          keyboardType: TextInputType.number,
                        ),
                        const SizedBox(height: 16),
                        _buildTextFieldWithLabel(
                          label: "Valeur des Prêts en Cours",
                          controller: _valeurDesPretsEnCoursController,
                          validator: (value) => value!.isEmpty
                              ? "Ce champ est obligatoire"
                              : null,
                          hint: "Montant",
                          keyboardType: TextInputType.number,
                          prefixIcon: Icons.credit_card,
                        ),
                        const SizedBox(height: 16),
                        _buildTextFieldWithLabel(
                          label: "Âge du Groupe (en mois)",
                          controller: _ageDuGroupeEnMoisController,
                          validator: (value) => value!.isEmpty
                              ? "Ce champ est obligatoire"
                              : null,
                          hint: "Âge en mois",
                          keyboardType: TextInputType.number,
                        ),
                        const SizedBox(height: 16),
                        _buildTwoColumnRow(
                          left: _buildTextFieldWithLabel(
                            label: "Groupe connecté à VisionFund",
                            controller: _groupeEnConnectionAvecImfController,
                            validator: (value) => value!.isEmpty
                                ? "Ce champ est obligatoire"
                                : null,
                            hint: "0",
                            keyboardType: TextInputType.number,
                          ),
                          right: _buildTextFieldWithLabel(
                            label: "Membres bénéficiant de VisionFund",
                            controller: _membresBeneficiantDeLimfController,
                            validator: (value) => value!.isEmpty
                                ? "Ce champ est obligatoire"
                                : null,
                            hint: "0",
                            keyboardType: TextInputType.number,
                          ),
                        ),
                        const SizedBox(height: 16),
                        _buildTwoColumnRow(
                          left: _buildTextFieldWithLabel(
                            label: "Femmes bénéficiaires du Programme RC",
                            controller:
                                _femmeAyantBeneficieDuProgrammeRCController,
                            validator: (value) => value!.isEmpty
                                ? "Ce champ est obligatoire"
                                : null,
                            hint: "0",
                            keyboardType: TextInputType.number,
                          ),
                          right: _buildTextFieldWithLabel(
                            label: "Membres Décédés",
                            controller: _membresDecedesController,
                            validator: (value) => value!.isEmpty
                                ? "Ce champ est obligatoire"
                                : null,
                            hint: "0",
                            keyboardType: TextInputType.number,
                          ),
                        ),
                        const SizedBox(height: 16),
                        _buildTextFieldWithLabel(
                          label: "Membres ayant reçu la formation",
                          controller: _membresAyantRecuLaFormationController,
                          validator: (value) => value!.isEmpty
                              ? "Ce champ est obligatoire"
                              : null,
                          hint: "Nombre de membres formés",
                          keyboardType: TextInputType.number,
                        ),
                        const SizedBox(height: 16),
                        _buildTextFieldWithLabel(
                          label: "Autres Caractéristiques",
                          controller: _autresCaracteristiquesController,
                          hint: "Précisez si nécessaire",
                          maxLines: 3,
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 30),

                  // BOUTON D'AJOUT
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _isLoading ? null : _saveGroupe,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: primaryColor,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 24,
                          vertical: 14,
                        ),
                        elevation: 2,
                      ),
                      child: _isLoading
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 2,
                              ),
                            )
                          : const Text(
                              'AJOUTER LE GROUPE',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // Helper widgets pour une meilleure organisation
  Widget _buildSectionHeader(String title, IconData icon) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: primaryColor.withOpacity(0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: primaryColor, size: 22),
        ),
        const SizedBox(width: 12),
        Text(
          title,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: primaryColor,
            letterSpacing: 0.5,
          ),
        ),
      ],
    );
  }

  Widget _buildSubsectionHeader(String title) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Text(
        title,
        style: TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w600,
          color: Colors.grey[800],
        ),
      ),
    );
  }

  Widget _buildCard({
    Widget? child,
    IconData? icon,
    Color? iconColor,
    String? title,
  }) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (title != null) ...[
              Row(
                children: [
                  if (icon != null) ...[
                    Icon(icon, color: iconColor ?? primaryColor, size: 20),
                    const SizedBox(width: 8),
                  ],
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: iconColor ?? Colors.black87,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              const Divider(height: 1),
              const SizedBox(height: 16),
            ],
            if (child != null) child,
          ],
        ),
      ),
    );
  }

  Widget _buildTextFieldWithLabel({
    required String label,
    required TextEditingController controller,
    String? Function(String?)? validator,
    String hint = "",
    TextInputType keyboardType = TextInputType.text,
    IconData? prefixIcon,
    int maxLines = 1,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: Colors.grey[700],
          ),
        ),
        const SizedBox(height: 6),
        TextFormField(
          controller: controller,
          validator: validator,
          keyboardType: keyboardType,
          maxLines: maxLines,
          decoration: InputDecoration(
            hintText: hint.isEmpty ? label : hint,
            hintStyle: TextStyle(color: Colors.grey[400]),
            prefixIcon: prefixIcon != null
                ? Icon(prefixIcon, size: 20, color: primaryColor)
                : null,
            filled: true,
            fillColor: Colors.grey[50],
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.grey[300]!),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.grey[300]!),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: primaryColor, width: 2),
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 14,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDropdownField({
    required String label,
    required String? value,
    required List<String> items,
    required Function(String?) onChanged,
    String? Function(String?)? validator,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: Colors.grey[700],
          ),
        ),
        const SizedBox(height: 6),
        DropdownButtonFormField<String>(
          value: value,
          decoration: InputDecoration(
            filled: true,
            fillColor: Colors.grey[50],
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.grey[300]!),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.grey[300]!),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: primaryColor, width: 2),
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 14,
            ),
          ),
          hint: Text(label),
          items: items.map((String item) {
            return DropdownMenuItem<String>(value: item, child: Text(item));
          }).toList(),
          onChanged: onChanged,
          validator: validator,
        ),
      ],
    );
  }

  Widget _buildTwoColumnRow({
    required Widget left,
    required Widget right,
    double ratio = 0.5,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(flex: (ratio * 100).toInt(), child: left),
        const SizedBox(width: 16),
        Expanded(flex: ((1 - ratio) * 100).toInt(), child: right),
      ],
    );
  }

  Widget _buildThreeColumnRow({
    required Widget left,
    required Widget middle,
    required Widget right,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: left),
        const SizedBox(width: 12),
        Expanded(child: middle),
        const SizedBox(width: 12),
        Expanded(child: right),
      ],
    );
  }
}

Widget myTextField({
  required TextEditingController controller,
  required String labelText,
  String? Function(String?)? validator,
  TextInputType keyboardType = TextInputType.text,
}) {
  return Padding(
    padding: const EdgeInsets.symmetric(vertical: 8.0),
    child: TextFormField(
      validator: validator,
      controller: controller,
      keyboardType: keyboardType,
      decoration: InputDecoration(
        filled: true,
        fillColor: const Color.fromARGB(255, 223, 221, 221),
        labelText: labelText,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      ),
    ),
  );
}
