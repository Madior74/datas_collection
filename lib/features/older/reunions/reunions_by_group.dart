import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:datas_collection/core/Widgets/reunion_card.dart';
import 'package:datas_collection/core/shared/theme/colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';

class ReunionsByGroup extends StatefulWidget {
  final String groupeId;
  const ReunionsByGroup({super.key, required this.groupeId});

  @override
  State<ReunionsByGroup> createState() => _ReunionsByGroupState();
}

class _ReunionsByGroupState extends State<ReunionsByGroup> {
  Stream<QuerySnapshot>? meetingsStream;
  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    fetchData();
  }

  void fetchData() {
    meetingsStream = FirebaseFirestore.instance
        .collection('reunions')
        .where('groupeId', isEqualTo: widget.groupeId)
        .snapshots();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        iconTheme: const IconThemeData(color: Colors.white),
        centerTitle: true,
        backgroundColor: primaryColor,
        title: const Text(
          'Liste des réunions',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
      ),
      body: Container(
        margin: const EdgeInsets.only(left: 10, right: 20, top: 20),

        child: Column(children: [Expanded(child: listMeeting())]),
      ),
    );
  }

  Widget listMeeting() {
    return StreamBuilder(
      stream: meetingsStream,
      builder: (context, AsyncSnapshot<QuerySnapshot> snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        } else if (snapshot.hasError) {
          return Center(child: Text('Erreur: ${snapshot.error}'));
        } else if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return Center(
            child: Column(
              children: [
                SvgPicture.asset("assets/images/empty.svg"),
                Text(
                  "Aucune réunion Trouvée pour ce groupe",
                  style: TextStyle(fontStyle: FontStyle.italic),
                ),
              ],
            ),
          );
        } else {
          return ListView.builder(
            itemCount: snapshot.data!.docs.length,
            itemBuilder: (context, index) {
              DocumentSnapshot ds = snapshot.data!.docs[index];
              String? date = ds['dateReunion'];

              return ReunionCard(
                detailButtton: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      backgroundColor: Colors.blue,
                      content: Text("Fonctionnalité pas encore disponible..."),
                    ),
                  );
                },
                deleteButtton: () => _deleteMeeting(ds.id),
                groupName: ds['nomGroupe'],
                dateReunion: date ?? 'Date Non spécifiée',
                presence: ds['tauxDePresence'],
                fondsDeCredit: ds['fondsDeCredit'],
                valeurEpargne: ds['valeurEpargne'],
              );
            },
          );
        }
      },
    );
  }

  //delete meetings
  void _deleteMeeting(String ds) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Confirmer la suppression"),
        content: const Text(
          "Êtes-vous sûr de vouloir supprimer cette réunion ?",
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop(); // Fermer le dialogue
            },
            child: const Text("Annuler"),
          ),
          TextButton(
            onPressed: () async {
              try {
                await FirebaseFirestore.instance
                    .collection("reunions")
                    .doc(ds)
                    .delete();
                if (mounted) {
                  setState(() {});
                }
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    backgroundColor: Colors.green,
                    content: Text("Reunion supprimé avec succès"),
                  ),
                );
              } catch (e) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text("Erreur lors de la suppression: $e")),
                );
              }

              Navigator.of(context).pop();
            },
            child: Text("Supprimer", style: TextStyle(color: myredColor)),
          ),
        ],
      ),
    );
  }
}
