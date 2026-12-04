/// The two roles that can register in SAN3A.
enum UserRole { customer, provider }

class AppUser {
  const AppUser({
    required this.id,
    required this.fullName,
    required this.email,
    required this.phone,
    required this.role,
    this.isVerified = true,
    this.nationalId,
  });

  final String id;
  final String fullName;
  final String email;
  final String phone;
  final UserRole role;
  final bool isVerified;
  final String? nationalId;
}

/// Data collected by the Register form (including provider live ID verification).
class RegisterRequest {
  const RegisterRequest({
    required this.fullName,
    required this.email,
    required this.phone,
    required this.password,
    required this.role,
    this.nationalId,
    this.hasLiveVerification = false,
  });

  final String fullName;
  final String email;
  final String phone;
  final String password;
  final UserRole role;
  final String? nationalId;
  final bool hasLiveVerification;
}
