import '../mock/mock_users.dart';
import '../models/app_user.dart';

class AuthException implements Exception {
  const AuthException(this.message);

  final String message;

  @override
  String toString() => message;
}

abstract interface class AuthRepository {
  Future<AppUser> login({required String identifier, required String password});
  Future<AppUser> register(RegisterRequest request);
}

class MockAuthRepository implements AuthRepository {
  MockAuthRepository._();

  static final MockAuthRepository instance = MockAuthRepository._();

  static const Duration _fakeDelay = Duration(milliseconds: 700);

  final List<MockAccount> _accounts = List<MockAccount>.of(mockAccounts);

  @override
  Future<AppUser> login({
    required String identifier,
    required String password,
  }) async {
    await Future<void>.delayed(_fakeDelay);
    final String id = identifier.trim().toLowerCase();

    for (final MockAccount account in _accounts) {
      final bool matches =
          account.user.email.toLowerCase() == id || account.user.phone == id;
      if (matches && account.password == password) return account.user;
    }
    throw const AuthException('Incorrect email/phone or password');
  }

  @override
  Future<AppUser> register(RegisterRequest request) async {
    await Future<void>.delayed(_fakeDelay);
    final String email = request.email.trim().toLowerCase();
    final String phone = request.phone.trim();

    final bool exists = _accounts.any(
      (MockAccount a) =>
          a.user.email.toLowerCase() == email || a.user.phone == phone,
    );
    if (exists) {
      throw const AuthException(
        'An account with this email or phone already exists',
      );
    }

    final AppUser user = AppUser(
      id: 'u${_accounts.length + 1}',
      fullName: request.fullName.trim(),
      email: email,
      phone: phone,
      role: request.role,
      isVerified: request.role == UserRole.customer ||
          request.hasLiveVerification,
      nationalId: request.nationalId,
    );
    _accounts.add(MockAccount(user: user, password: request.password));
    return user;
  }
}
