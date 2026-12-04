import 'package:flutter/foundation.dart';

/// Mirrors the `users` table (customer / provider summary).
@immutable
class UserProfile {
  const UserProfile({
    required this.firstName,
    required this.lastName,
    required this.phone,
    required this.email,
    this.role = 'Customer',
  });

  final String firstName;
  final String lastName;
  final String phone;
  final String email;
  final String role;

  String get fullName => '$firstName $lastName'.trim();

  String get initials {
    final String first = firstName.trim();
    final String last = lastName.trim();
    final String a = first.isEmpty ? '' : first[0];
    final String b = last.isEmpty ? '' : last[0];
    final String result = '$a$b'.toUpperCase();
    return result.isEmpty ? '?' : result;
  }

  UserProfile copyWith({
    String? firstName,
    String? lastName,
    String? phone,
    String? email,
    String? role,
  }) {
    return UserProfile(
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      role: role ?? this.role,
    );
  }
}

/// Mirrors `favorite_providers` joined with `service_providers`.
@immutable
class SavedProvider {
  const SavedProvider({
    required this.id,
    required this.name,
    required this.specialty,
    required this.area,
    required this.rating,
    required this.completedJobs,
    this.isAvailable = true,
  });

  final String id;
  final String name;
  final String specialty;
  final String area;
  final double rating;
  final int completedJobs;
  final bool isAvailable;
}

/// Mirrors the `addresses` table.
@immutable
class SavedAddress {
  const SavedAddress({
    required this.id,
    required this.label,
    required this.addressLine,
    required this.area,
    required this.city,
  });

  final String id;
  final String label;
  final String addressLine;
  final String area;
  final String city;
}
