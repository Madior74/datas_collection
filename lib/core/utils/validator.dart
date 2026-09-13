class Validators {
  static final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
  
  static String? email(String? value) {
    if (value == null || value.isEmpty) return 'L\'email est obligatoire';
    if (!emailRegex.hasMatch(value)) return 'Entrez un email valide';
    return null;
  }

  static String? password(String? value) {
    if (value == null || value.isEmpty) return 'Le mot de passe est obligatoire';
    if (value.length < 8) return 'Le mot de passe doit contenir au moins 8 caractères';
    return null;
  }
}