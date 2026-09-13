import 'package:flutter/material.dart';

enum ActivityType {
  create,
  update,
  delete,
  login,
  logout,
  export,
  import,
  assign,
  validate,
  reject,
}


extension ActivityTypeExtension on ActivityType {
  String get label {
    switch (this) {
      case ActivityType.create:
        return 'Création';
      case ActivityType.update:
        return 'Modification';
      case ActivityType.delete:
        return 'Suppression';
      case ActivityType.login:
        return 'Connexion';
      case ActivityType.logout:
        return 'Déconnexion';
      case ActivityType.export:
        return 'Export';
      case ActivityType.import:
        return 'Import';
      case ActivityType.assign:
        return 'Attribution';
      case ActivityType.validate:
        return 'Validation';
      case ActivityType.reject:
        return 'Rejet';
    }
  }




  IconData get icon {
    switch (this) {
      case ActivityType.create:
        return Icons.add_circle_outline;
      case ActivityType.update:
        return Icons.edit_note;
      case ActivityType.delete:
        return Icons.delete_outline;
      case ActivityType.login:
        return Icons.login;
      case ActivityType.logout:
        return Icons.logout;
      case ActivityType.export:
        return Icons.file_download;
      case ActivityType.import:
        return Icons.file_upload;
      case ActivityType.assign:
        return Icons.assignment;
      case ActivityType.validate:
        return Icons.check_circle_outline;
      case ActivityType.reject:
        return Icons.cancel_outlined;
    }
  }

  Color get color {
    switch (this) {
      case ActivityType.create:
        return Colors.green;
      case ActivityType.update:
        return Colors.blue;
      case ActivityType.delete:
        return Colors.red;
      case ActivityType.login:
        return Colors.teal;
      case ActivityType.logout:
        return Colors.orange;
      case ActivityType.export:
        return Colors.purple;
      case ActivityType.import:
        return Colors.indigo;
      case ActivityType.assign:
        return Colors.brown;
      case ActivityType.validate:
        return Colors.green;
      case ActivityType.reject:
        return Colors.red;
    }
  }
}