// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:datas_collection/Widgets/my_textField.dart';
// import 'package:datas_collection/theme/colors.dart';
// import 'package:firebase_auth/firebase_auth.dart';
// import 'package:flutter/material.dart';

// class SignupScreen extends StatefulWidget {
//   const SignupScreen({super.key});

//   @override
//   _SignupScreenState createState() => _SignupScreenState();
// }

// class _SignupScreenState extends State<SignupScreen> {
//   final _formKey = GlobalKey<FormState>();
//   final TextEditingController prenomController = TextEditingController();
//   final TextEditingController nomController = TextEditingController();
//   final TextEditingController telephoneController = TextEditingController();
//   final TextEditingController emailController = TextEditingController();
//   final TextEditingController passwordController = TextEditingController();
//   // final TextEditingController dateNaissanceController = TextEditingController();
//   final TextEditingController adresseController = TextEditingController();
//   final TextEditingController communeController = TextEditingController();
//   bool _isLoading = false;

//   String? _selectedSexe;
//   bool _passwordInVisible = true;

//   String? _selectedRegion;
//   // DateTime? _dateNaissance;
//   String? selectedProfil;

//   bool isEmail(String input) =>
//       RegExp("^[a-zA-Z0-9+_.-]+@[a-zA-Z0-9.-]+.[a-z]").hasMatch(input);
//   bool isPhone(String input) => RegExp(r'^[0-9]{9}$').hasMatch(input);

//   //Liste des Profils
//   final List<String> profils = [
//     "Facilitateur de développement",
//     "Agent villageois",
//     "Volontaire Communautaire",
//   ];
//   //Liste des regions

//   final List<String> clusters = [
//     'Kaffrine',
//     'Koungheul',
//     'Kedougou',
//     'Saraya',
//     'Tambacounda',
//     'Kolda',
//     'Oussouye',
//   ];

//   Future<void> _registerUser() async {
//     if (_formKey.currentState!.validate()) {
//       setState(() {
//         _isLoading = true;
//       });

//       try {
//         // Vérifiez si l'email existe déjà dans Firestore
//         QuerySnapshot querySnapshot = await FirebaseFirestore.instance
//             .collection('users')
//             .where('email', isEqualTo: emailController.text)
//             .get();

//         if (querySnapshot.docs.isNotEmpty) {
//           // Si des documents sont trouvés avec cet email
//           ScaffoldMessenger.of(context).showSnackBar(
//             const SnackBar(
//               backgroundColor: Colors.red,
//               content: Text(
//                 'L\'email est déjà utilisé',
//                 style: TextStyle(color: Colors.white),
//               ),
//             ),
//           );
//           return; // Sortir de la méthode si l'email est déjà utilisé
//         }

//         // Si l'email n'existe pas, créez l'utilisateur
//         UserCredential userCredential = await FirebaseAuth.instance
//             .createUserWithEmailAndPassword(
//               email: emailController.text,
//               password: passwordController.text,
//             );

//         await FirebaseFirestore.instance
//             .collection('users')
//             .doc(userCredential.user!.uid)
//             .set({
//               'prenom': prenomController.text,
//               'nom': nomController.text,
//               'telephone': telephoneController.text,
//               'sexe': _selectedSexe,
//               'email': emailController.text,
//               // 'date_naissance': _dateNaissance!.toIso8601String(),
//               'adresse': adresseController.text,
//               'cluster': _selectedRegion,
//               "profil": selectedProfil,
//               "commune": communeController.text,
//               "dateInscription": DateTime.now().toIso8601String(),
//             });

//         ScaffoldMessenger.of(context).showSnackBar(
//           const SnackBar(
//             backgroundColor: Colors.green,
//             content: Text(
//               'Utilisateur créé avec succès',
//               style: TextStyle(color: Colors.white),
//             ),
//           ),
//         );
//         Navigator.of(context).pop();
//       } on FirebaseAuthException catch (e) {
//         if (e.code == 'weak-password') {
//           ScaffoldMessenger.of(context).showSnackBar(
//             const SnackBar(content: Text('Le mot de passe est trop faible')),
//           );
//         } else {
//           print(e);
//         }
//       } finally {
//         if (mounted) {
//           setState(() {
//             _isLoading = false;
//           });
//         }
//       }
//     }
//   }

//   //List of Steps
//   // List<Step> stepList() =>[

//   // ];

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         iconTheme: const IconThemeData(color: Colors.white),
//         centerTitle: true,
//         title: const Text(
//           'Nouveau Utilisateur',
//           style: TextStyle(color: Colors.white, fontSize: 25),
//         ),
//         backgroundColor: primaryColor,
//       ),
//       body: Padding(
//         padding: const EdgeInsets.all(16.0),
//         child: SingleChildScrollView(
//           child: Form(
//             key: _formKey,
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.stretch,
//               children: [
//                 const SizedBox(height: 16),

//                 //Cluster
//                 MyTextfield(
//                   controller: adresseController,
//                   labelText: 'Adresse',
//                   obscureText: false,
//                   icon: Icons.home,
//                   keyboardType: TextInputType.text,
//                 ),
//                 const SizedBox(height: 8),

//                 TextFormField(
//                   controller: telephoneController,
//                   decoration: InputDecoration(
//                     label: const Text("Telephone"),
//                     border: OutlineInputBorder(
//                       borderRadius: BorderRadius.circular(12),
//                     ),
//                   ),
//                   validator: (value) {
//                     if (value!.isEmpty) {
//                       return "Le champ ne doit pas être vide";
//                     }

//                     return null;
//                   },
//                   keyboardType: TextInputType.phone,
//                 ),
//                 const SizedBox(height: 16),
//                 TextFormField(
//                   controller: emailController,
//                   decoration: InputDecoration(
//                     label: const Text("E-Mail"),
//                     border: OutlineInputBorder(
//                       borderRadius: BorderRadius.circular(12),
//                     ),
//                   ),
//                   validator: (value) {
//                     if (value!.isEmpty) {
//                       return "Le champ ne doit pas être vide";
//                     }
//                     if (!isEmail(value)) return "E-mail invalide";
//                     return null;
//                   },
//                   keyboardType: TextInputType.emailAddress,
//                 ),
//                 MyTextfield(
//                   controller: passwordController,
//                   labelText: 'Mot de passe',
//                   validator: (value) {
//                     if (value == null || value.isEmpty) {
//                       return "Le champ ne doit pas être vide";
//                     }
//                     if (value.length < 6) {
//                       return "Le mot de passe doit contenir au moins 6 caractères";
//                     }
//                     return null;
//                   },
//                   suffixIcon: IconButton(
//                     onPressed: () {
//                       setState(() {
//                         _passwordInVisible = !_passwordInVisible;
//                       });
//                     },
//                     icon: Icon(
//                       _passwordInVisible
//                           ? Icons.visibility_off
//                           : Icons.visibility,
//                     ),
//                   ),
//                   obscureText: _passwordInVisible,
//                   icon: Icons.lock,
//                   keyboardType: TextInputType.visiblePassword,
//                 ),

//                 ElevatedButton(
//                   onPressed: _isLoading ? null : _registerUser,
//                   style: ElevatedButton.styleFrom(
//                     padding: const EdgeInsets.symmetric(vertical: 16),
//                     backgroundColor: primaryColor,
//                     shape: RoundedRectangleBorder(
//                       borderRadius: BorderRadius.circular(10),
//                     ),
//                   ),
//                   child: _isLoading
//                       ? Center(
//                           child: CircularProgressIndicator(color: Colors.white),
//                         )
//                       : const Text(
//                           'S\'inscrire',
//                           style: TextStyle(fontSize: 18, color: Colors.white),
//                         ),
//                 ),
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }

import 'package:datas_collection/features/auth/provider/register_provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../widgets/personal_info_step.dart';
import '../widgets/cluster_step.dart';
import '../widgets/profile_step.dart';
import '../widgets/summary_step.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen>
    with TickerProviderStateMixin {
  late final PageController _pageController;
  late AnimationController _progressController;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
    _progressController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
  }

  @override
  void dispose() {
    _pageController.dispose();
    _progressController.dispose();
    super.dispose();
  }

  void _animateToStep(int step, RegisterProvider provider) {
    provider.goToStep(step);
    _pageController.animateToPage(
      step,
      duration: const Duration(milliseconds: 400),
      curve: Curves.easeInOutCubic,
    );
    _progressController.forward(from: 0);
  }

  Future<void> _handleConfirm(RegisterProvider provider) async {
    final success = await provider.submitRegistration();
    if (success && mounted) {
      _showSuccessDialog();
    }
  }

  void _showSuccessDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const _SuccessDialog(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => RegisterProvider(),
      child: Scaffold(
        backgroundColor: const Color(0xFFF8FAFC),
        body: SafeArea(
          child: Consumer<RegisterProvider>(
            builder: (context, provider, child) {
              return Column(
                children: [
                
                  Expanded(
                    child: PageView(
                      controller: _pageController,
                      physics: const NeverScrollableScrollPhysics(),
                      children: [
                        PersonalInfoStep(
                          firstName: provider.state.firstName,
                          lastName: provider.state.lastName,
                          email: provider.state.email,
                          password: provider.state.password,
                          onSaved: ({
                            required String firstName,
                            required String lastName,
                            required String email,
                            required String password,
                          }) {
                            provider.updatePersonalInfo(
                              firstName: firstName,
                              lastName: lastName,
                              email: email,
                              password: password,
                            );
                          },
                          onNext: provider.nextStep,
                        ),
                        ClusterStep(
                          selectedCluster: provider.state.cluster,
                          onClusterSelected: provider.updateCluster,
                          onNext: provider.nextStep,
                          onBack: provider.previousStep,
                        ),
                        ProfileStep(
                          selectedProfile: provider.state.profile,
                          onProfileSelected: provider.updateProfile,
                          onNext: provider.nextStep,
                          onBack: provider.previousStep,
                        ),
                        SummaryStep(
                          state: provider.state,
                          termsAccepted: provider.termsAccepted,
                          isLoading: provider.isLoading,
                          onTermsChanged: (value) => provider.setTermsAccepted(value ?? false),
                          onConfirm: () => _handleConfirm(provider),
                          onEditStep1: () => _animateToStep(0, provider),
                          onEditStep2: () => _animateToStep(1, provider),
                          onEditStep3: () => _animateToStep(2, provider),
                        ),
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _SuccessDialog extends StatelessWidget {
  const _SuccessDialog();

  @override
  Widget build(BuildContext context) {
    Future.delayed(const Duration(seconds: 2), () {
      if (context.mounted) {
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Registration completed successfully!'),
            backgroundColor: Color(0xFF10B981),
            duration: Duration(seconds: 2),
          ),
        );
      }
    });

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(32)),
      child: Container(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TweenAnimationBuilder(
              tween: Tween<double>(begin: 0, end: 1),
              duration: const Duration(milliseconds: 500),
              builder: (context, value, child) {
                return Transform.scale(
                  scale: value,
                  child: Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      color: const Color(0xFF10B981).withOpacity(0.1),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.check_rounded,
                      color: Color(0xFF10B981),
                      size: 48,
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 24),
            const Text(
              'Registration Complete!',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1E293B),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Welcome to the community',
              style: TextStyle(
                color: Colors.grey.shade600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}