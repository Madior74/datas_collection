import 'package:datas_collection/Services/FirestoreHelper.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AddMeeting extends StatefulWidget {
  final String groupeId;

  const AddMeeting({super.key, required this.groupeId});

  @override
  _AddMeetingState createState() => _AddMeetingState();
}

class _AddMeetingState extends State<AddMeeting> {
  String userEmail = "";
  String userCluster = "";
  bool _isLoading = false;

  late FirestoreHelper handler;

  @override
  void initState() {
    super.initState();
    handler = FirestoreHelper.instance;
    fetchUserData(); // fetchUserData
  }

  void fetchUserData() async {
    User? currentUser = FirebaseAuth.instance.currentUser;

    if (currentUser != null) {
      var userData = await FirebaseFirestore.instance
          .collection('users')
          .doc(currentUser.uid)
          .get();

      if (mounted) {
        setState(() {
          userEmail = userData['email'] ?? "";
          userCluster = userData['cluster'] ?? "";
          print("Email est : $userEmail");
          print("Cluster est : $userCluster");
        });
      }
    } else {
      print("Utilisateur non connecté.");
    }
  }

  final formKey = GlobalKey<FormState>();
  DateTime? selectedDate;

  // Controllers pour les champs de saisie
  final nombreMembresPresentController = TextEditingController();
  final nombreAbandonsController = TextEditingController();
  final valeurEpargneController = TextEditingController();
  final valeurCreditsEnCoursController = TextEditingController();
  final nombreCreditsEnCoursController = TextEditingController();
  final abandonCreancesCycleController = TextEditingController();
  final fondsDeCreditController = TextEditingController();
  final fondsSocialController = TextEditingController();
  final dateController = TextEditingController();

  final List<String> reponses = ['Oui', 'Non'];
  String? selectedS4t;
  String? selectedPrm;
  String? selectedEduFin;
  String? selectedAGR;

  @override
  void dispose() {
    nombreMembresPresentController.dispose();
    nombreAbandonsController.dispose();
    valeurEpargneController.dispose();
    valeurCreditsEnCoursController.dispose();
    nombreCreditsEnCoursController.dispose();
    abandonCreancesCycleController.dispose();
    fondsDeCreditController.dispose();
    fondsSocialController.dispose();
    dateController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text("Nouvelle Réunion !!"),
      content: SizedBox(
        width: 800,
        height: 500,
        child: SingleChildScrollView(
          child: Form(
            key: formKey,
            child: Column(
              children: [
                GestureDetector(
                  onTap: () async {
                    final date = await showDatePicker(
                      context: context,
                      initialDate: selectedDate ?? DateTime.now(),
                      firstDate: DateTime(1500),
                      lastDate: DateTime.now(),
                    );
                    if (date != null) {
                      setState(() {
                        selectedDate = date;
                        dateController.text =
                            "${date.day}/${date.month}/${date.year}";
                      });
                    }
                  },
                  child: AbsorbPointer(
                    child: TextField(
                      controller: dateController,
                      decoration: InputDecoration(
                        labelText: "Date de la Réunion",
                        prefixIcon: Icon(Icons.date_range),
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ),
                ),
                SizedBox(height: 15),
                _buildTextField(
                  nombreMembresPresentController,
                  "Nombre de membres présents à la réunion",
                  Icons.groups_2,
                ),
                SizedBox(height: 15),
                _buildTextField(
                  nombreAbandonsController,
                  "Nombre d’abandons",
                  Icons.person_off,
                ),
                SizedBox(height: 15),
                _buildTextField(
                  valeurEpargneController,
                  "Valeur de l'épargne, cycle actuel",
                  Icons.savings_rounded,
                ),
                SizedBox(height: 15),
                _buildTextField(
                  valeurCreditsEnCoursController,
                  "Actuel Valeur des crédits en cours",
                  Icons.attach_money_rounded,
                ),
                SizedBox(height: 15),
                _buildTextField(
                  nombreCreditsEnCoursController,
                  "Nombre de crédits en cours",
                  Icons.format_list_numbered_outlined,
                ),
                SizedBox(height: 15),
                _buildTextField(
                  abandonCreancesCycleController,
                  "Abandons de créances, cycle actuel",
                  Icons.money_off_csred,
                ),
                SizedBox(height: 15),
                _buildTextField(
                  fondsDeCreditController,
                  "Fonds de crédit / Espèces en caisse",
                  Icons.attach_money_outlined,
                ),
                SizedBox(height: 15),
                _buildTextField(
                  fondsSocialController,
                  "Fonds Social",
                  Icons.attach_money_outlined,
                ),
                SizedBox(height: 15),
                _buildDropdown(
                  'Le groupe est-il formé sur les standards de S4T ?',
                  selectedS4t,
                  (value) => setState(() => selectedS4t = value),
                ),
                SizedBox(height: 15),
                _buildDropdown(
                  'Le groupe est-il formé sur la PRM ?',
                  selectedPrm,
                  (value) => setState(() => selectedPrm = value),
                ),
                SizedBox(height: 15),
                _buildDropdown(
                  'Le groupe est-il formé sur l\'éducation Financière ?',
                  selectedEduFin,
                  (value) => setState(() => selectedEduFin = value),
                ),
                SizedBox(height: 15),
                _buildDropdown(
                  'Le groupe est-il formé sur les AGR ?',
                  selectedAGR,
                  (value) => setState(() => selectedAGR = value),
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () {
            Navigator.of(context).pop();
          },
          child: Text("Annuler", style: TextStyle(color: Colors.red)),
        ),
        TextButton(
          onPressed: _isLoading
              ? null
              : () {
                  if (formKey.currentState!.validate() &&
                      selectedDate != null) {
                    saveMeeting();
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text("Veuillez remplir tous les champs."),
                      ),
                    );
                  }
                },
          child: _isLoading
              ? Center(child: CircularProgressIndicator(color: Colors.white))
              : Text(
                  "Enregistrer",
                  style: TextStyle(
                    color: Colors.blue,
                    fontWeight: FontWeight.bold,
                  ),
                ),
        ),
      ],
    );
  }

  Widget _buildTextField(
    TextEditingController controller,
    String labelText,
    IconData icon,
  ) {
    return TextFormField(
      controller: controller,
      decoration: InputDecoration(
        labelText: labelText,
        prefixIcon: Icon(icon),
        border: OutlineInputBorder(),
      ),
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Veuillez renseigner ce Champ';
        }
        return null;
      },
      keyboardType: TextInputType.number,
    );
  }

  Widget _buildDropdown(
    String labelText,
    String? currentValue,
    ValueChanged<String?> onChanged,
  ) {
    return DropdownButtonFormField<String>(
      decoration: InputDecoration(
        labelText: labelText,
        prefixIcon: Icon(Icons.info),
        border: OutlineInputBorder(),
      ),
      initialValue: currentValue,
      items: reponses.map((String response) {
        return DropdownMenuItem<String>(value: response, child: Text(response));
      }).toList(),
      onChanged: onChanged,
      validator: (value) {
        if (value == null) {
          return 'Veuillez sélectionner une Réponse';
        }
        return null;
      },
    );
  }

  Future<void> saveMeeting() async {
    setState(() {
      _isLoading = true;
    });
    // Validation supplémentaire pour s'assurer que la valeur de l'épargne n'est pas supérieure au fonds de crédit
    if (valeurEpargneController.text.isNotEmpty &&
        fondsDeCreditController.text.isNotEmpty &&
        double.parse(valeurEpargneController.text) >
            double.parse(fondsDeCreditController.text)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          backgroundColor: Colors.red,
          content: Text(
            "La valeur de l'épargne ne peut pas être supérieure au fonds de crédit",
          ),
        ),
      );
    }

    // Récupérer les valeurs des contrôleurs
    String mois = "${selectedDate!.month}/${selectedDate!.year}";
    int nombreMembresPresent =
        int.tryParse(nombreMembresPresentController.text) ?? 0;
    int nombreAbandons = int.tryParse(nombreAbandonsController.text) ?? 0;
    double valeurEpargne = double.tryParse(valeurEpargneController.text) ?? 0;
    double valeurCreditsEnCours =
        double.tryParse(valeurCreditsEnCoursController.text) ?? 0;
    int nombreCreditsEnCours =
        int.tryParse(nombreCreditsEnCoursController.text) ?? 0;
    int abandonCreancesCycle =
        int.tryParse(abandonCreancesCycleController.text) ?? 0;
    double fondsDeCredit = double.tryParse(fondsDeCreditController.text) ?? 0;
    double fondsSocial = double.tryParse(fondsSocialController.text) ?? 0;

    try {
      // Vérifier qu'il n'existe pas déjà une réunion ce jour-là pour ce groupe
      QuerySnapshot reunionsExistantes = await FirebaseFirestore.instance
          .collection('reunions')
          .where('groupeId', isEqualTo: widget.groupeId)
          .get();

      final selectedYear = selectedDate!.year;
      final selectedMonth = selectedDate!.month;

      for (var doc in reunionsExistantes.docs) {
        final dateStr = doc['dateReunion'];
        if (dateStr != null) {
          final existingDate = DateTime.tryParse(dateStr);
          if (existingDate != null &&
              existingDate.year == selectedYear &&
              existingDate.month == selectedMonth) {
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  backgroundColor: Colors.red,
                  content: Text(
                    "Une réunion existe déjà pour ce groupe à cette date. "
                    "Impossible de créer deux réunions le même mois.",
                  ),
                ),
              );
              setState(() => _isLoading = false);
            }
            return;
          }
        }
      }

      // Référencer le document du groupe
      DocumentReference groupeRef = FirebaseFirestore.instance
          .collection('groupes')
          .doc(widget.groupeId);

      // Récupérer le nom du groupe
      DocumentSnapshot groupeSnapshot = await groupeRef.get();
      String nomGroupe = groupeSnapshot['nom'] ?? 'Groupe Inconnu';
      // Récupérer le nombre total de membres dans le groupe
      print("Le total des Membres");

      int totalMembres = groupeSnapshot['nombreMembres'];
      print(totalMembres);

      // Calcul des taux
      double tauxDePresence = totalMembres > 0
          ? (nombreMembresPresent / totalMembres) * 100
          : 0.0;
      double tauxDabandon = totalMembres > 0
          ? (nombreAbandons / totalMembres) * 100
          : 0.0;
      double tauxDutilisationDesFonds = fondsDeCredit >= 0
          ? (valeurCreditsEnCours / fondsDeCredit) * 100
          : 0.0;
      double tauxDePassationEnPerte = valeurCreditsEnCours > 0
          ? (abandonCreancesCycle / valeurCreditsEnCours) * 100
          : 0.0;
      double soldeEnCaisse = fondsDeCredit - valeurEpargne;

      // Enregistrer les données de la réunion
      await FirebaseFirestore.instance.collection('reunions').add({
        'groupeId': widget.groupeId,
        'email': userEmail,
        'cluster': userCluster,
        'nomGroupe': nomGroupe,
        'mois': mois,
        'nombreMembresPresent': nombreMembresPresent,
        'nombreAbandons': nombreAbandons,
        'valeurEpargne': valeurEpargne,
        'valeurCreditsEnCours': valeurCreditsEnCours,
        'nombreCreditsEnCours': nombreCreditsEnCours,
        'abandonCreancesCycle': abandonCreancesCycle,
        'fondsSocial': fondsSocial,
        'fondsDeCredit': fondsDeCredit,
        'soldeEnCaisse': soldeEnCaisse,
        'dateReunion': selectedDate!.toIso8601String(),
        'tauxDePresence': tauxDePresence,
        'tauxDabandon': tauxDabandon,
        'tauxDutilisationDesFonds': tauxDutilisationDesFonds,
        'tauxDePassationEnPerte': tauxDePassationEnPerte,
        'reponseS4T': selectedS4t,
        'reponsePRM': selectedPrm,
        'reponseEduFin': selectedEduFin,
        'reponseAGR': selectedAGR,
      });

      // Mettre à jour le champ valeurEpargnes du groupe
      await groupeRef.update({
        'valeurEpargnes': FieldValue.increment(valeurEpargne),
      });

      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            backgroundColor: Colors.green,
            content: Text(
              "Cotisation et données de réunion ajoutées avec succès",
            ),
          ),
        );
        setState(() {});
      }
    } catch (e) {
      print("Erreur lors de l'ajout des données: $e");
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Erreur: $e")));
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }
}
