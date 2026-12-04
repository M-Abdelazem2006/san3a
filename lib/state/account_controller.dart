import 'package:flutter/material.dart';

import '../data/mock/mock_account_data.dart';
import '../data/models/account_models.dart';
import '../data/models/app_user.dart';

class LanguageOption {
  const LanguageOption(this.label, this.locale);

  final String label;
  final Locale locale;
}

/// Single source of truth for the account module (profile, saved providers,
/// saved addresses, settings).
class AccountController extends ChangeNotifier {
  AccountController._();

  static final AccountController instance = AccountController._();

  static const List<LanguageOption> languages = <LanguageOption>[
    LanguageOption('English', Locale('en')),
    LanguageOption('العربية', Locale('ar')),
  ];

  UserProfile _profile = MockAccountData.profile;
  final List<SavedProvider> _saved =
      List<SavedProvider>.of(MockAccountData.savedProviders);
  final List<SavedAddress> _addresses =
      List<SavedAddress>.of(MockAccountData.addresses);
  Locale _locale = const Locale('en');
  bool _pushEnabled = true;
  bool _bookingUpdates = true;

  UserProfile get profile => _profile;
  List<SavedProvider> get savedProviders => List<SavedProvider>.unmodifiable(_saved);
  List<SavedAddress> get addresses => List<SavedAddress>.unmodifiable(_addresses);
  Locale get locale => _locale;
  bool get pushEnabled => _pushEnabled;
  bool get bookingUpdates => _bookingUpdates;

  String get languageLabel => languages
      .firstWhere(
        (LanguageOption l) => l.locale.languageCode == _locale.languageCode,
        orElse: () => languages.first,
      )
      .label;

  void syncFromUser(AppUser user) {
    final List<String> parts = user.fullName.trim().split(RegExp(r'\s+'));
    final String first = parts.isNotEmpty ? parts.first : user.fullName;
    final String last = parts.length > 1 ? parts.sublist(1).join(' ') : '';
    _profile = UserProfile(
      firstName: first,
      lastName: last,
      phone: user.phone,
      email: user.email,
      role: user.role == UserRole.provider ? 'Verified Service Provider' : 'Customer',
    );
    notifyListeners();
  }

  void updateProfile(UserProfile profile) {
    _profile = profile;
    notifyListeners();
  }

  bool isSaved(String providerId) =>
      _saved.any((SavedProvider p) => p.id == providerId);

  void saveProvider(SavedProvider provider) {
    if (isSaved(provider.id)) return;
    _saved.add(provider);
    notifyListeners();
  }

  void unsaveProvider(String providerId) {
    _saved.removeWhere((SavedProvider p) => p.id == providerId);
    notifyListeners();
  }

  void toggleSaved(SavedProvider provider) {
    if (isSaved(provider.id)) {
      unsaveProvider(provider.id);
    } else {
      saveProvider(provider);
    }
  }

  void addAddress(SavedAddress address) {
    _addresses.add(address);
    notifyListeners();
  }

  void removeAddress(String id) {
    _addresses.removeWhere((SavedAddress a) => a.id == id);
    notifyListeners();
  }

  void setLocale(Locale locale) {
    _locale = locale;
    notifyListeners();
  }

  void setPushEnabled(bool value) {
    _pushEnabled = value;
    notifyListeners();
  }

  void setBookingUpdates(bool value) {
    _bookingUpdates = value;
    notifyListeners();
  }
}
