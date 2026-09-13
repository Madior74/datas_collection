import 'package:datas_collection/features/authentication/provider/register_provider.dart';
import 'package:datas_collection/features/dashboard/dashboard_screen.dart';
import 'package:datas_collection/core/shared/theme/colors.dart';
import 'package:datas_collection/features/user/provider/user_provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../widgets/personal_info_step.dart';
import '../widgets/cluster_screen.dart';
import '../widgets/profile_step.dart';
import '../widgets/summary_step.dart';

class RegisterScreen extends StatefulWidget {
  final String? initialPrenom;
  final String? initialNom;
  final String? initialEmail;
  final int startAtStep;
  final String? existingUid;
  const RegisterScreen({super.key, this.initialPrenom, this.initialNom, this.initialEmail,  this.startAtStep=0,this.existingUid});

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
    _pageController = PageController(initialPage: widget.startAtStep);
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
    if (!mounted) return;

    if (success) {
      await context.read<UserProvider>().loadUserData(); // ← AJOUT
      if (!mounted) return;
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const DashboardScreen()),
        (route) => false,
      );
      return;
    }


    if (provider.errorMessage != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: Colors.red,
          content: Text(
            provider.errorMessage!,
            style: const TextStyle(color: Colors.white),
          ),
        ),
      );
    }
  }



  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => RegisterProvider(
        initialPrenom: widget.initialPrenom,
        initialNom: widget.initialNom,
        initialEmail: widget.initialEmail,
        startAtStep: widget.startAtStep,
        existingUid: widget.existingUid,
        
      ),
      child: Scaffold(
        appBar: AppBar(
          title:  Text(widget.startAtStep==0?'Inscription':'Finalisation du profil'),
          backgroundColor: primaryColor,
          foregroundColor: Colors.white,
        ),
        body: SafeArea(
          child: Consumer<RegisterProvider>(
            builder: (context, provider, child) {
              void goNext() {
                provider.nextStep();
                _pageController.animateToPage(
                  provider.currentStep,
                  duration: const Duration(milliseconds: 400),
                  curve: Curves.easeInOutCubic,
                );
              }

              void goBack() {
                provider.previousStep();
                _pageController.animateToPage(
                  provider.currentStep,
                  duration: const Duration(milliseconds: 400),
                  curve: Curves.easeInOutCubic,
                );
              }

              return Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 12,
                    ),
                    child: LinearProgressIndicator(
                      value: provider.progressValue,
                      backgroundColor: Colors.grey.shade200,
                      color: primaryColor,
                    ),
                  ),
                  Expanded(
                    child: PageView(
                      controller: _pageController,
                      physics: const NeverScrollableScrollPhysics(),
                      children: [
                        PersonalInfoStep(
                          firstName: provider.state.prenom,
                          lastName: provider.state.nom,
                          email: provider.state.email,
                          password: provider.state.password,
                          onSaved:
                              ({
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
                          onNext: goNext,
                        ),
                        ClusterScreen(
                          firstName: provider.state.prenom,
                          lastName: provider.state.nom,
                          email: provider.state.email,
                          password: provider.state.password,
                          selectedCluster: provider.state.cluster ?? '',
                          onClusterSelected: provider.updateCluster,
                          onNext: goNext,
                          onBack: goBack,
                        ),
                        ProfileStep(
                          selectedProfile: provider.state.profil ?? '',
                          onProfileSelected: provider.updateProfile,
                          onNext: goNext,
                          onBack: goBack,
                        ),
                        SummaryStep(
                          state: provider.state,
                          termsAccepted: provider.termsAccepted,
                          isLoading: provider.isLoading,
                          onTermsChanged: (value) =>
                              provider.setTermsAccepted(value ?? false),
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
          SnackBar(
            content: const Text('Registration completed successfully!'),
            backgroundColor: successColor,
            duration: const Duration(seconds: 2),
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
                      color: successColor.withOpacity(0.1),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.check_rounded,
                      color: successColor,
                      size: 48,
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 24),
            Text(
              'Registration Complete!',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: textPrimaryColor,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Welcome to the community',
              style: TextStyle(color: textSecondaryColor),
            ),
          ],
        ),
      ),
    );
  }
}
