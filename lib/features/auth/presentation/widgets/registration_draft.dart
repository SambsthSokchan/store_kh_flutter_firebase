import '../../../../core/services/firebase/firestore_models.dart';

/// Carries registration form state across Steps 1 -> 2 -> 3.
class RegistrationDraft {
  const RegistrationDraft({
    required this.fullName,
    required this.phone,
    required this.password,
    this.role = UserRole.owner,
    this.storeCode,
    this.email,
    this.verificationId,
  });

  final String fullName;
  final String phone;
  final String password;
  final UserRole role;
  final String? storeCode;
  final String? email;
  final String? verificationId;

  bool get isOwner => role == UserRole.owner;

  RegistrationDraft copyWith({String? verificationId}) {
    return RegistrationDraft(
      fullName: fullName,
      phone: phone,
      password: password,
      role: role,
      storeCode: storeCode,
      email: email,
      verificationId: verificationId ?? this.verificationId,
    );
  }
}
