import 'package:cloud_firestore/cloud_firestore.dart';

enum UserRole { member, supervisor, admin }

extension UserRoleX on UserRole {
  String get storageKey {
    switch (this) {
      case UserRole.member:
        return 'member';
      case UserRole.supervisor:
        return 'supervisor';
      case UserRole.admin:
        return 'admin';
    }
  }

  String get displayLabel {
    switch (this) {
      case UserRole.member:
        return 'Member (16–24)';
      case UserRole.supervisor:
        return 'Supervisor';
      case UserRole.admin:
        return 'Admin';
    }
  }

  static UserRole fromString(String? value) {
    switch (value?.toLowerCase()) {
      case 'supervisor':
        return UserRole.supervisor;
      case 'admin':
        return UserRole.admin;
      case 'member':
      default:
        return UserRole.member;
    }
  }
}

class UserProfile {
  final String id;
  final String firstName;
  final String lastName;
  final String email;
  final String? pronouns;
  final UserRole role;
  final String? avatarUrl;
  final bool mfaEnabled;
  final bool demographicCompleted;
  final String? demographicSummary;
  final int? age;
  final String? phone;
  final String? cohort;

  const UserProfile({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.email,
    this.pronouns,
    required this.role,
    this.avatarUrl,
    this.mfaEnabled = false,
    this.demographicCompleted = false,
    this.demographicSummary,
    this.age,
    this.phone,
    this.cohort,
  });

  String get fullName => '$firstName $lastName'.trim();

  String get initials {
    final f = firstName.isNotEmpty ? firstName[0].toUpperCase() : '';
    final l = lastName.isNotEmpty ? lastName[0].toUpperCase() : '';
    final combined = '$f$l';
    return combined.isEmpty ? 'U' : combined;
  }

  UserProfile copyWith({
    String? id,
    String? firstName,
    String? lastName,
    String? email,
    String? pronouns,
    UserRole? role,
    String? avatarUrl,
    bool? mfaEnabled,
    bool? demographicCompleted,
    String? demographicSummary,
    int? age,
    String? phone,
    String? cohort,
  }) {
    return UserProfile(
      id: id ?? this.id,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      email: email ?? this.email,
      pronouns: pronouns ?? this.pronouns,
      role: role ?? this.role,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      mfaEnabled: mfaEnabled ?? this.mfaEnabled,
      demographicCompleted: demographicCompleted ?? this.demographicCompleted,
      demographicSummary: demographicSummary ?? this.demographicSummary,
      age: age ?? this.age,
      phone: phone ?? this.phone,
      cohort: cohort ?? this.cohort,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'firstName': firstName,
      'lastName': lastName,
      'email': email,
      'pronouns': pronouns,
      'role': role.storageKey,
      'avatarUrl': avatarUrl,
      'mfaEnabled': mfaEnabled,
      'demographicCompleted': demographicCompleted,
      'demographicSummary': demographicSummary,
      'age': age,
      'phone': phone,
      'cohort': cohort,
    };
  }

  factory UserProfile.fromMap(String id, Map<String, dynamic> data) {
    return UserProfile(
      id: id,
      firstName: (data['firstName'] as String?) ?? '',
      lastName: (data['lastName'] as String?) ?? '',
      email: (data['email'] as String?) ?? '',
      pronouns: data['pronouns'] as String?,
      role: UserRoleX.fromString(data['role'] as String?),
      avatarUrl: data['avatarUrl'] as String?,
      mfaEnabled: (data['mfaEnabled'] as bool?) ?? false,
      demographicCompleted: (data['demographicCompleted'] as bool?) ?? false,
      demographicSummary: data['demographicSummary'] as String?,
      age: data['age'] is num ? (data['age'] as num).toInt() : null,
      phone: data['phone'] as String?,
      cohort: data['cohort'] as String?,
    );
  }

  factory UserProfile.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    return UserProfile.fromMap(doc.id, doc.data() ?? <String, dynamic>{});
  }
}
