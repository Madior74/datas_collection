# Correction du Google Sign-In et mise en place d'une registration unique

Ce document décrit la cause probable de l'absence de prénom/nom lors de la connexion Google, le correctif recommandé et une approche pour uniformiser le parcours d'inscription (Google + inscription par e-mail) afin que tous les utilisateurs partagent les mêmes écrans de choix de cluster et de profil.

Références:
- Fichier analysé: [lib/features/authentication/pages/login_screen.dart](lib/features/authentication/pages/login_screen.dart)

---

## 1. Constat

- Le `signInWithGoogle()` de `login_screen.dart` s'authentifie auprès de Google et de Firebase mais ne stocke jamais explicitement le prénom/nom de l'utilisateur dans la collection `users`.
- Conséquence: les écrans d'onboarding (`GoogleOnboardingScreen`) ne trouvent pas les champs `firstName`/`lastName` (ou `prenom`/`nom`) et l'application considère le profil comme incomplet.

## 2. Cause

- L'objet retourné par l'API Google (`GoogleSignInAccount` / `userCredential.user`) contient `displayName` / `email` / `photoURL` mais le code actuel ne récupère pas ou ne persiste pas `displayName`, ni ne le découpe en `firstName`/`lastName`.
- Parfois `user.displayName` peut être non null, mais si vous n'écrivez rien en base (`users/{uid}`), la logique suivante: `if (!doc.exists || doc.data()?['cluster'] == null || doc.data()?['profil'] == null)` reste vraie et redirige vers l'onboarding.

## 3. Correctif recommandé (résumé)

- Extraire les informations de `GoogleSignInAccount` après l'authentification (notamment `displayName`) et en déduire `firstName` et `lastName`.
- À la première connexion (ou si les champs sont manquants), écrire/mettre à jour la doc `users/{uid}` avec `displayName`, `firstName`, `lastName`, `email`, `photoURL`, `createdAt`.
- Adapter également le flux d'inscription par e-mail pour écrire exactement les mêmes champs (même clé, même schéma).
- Unifier les écrans d'onboarding (ex: `OnboardingScreen`) pour qu'ils soient utilisés par les deux méthodes d'authentification.

## 4. Exemple de code (patch pour `signInWithGoogle()`)

Remplacez la méthode `signInWithGoogle()` par la version suivante (extrait et adapté) :

```dart
// Important: import 'package:google_sign_in/google_sign_in.dart';
Future<void> signInWithGoogle() async {
  try {
    final googleSignIn = GoogleSignIn(scopes: ['email', 'profile']);

    final account = await googleSignIn.signIn();
    if (account == null) return; // utilisateur a annulé

    final googleAuth = await account.authentication;

    final credential = auth.GoogleAuthProvider.credential(
      idToken: googleAuth.idToken,
      accessToken: googleAuth.accessToken,
    );

    final userCredential = await auth.FirebaseAuth.instance
        .signInWithCredential(credential);

    final newUser = userCredential.user;
    if (newUser == null) throw Exception('Impossible de récupérer l\'utilisateur firebase');

    // Extraire displayName et découper
    final displayName = account.displayName ?? newUser.displayName ?? '';
    String firstName = '';
    String lastName = '';
    if (displayName.isNotEmpty) {
      final parts = displayName.split(RegExp(r'\s+'));
      firstName = parts.first;
      lastName = parts.length > 1 ? parts.sublist(1).join(' ') : '';
    }

    final docRef = FirebaseFirestore.instance.collection('users').doc(newUser.uid);
    final doc = await docRef.get();

    // Toujours écrire au minimum ces champs pour normaliser le schéma
    final baseData = {
      'email': newUser.email,
      'displayName': displayName,
      'firstName': firstName,
      'lastName': lastName,
      'photoURL': newUser.photoURL,
      'updatedAt': FieldValue.serverTimestamp(),
    };

    if (!doc.exists) {
      await docRef.set({
        ...baseData,
        'createdAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    } else {
      // Merge : ajoute les champs manquants sans écraser
      await docRef.set(baseData, SetOptions(merge: true));
    }

    // Ensuite, même logique d'onboarding existante : vérifier cluster/profil
    final loadedDoc = await docRef.get();
    if (!loadedDoc.exists ||
        loadedDoc.data()?['cluster'] == null ||
        loadedDoc.data()?['profil'] == null) {
      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => const GoogleOnboardingScreen(),
          ),
        );
      }
      return;
    }

    // Si tout est OK, charger les données utilisateur et naviguer vers le dashboard
    if (mounted) {
      await context.read<UserProvider>().loadUserData();
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (context) => const DashboardScreen()),
        (route) => false,
      );
    }
  } catch (e, st) {
    print('Erreur Google SignIn: $e');
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Échec de la connexion Google: ${e.toString()}')),
      );
    }
  }
}
```

Notes:
- Cette version utilise `GoogleSignIn().signIn()` standard et `account.displayName` pour récupérer le nom complet.
- On découpe `displayName` sur les espaces pour obtenir `firstName` et `lastName` (approche simple). Pour des noms complexes, vous pouvez demander explicitement `prenom` et `nom` à l'utilisateur lors de l'onboarding.

## 5. Adapter l'inscription par e-mail (Register)

- Dans `RegisterScreen` (ou écran d'inscription existant), assurez-vous que le formulaire demande `prenom` et `nom` ou au minimum `displayName`.
- Lors de la création d'un nouvel utilisateur (`createUserWithEmailAndPassword`), écrivez la même structure de doc `users/{uid}` : `email`, `displayName`, `firstName`, `lastName`, `photoURL` (facultatif), `createdAt`.

Exemple succinct:

```dart
await FirebaseAuth.instance.createUserWithEmailAndPassword(...);
await FirebaseFirestore.instance.collection('users').doc(uid).set({
  'email': email,
  'displayName': '$firstName $lastName',
  'firstName': firstName,
  'lastName': lastName,
  'createdAt': FieldValue.serverTimestamp(),
});
```

## 6. Registration unique & écrans partagés

Objectif: que les utilisateurs Google et e-mail utilisent le même flux pour le choix de `cluster` et `profil`.

Approche:
- Créer (ou renommer) un écran neutre `OnboardingScreen` qui expose les étapes communes: choix du `cluster`, choix du `profil`, éventuelle saisie manuelle de `prenom`/`nom` si manquante.
- Après l'authentification (quelle que soit la méthode), vérifier les mêmes conditions sur `users/{uid}` : présence des champs `cluster` et `profil`.
- Si manquants -> `Navigator.pushReplacement` vers `OnboardingScreen`.
- `OnboardingScreen` écrit les champs `cluster`/`profil` et, si nécessaire, `firstName`/`lastName`.

Benefices:
- Cohérence UX.
- Schéma utilisateur unifié.
- Simplification du code (une seule route pour l'onboarding).

Migration minimale:
- Pour l'instant, si vous voulez éviter de gros refactors, vous pouvez réutiliser `GoogleOnboardingScreen` comme écran générique (par ex. renommer `GoogleOnboardingScreen` en `OnboardingScreen` et remplacer tous les appels existants). Assurez-vous juste qu'il gère bien les cas où le prénom/nom sont manquants.

## 7. Contrôles supplémentaires et bonnes pratiques

- Toujours appeler `SetOptions(merge: true)` pour éviter d'écraser des champs existants.
- Gérer la possibilité que `displayName` ne contienne qu'un seul mot (mettre dans `firstName` et laisser `lastName` vide).
- Ajouter des tests manuels: 1) Connexion Google avec compte complet, 2) Connexion Google avec compte sans `familyName` séparé, 3) Inscription par e-mail.
- Surveillez les règles Firestore pour autoriser l'écriture/lecture du document `users/{uid}` seulement par l'uid correspondant.

## 8. Étapes d'intégration proposées (Checklist)

- [x] Inspecter `lib/features/authentication/pages/login_screen.dart` (fait)
- [ ] Appliquer le patch `signInWithGoogle()` pour persister `firstName`/`lastName`
- [ ] Mettre à jour `RegisterScreen` pour écrire les mêmes champs
- [ ] Créer/adapter `OnboardingScreen` partagé
- [ ] Tester les scénarios (Google, e-mail, utilisateurs existants)
- [ ] Corriger les règles Firestore si nécessaire

## 9. Exemples de tests rapides

- Test 1: Supprimer la doc `users/{uid}` pour un compte Google, se connecter -> l'app doit créer la doc avec `firstName`/`lastName` et rediriger vers `OnboardingScreen` si `cluster`/`profil` manquent.
- Test 2: Créer un compte par e-mail avec `prenom`/`nom` -> vérifier que `users/{uid}` contient les mêmes clés et que l'utilisateur est redirigé correctement.

---

Si vous voulez, j'applique le patch directement dans `lib/features/authentication/pages/login_screen.dart` (changer la méthode `signInWithGoogle()`), et je peux aussi préparer un petit diff pour `RegisterScreen` et renommer `GoogleOnboardingScreen` en `OnboardingScreen`. Voulez-vous que je le fasse maintenant ?
