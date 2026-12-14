/// Carries registration form state across Steps 1 -> 2 -> 3.
class RegistrationDraft {
  const RegistrationDraft({
    required this.fullName,
    required this.phone,
    required this.password,
    this.email,
    this.verificationId,
  });

  final String fullName;
  final String phone;
  final String password;
  final String? email;
  final String? verificationId;

  RegistrationDraft copyWith({String? verificationId}) {
    return RegistrationDraft(
      fullName: fullName,
      phone: phone,
      password: password,
      email: email,
      verificationId: verificationId ?? this.verificationId,
    );
  }
}
