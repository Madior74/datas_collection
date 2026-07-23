enum StatutCredit { enCours, solde, annule }

extension StatutCreditX on StatutCredit {
  String get label {
    switch (this) {
      case StatutCredit.enCours:
        return 'En cours';
      case StatutCredit.solde:
        return 'Soldé';
      case StatutCredit.annule:
        return 'Annulé';
    }
  }

  String get name => toString().split('.').last;

  static StatutCredit fromString(String value) {
    return StatutCredit.values.firstWhere(
      (e) => e.name == value,
      orElse: () => StatutCredit.enCours,
    );
  }
}
