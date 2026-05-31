import 'package:datas_collection/features/reunions/reunions_screen.dart';
import 'package:datas_collection/features/groupes/list_groupe.dart';
import 'package:datas_collection/features/home_screen.dart';
import 'package:datas_collection/theme/colors.dart';
import 'package:flutter/material.dart';

// ignore: must_be_immutable
class BottomNav extends StatefulWidget {
  int indexSelection;
  BottomNav({super.key, required this.indexSelection});

  @override
  State<BottomNav> createState() => _BottomNavState();
}

class _BottomNavState extends State<BottomNav> {
  void getSelectItem() {
    switch (widget.indexSelection) {
      case 0:
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const HomeScreen()),
        );
        break;
      case 1:
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const GroupesScreen()),
        );
        break;
      case 2:
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const CotisationsScreen()),
        );
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return BottomNavigationBar(
      selectedItemColor: accentColor,
      unselectedItemColor: Colors.white,
      backgroundColor: primaryColor,
      items: const [
        BottomNavigationBarItem(label: "Accueil", icon: Icon(Icons.home)),
        BottomNavigationBarItem(label: "Groupes", icon: Icon(Icons.groups_2)),
        BottomNavigationBarItem(label: "Suivi", icon: Icon(Icons.event)),
      ],
      currentIndex: widget.indexSelection,
      onTap:
          (
            newIndex,
          ) //Déclare une fonction anonyme qui prend newIndex comme paramètre
          {
            setState(() {
              widget.indexSelection = newIndex;
              getSelectItem();
            });
          },
    );
  }
}
