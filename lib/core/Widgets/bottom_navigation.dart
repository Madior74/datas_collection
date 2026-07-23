import 'package:datas_collection/features/dashboard/dashboard_screen.dart';
import 'package:datas_collection/features/groupes/presentation/pages/liste_groupes_page.dart';
import 'package:datas_collection/features/reunions/presentation/pages/reunion_list_page.dart';
import 'package:datas_collection/features/user/profil_screen.dart';
import 'package:datas_collection/core/shared/theme/colors.dart';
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
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const DashboardScreen()),
        );
        break;
      case 1:
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const ListeGroupesPage()),
        );
        break;
      case 2:
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const ReunionListPage()),
        );
        break;
      case 3:
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const ProfilScreen()),
        );
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return BottomNavigationBar(
      type: BottomNavigationBarType.fixed,
      selectedItemColor: accentColor,
      unselectedItemColor: Colors.white,
      backgroundColor: primaryColor,

      items: const [
        BottomNavigationBarItem(label: "Accueil", icon: Icon(Icons.home)),
        BottomNavigationBarItem(label: "Groupes", icon: Icon(Icons.groups_2)),
        BottomNavigationBarItem(label: "Suivi", icon: Icon(Icons.event)),
        BottomNavigationBarItem(label: "Profil", icon: Icon(Icons.person)),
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
