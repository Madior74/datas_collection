import 'package:datas_collection/features/auth/model/register.dart';
import 'package:flutter/material.dart';

class RegisterProvider extends ChangeNotifier {
  RegisterState _state = RegisterState();
  int _currentStep = 0;
  bool _isLoading = false;
  bool _termsAccepted = false;

  RegisterState get state => _state;
  int get currentStep => _currentStep;
  bool get isLoading => _isLoading;
  bool get termsAccepted => _termsAccepted;

  double get progressValue => (_currentStep + 1) / 4;

  void updatePersonalInfo({
    required String firstName,
    required String lastName,
    required String email,
    required String password,
  }) {
    _state = _state.copyWith(
      firstName: firstName,
      lastName: lastName,
      email: email,
      password: password,
    );
    notifyListeners();
  }

  void updateCluster(String cluster) {
    _state = _state.copyWith(cluster: cluster);
    notifyListeners();
  }

  void updateProfile(String profile) {
    _state = _state.copyWith(profile: profile);
    notifyListeners();
  }

  void setTermsAccepted(bool value) {
    _termsAccepted = value;
    notifyListeners();
  }

  void nextStep() {
    if (_currentStep < 3) {
      _currentStep++;
      notifyListeners();
    }
  }

  void previousStep() {
    if (_currentStep > 0) {
      _currentStep--;
      notifyListeners();
    }
  }

  void goToStep(int step) {
    if (step >= 0 && step <= 3) {
      _currentStep = step;
      notifyListeners();
    }
  }

  bool validateCurrentStep() {
    switch (_currentStep) {
      case 0:
        return _state.isPersonalInfoValid;
      case 1:
        return _state.isClusterValid;
      case 2:
        return _state.isProfileValid;
      case 3:
        return _termsAccepted;
      default:
        return false;
    }
  }

  Future<bool> submitRegistration() async {
    if (!_termsAccepted) return false;

    _isLoading = true;
    notifyListeners();

    // Simulate API call
    await Future.delayed(const Duration(seconds: 2));

    _isLoading = false;
    notifyListeners();
    return true;
  }

  void reset() {
    _state = RegisterState();
    _currentStep = 0;
    _isLoading = false;
    _termsAccepted = false;
    notifyListeners();
  }
}