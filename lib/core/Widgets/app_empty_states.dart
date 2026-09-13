import 'package:datas_collection/core/Widgets/empty_state.dart';
import 'package:flutter/material.dart';

class AppEmptyStates {
  static Widget groups() {
    return const EmptyState(
      icon: Icons.groups_outlined,
      title: 'Aucun groupe',
      message: 'Commencer par creer un groupe.',
      
    );
  }

  static Widget meetings() {
    return const EmptyState(
      icon: Icons.event_busy_outlined,
      title: 'Aucune réunion',
      message: 'Aucune réunion n’a encore été enregistrée.',
    );
  }

  static Widget savings() {
    return const EmptyState(
      icon: Icons.savings_outlined,
      title: 'Aucune épargne',
      message: 'Aucune opération d’épargne n’a encore été enregistrée.',
    );
  }

  static Widget credits() {
    return const EmptyState(
      icon: Icons.credit_card_off_outlined,
      title: 'Aucun crédit',
      message: 'Aucun crédit n’a encore été enregistré.',
    );
  } static Widget utilisateurs() {
    return const EmptyState(
      icon: Icons.person_3_rounded,
      title: 'Aucun utilisateur',
      message: 'Aucun utilisateur n’a encore été enregistré.',
    );
  }
}
