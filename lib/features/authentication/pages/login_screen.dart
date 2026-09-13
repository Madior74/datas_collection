import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:datas_collection/features/authentication/model/role.dart';
import 'package:datas_collection/features/authentication/pages/forgot_pw_page.dart';
import 'package:datas_collection/features/dashboard/dashboard_screen.dart';
import 'package:datas_collection/features/authentication/pages/register_screen.dart';
import 'package:datas_collection/features/user/provider/user_provider.dart';
import 'package:datas_collection/core/Widgets/my_text_field.dart';
import 'package:datas_collection/core/shared/theme/colors.dart';
import 'package:datas_collection/core/shared/theme/style.dart';

import 'package:firebase_auth/firebase_auth.dart' as auth;

import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:provider/provider.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  LoginState createState() => LoginState();
}

class LoginState extends State<LoginScreen> {
  //Controllers
  bool _passwordInVisible = true;
  final _formkey = GlobalKey<FormState>();
  final _emailEditController = TextEditingController();
  final _passwordEditController = TextEditingController();
  final _auth = auth.FirebaseAuth.instance;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          child: Column(
            children: [
              //Icon
              Container(
                height: 100,
                width: 100,
                decoration: BoxDecoration(
                  color: primaryColor,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.security,
                  size: 50,
                  color: Colors.white,
                ),
              ),

              //
              const SizedBox(height: 15),
              const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Padding(
                    padding: EdgeInsets.all(8.0),
                    child: Text(
                      'Bienvenue !',
                      style: TextStyle(
                        fontSize: 30.0,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
              const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Padding(
                    padding: EdgeInsets.only(left: 8.0),
                    child: Text(
                      'Connectez-vous pour continuer ',
                      style: TextStyle(
                        fontSize: 23.0,
                        overflow: TextOverflow.ellipsis,
                        color: Colors.grey,
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 30),
              Form(
                key: _formkey,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20.0),
                  child: Column(
                    children: [
                      // Email
                      MyTextfield(
                        controller: _emailEditController,
                        icon: Icons.email,
                        keyboardType: TextInputType.emailAddress,
                        labelText: 'E-mail',
                        obscureText: false,

                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return "Le champ ne doit pas être vide";
                          }
                          if (!RegExp(
                            r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$',
                          ).hasMatch(value)) {
                            return "Adresse e-mail invalide";
                          }
                          return null;
                        },
                      ),

                      const SizedBox(height: 20.0),

                      // Mot de passe
                      MyTextfield(
                        controller: _passwordEditController,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return "Le champ ne doit pas être vide";
                          }
                          return null;
                        },
                        suffixIcon: IconButton(
                          onPressed: () {
                            setState(() {
                              _passwordInVisible = !_passwordInVisible;
                            });
                          },
                          icon: Icon(
                            _passwordInVisible
                                ? Icons.visibility_off
                                : Icons.visibility,
                          ),
                        ),
                        icon: Icons.lock,
                        keyboardType: TextInputType.visiblePassword,
                        labelText: 'Mot de passe',
                        obscureText: _passwordInVisible,
                      ),

                      //Mot de passe oublié
                      const SizedBox(height: 10),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8.0),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            TextButton(
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) {
                                      return ForgotPasswordPage();
                                    },
                                  ),
                                );
                              },
                              child: Text(
                                'Mot de passe oublié ?',
                                style: TextStyle(
                                  color: primaryColor,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 10),

                      // Bouton de connexion
                      Container(
                        margin: const EdgeInsets.symmetric(vertical: 10),
                        width: MediaQuery.of(context).size.width * 0.8,
                        height: 50,
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: ElevatedButton(
                            onPressed: _isLoading
                                ? null
                                : () {
                                    _signIn(context);
                                  },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: primaryColor,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 40,
                                vertical: 15,
                              ),
                              textStyle: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            child: _isLoading
                                ? const SizedBox(
                                    width: 24,
                                    height: 24,
                                    child: CircularProgressIndicator(
                                      color: Colors.white,
                                      strokeWidth: 2,
                                    ),
                                  )
                                : const Text(
                                    "Connexion ",
                                    style: TextStyle(
                                      fontSize: 20,
                                      color: Colors.white,
                                    ),
                                  ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 15),

                      //Sign in with google
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          InkWell(
                            onTap: () => signInWithGoogle(),
                            child: Image.asset(
                              'assets/images/google.png',
                              height: 70,
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 15),

                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            'Nouveau membre ? ',
                            style: TextStyle(fontSize: myFontSize(context, 20)),
                          ),
                          TextButton(
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) {
                                    return const RegisterScreen();
                                  },
                                ),
                              );
                            },
                            child: Text(
                              'Inscrivez-vous',
                              style: TextStyle(
                                color: primaryColor,
                                fontWeight: FontWeight.bold,
                                fontSize: myFontSize(context, 20),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Méthode SignIn
  _signIn(BuildContext context) async {
    if (_formkey.currentState?.validate() ?? false) {
      setState(() {
        _isLoading = true;
      });

      try {
        final userCredential = await _auth.signInWithEmailAndPassword(
          email: _emailEditController.text.trim(),
          password: _passwordEditController.text.trim(),
        );
        final uid = userCredential.user!.uid;

        final doc = await FirebaseFirestore.instance
            .collection('users')
            .doc(uid)
            .get();

        if (!doc.exists ||
            doc.data()?['cluster'] == null ||
            doc.data()?['profil'] == null) {
          final data = doc.data();
          if (mounted) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (context) => RegisterScreen(
                  initialPrenom: data?['prenom'] ?? '',
                  initialNom: data?['nom'] ?? '',
                  initialEmail:
                      data?['email'] ?? _emailEditController.text.trim(),
                  startAtStep: 1, // saute directement au cluster
                  existingUid: uid,
                ),
              ),
            );
          }
          return;
        } else {
          if (!mounted) return;

          setState(() {
            _isLoading = false;
          });

          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              backgroundColor: Colors.green,
              content: Text(
                'Authentification réussie',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          );
        }

        _emailEditController.clear();
        _passwordEditController.clear();

        await context.read<UserProvider>().loadUserData();

        if (!mounted) return;

        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (context) => const DashboardScreen()),
          (route) => false,
        );
      } on auth.FirebaseAuthException catch (e) {
        print("Erreur de connexion: ${e.code} - ${e.message}");
        if (mounted) {
          setState(() {
            _isLoading = false;
          });
        }

        String message = 'Erreur de connexion';
        if (e.code == 'user-not-found') {
          message = 'Aucun utilisateur trouvé pour cet e-mail.';
        } else if (e.code == 'wrong-password') {
          message = 'Mot de passe incorrect.';
        }

        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            content: Text(message),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('OK', style: TextStyle(color: Colors.red)),
              ),
            ],
          ),
        );
      } finally {
        if (mounted) {
          setState(() {
            _isLoading = false;
          });
        }
      }
    }
  }

  //Sign in with google
  Future<void> signInWithGoogle() async {
    if (_isLoading) return;
    setState(() {
      _isLoading = true;
    });

    try {
      // 1. Initialisation
      await GoogleSignIn.instance.initialize(
        serverClientId:
            '146270386030-35cvrs2gqiuanin40mlig7ua42d0meop.apps.googleusercontent.com',
      );

      // 2. Authentification Google (identité)
      final googleUser = await GoogleSignIn.instance.authenticate();

      // 3. Autorisation (scopes)
      final List<String> scopes = ['email', 'profile'];
      final clientAuth = await googleUser.authorizationClient.authorizeScopes(
        scopes,
      );

      // 4. Création de la credential Firebase
      final credential = auth.GoogleAuthProvider.credential(
        idToken: googleUser.authentication.idToken,
        accessToken: clientAuth.accessToken,
      );

      // 5. Connexion à Firebase Auth
      final userCredential = await auth.FirebaseAuth.instance
          .signInWithCredential(credential);
      final newUser = userCredential.user;

      if (newUser == null) {
        if (mounted) {
          setState(() {
            _isLoading = false;
          });
        }
        return;
      }

      // Récupération / création du document utilisateur
      final docRef = FirebaseFirestore.instance
          .collection('users')
          .doc(newUser.uid);
      final doc = await docRef.get();

      // Extraction des données Google
      String prenomGoogle = '';
      String nomGoogle = '';
      if (newUser.displayName != null && newUser.displayName!.isNotEmpty) {
        final List<String> nameParts = newUser.displayName!.split(' ');
        prenomGoogle = nameParts.first;
        nomGoogle = nameParts.length > 1 ? nameParts.sublist(1).join(' ') : '';
      }
      final emailGoogle = newUser.email ?? googleUser.email ?? '';

      // Décision : doit-il s’inscrire / compléter son profil ?
      final needsRegistration =
          !doc.exists ||
          doc.data()?['cluster'] == null ||
          doc.data()?['profil'] == null;

   

      if (needsRegistration) {
        // Si le document n’existe pas, on le crée avec les champs de base
        if (!doc.exists) {
          await docRef.set({
            'uid': newUser.uid,
            'prenom': prenomGoogle,
            'nom': nomGoogle,
            'email': emailGoogle,
            'cluster': null,
            'profil': null,
            'role': TypeRole.utilisateur.name,
            'dateInscription': DateTime.now().toIso8601String(),
          });
        }

        if (mounted) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (context) => RegisterScreen(
                initialPrenom: prenomGoogle,
                initialNom: nomGoogle,
                initialEmail: emailGoogle,
                startAtStep: 1,
                existingUid: newUser.uid,
              ),
            ),
          );
        }
      } else {
        // Utilisateur déjà complètement inscrit → Dashboard
        if (mounted) {
          await context.read<UserProvider>().loadUserData();
          Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(builder: (context) => const DashboardScreen()),
            (route) => false,
          );
        }
      }
    } catch (e) {
      print('Erreur de connexion Google: $e');

      if (mounted) {
        setState(() {
          _isLoading = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            backgroundColor: Colors.red,
            content: Text('Échec de la connexion avec Google'),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }
}
