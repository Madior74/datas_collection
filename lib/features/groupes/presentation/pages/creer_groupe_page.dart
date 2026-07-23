import 'package:datas_collection/features/groupes/data/models/regles_model.dart';
import 'package:datas_collection/features/groupes/presentation/provider/groupe_provider.dart';
import 'package:datas_collection/features/user/provider/user_provider.dart';
import 'package:datas_collection/core/Widgets/my_textField.dart';
import 'package:datas_collection/core/Widgets/section_card.dart';
import 'package:datas_collection/core/shared/theme/colors.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class CreerGroupePage extends StatefulWidget {
  const CreerGroupePage({Key? key}) : super(key: key);

  @override
  State<CreerGroupePage> createState() => _CreerGroupePageState();
}

class _CreerGroupePageState extends State<CreerGroupePage> {
  final _formKey = GlobalKey<FormState>();
  final _nomController = TextEditingController();
  final _villageController = TextEditingController();
  final _communeController = TextEditingController();
  final _departementController = TextEditingController();
  final _nomPresidentController = TextEditingController();
  final _telephonePresidentController = TextEditingController();
  final _nomSecretaireController = TextEditingController();
  final _telephoneSecretaireController = TextEditingController();
  final _montantEpargneMinParReunionCtrl = TextEditingController();
  final _tauxInteretPret = TextEditingController();
  final _nomFondSpecialCtrl = TextEditingController();
  final _montantFondSpecialCtrl = TextEditingController();
  bool _actif = true;
  final _descriptionFondSpecialCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final userProvider = context.read<UserProvider>();
      if (userProvider.userData == null) {
        userProvider.loadUserData();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final userProvider = Provider.of<UserProvider>(context);
    if (userProvider.isLoading) {
      return Scaffold(
        appBar: AppBar(title: Text('Nouveau Groupe')),
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Créer un groupe'),
        backgroundColor: primaryColor,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              //SectionCard
              SectionCard(
                icon: Icons.group_work_outlined,
                title: 'Informations du groupe',
                color: secondaryColor,
                children: [
                  MyTextfield(
                    controller: _nomController,
                    labelText: 'Nom du groupe',

                    icon: Icons.group,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Veuillez entrer le nom du groupe';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  MyTextfield(
                    controller: _villageController,
                    labelText: 'Village',
                    icon: Icons.location_city,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Veuillez entrer le village';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: MyTextfield(
                          controller: _departementController,
                          labelText: 'Département',
                          icon: Icons.map,
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Veuillez entrer le département';
                            }
                            return null;
                          },
                        ),
                      ),
                      const SizedBox(width: 16),

                      Expanded(
                        child: MyTextfield(
                          controller: _communeController,
                          labelText: 'Commune',
                          icon: Icons.location_on,
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Veuillez entrer la commune';
                            }
                            return null;
                          },
                        ),
                      ),
                    ],
                  ),
                ],
              ),

              const SizedBox(height: 16),
              //Regles
              SectionCard(
                icon: Icons.rule,
                title: "Règles",
                color: secondaryColor,
                children: [
                  MyTextfield(
                    controller: _montantEpargneMinParReunionCtrl,
                    labelText: "Montant de l'Epargne par Réunion",
                    icon: Icons.savings,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return "Veuillez  entrer le montant de l'épargne";
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),

                  MyTextfield(
                    controller: _tauxInteretPret,
                    labelText: "Taux d'intérêt des prêts",
                    icon: Icons.percent,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return "Veuillez  entrer le taux d'intérêt des prêts";
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                ],
              ),
              const SizedBox(height: 16),

              const SizedBox(height: 16),

              SectionCard(
                icon: Icons.person_outline,
                title: 'Président',
                color: secondaryColor,
                children: [
                  MyTextfield(
                    controller: _nomPresidentController,
                    labelText: 'Nom du président',
                    icon: Icons.person,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Veuillez entrer le nom du président';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  MyTextfield(
                    controller: _telephonePresidentController,
                    labelText: 'Téléphone du président',
                    icon: Icons.phone,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Veuillez entrer le téléphone du président';
                      }
                      return null;
                    },
                  ),
                ],
              ),

              const SizedBox(height: 16),

              SectionCard(
                icon: Icons.edit_note_outlined,
                title: 'Secrétaire',
                color: secondaryColor,
                children: [
                  MyTextfield(
                    controller: _nomSecretaireController,
                    labelText: 'Nom du secrétaire',
                    icon: Icons.person,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Veuillez entrer le nom du secrétaire';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  MyTextfield(
                    controller: _telephoneSecretaireController,
                    labelText: 'Téléphone du secrétaire',
                    icon: Icons.phone,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Veuillez entrer le téléphone du secrétaire';
                      }
                      return null;
                    },
                  ),
                ],
              ),

              const SizedBox(height: 32),
              ElevatedButton(
                onPressed: _submitForm,
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryColor,
                  padding: const EdgeInsets.symmetric(vertical: 20),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: const Text(
                  'Créer le groupe',
                  style: TextStyle(fontSize: 16, color: Colors.white),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _submitForm() async {
    if (_formKey.currentState!.validate()) {
      final userProvider = Provider.of<UserProvider>(context, listen: false);

      if (userProvider.userData == null) {
        await userProvider.loadUserData();
      }

      if (userProvider.userData == null) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Profil utilisateur introuvable. Déconnectez-vous puis reconnectez-vous.',
            ),
          ),
        );
        return;
      }

      print('User cluster: ${userProvider.userCluster}');
      print('Is admin: ${userProvider.isAdmin}');
      print('User data: ${userProvider.userData}');
      print('User ID: ${userProvider.userData?['uid']}');

      if (userProvider.userCluster.isEmpty && !userProvider.isAdmin) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Votre profil n\'a pas de cluster assigné. Contactez un administrateur.',
            ),
          ),
        );
        return;
      }

      final groupeProvider = context.read<GroupeProvider>();
      final userData = userProvider.userData!;
      final prenom = userData['prenom']?.toString() ?? '';
      final nom = userData['nom']?.toString() ?? '';
      final createurNom = '$prenom $nom'.trim();
      final email = userData['email']?.toString() ?? '';

      final success = await groupeProvider.createGroupe(
        nom: _nomController.text,
        village: _villageController.text,
        commune: _communeController.text,
        departement: _departementController.text,
        cluster: userProvider.userCluster,
        creatorId: userData['uid'] as String,
        createurNom: createurNom.isEmpty ? 'Inconnu' : createurNom,
        nomPresident: _nomPresidentController.text,
        telephonePresident: _telephonePresidentController.text,
        nomSecretaire: _nomSecretaireController.text,
        telephoneSecretaire: _telephoneSecretaireController.text,
        userEmail: email,
        regles: Regles(
          montantEpargneMinParReunion: double.parse(
            _montantEpargneMinParReunionCtrl.text,
          ),
          tauxInteretPret: double.parse(_tauxInteretPret.text),
        ),
      );

      if (!mounted) return;

      if (success) {
        Navigator.pop(context, true);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Groupe créé avec succès!')),
        );
      } else if (groupeProvider.errorMessage != null) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(groupeProvider.errorMessage!)));
      }
    }
  }

  @override
  void dispose() {
    _nomController.dispose();
    _villageController.dispose();
    _communeController.dispose();
    _departementController.dispose();
    _nomPresidentController.dispose();
    _telephonePresidentController.dispose();
    _nomSecretaireController.dispose();
    _telephoneSecretaireController.dispose();
    _montantEpargneMinParReunionCtrl.dispose();
    _tauxInteretPret.dispose();
    _nomFondSpecialCtrl.dispose();
    _montantFondSpecialCtrl.dispose();
    _descriptionFondSpecialCtrl.dispose();
    super.dispose();
  }
}
