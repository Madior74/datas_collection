class RegisterState {
  final String firstName;
  final String lastName;
  final String email;
  final String password;
  final String cluster;
  final String profile;

  RegisterState({
    this.firstName = '',
    this.lastName = '',
    this.email = '',
    this.password = '',
    this.cluster = '',
    this.profile = '',
  });

  RegisterState copyWith({
    String? firstName,
    String? lastName,
    String? email,
    String? password,
    String? cluster,
    String? profile,
  }) {
    return RegisterState(
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      email: email ?? this.email,
      password: password ?? this.password,
      cluster: cluster ?? this.cluster,
      profile: profile ?? this.profile,
    );
  }

  bool get isPersonalInfoValid {
    return firstName.isNotEmpty &&
        lastName.isNotEmpty &&
        email.isNotEmpty &&
        password.isNotEmpty;
  }

  bool get isClusterValid => cluster.isNotEmpty;
  bool get isProfileValid => profile.isNotEmpty;
  bool get isComplete => isPersonalInfoValid && isClusterValid && isProfileValid;
}