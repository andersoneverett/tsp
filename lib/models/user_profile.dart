import 'package:cloud_firestore/cloud_firestore.dart';

class UserProfile {
  static const List<String> serviceTracks = [
    'High School Service-Learning',
    'Bridge / Gap Year',
    'Paid Service Year / AmeriCorps',
    'Independent Community Project',
  ];

  final String id;
  final String firstName;
  final String lastName;
  final String email;
  final String? pronouns;
  final int? age;
  final String serviceTrack;
  final String targetTransitionYear;
  final String careerCollegeGoals;
  final bool mfaEnabled;
  final bool offlinePersistenceEnabled;
  final bool demographicCompleted;
  final String? demographicSummary;

  const UserProfile({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.email,
    this.pronouns,
    this.age,
    this.serviceTrack = 'High School Service-Learning',
    this.targetTransitionYear = '2027',
    this.careerCollegeGoals = '',
    this.mfaEnabled = false,
    this.offlinePersistenceEnabled = false,
    this.demographicCompleted = false,
    this.demographicSummary,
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
    int? age,
    String? serviceTrack,
    String? targetTransitionYear,
    String? careerCollegeGoals,
    bool? mfaEnabled,
    bool? offlinePersistenceEnabled,
    bool? demographicCompleted,
    String? demographicSummary,
  }) {
    return UserProfile(
      id: id ?? this.id,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      email: email ?? this.email,
      pronouns: pronouns ?? this.pronouns,
      age: age ?? this.age,
      serviceTrack: serviceTrack ?? this.serviceTrack,
      targetTransitionYear: targetTransitionYear ?? this.targetTransitionYear,
      careerCollegeGoals: careerCollegeGoals ?? this.careerCollegeGoals,
      mfaEnabled: mfaEnabled ?? this.mfaEnabled,
      offlinePersistenceEnabled:
          offlinePersistenceEnabled ?? this.offlinePersistenceEnabled,
      demographicCompleted: demographicCompleted ?? this.demographicCompleted,
      demographicSummary: demographicSummary ?? this.demographicSummary,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'firstName': firstName,
      'lastName': lastName,
      'email': email,
      'pronouns': pronouns,
      'age': age,
      'serviceTrack': serviceTrack,
      'targetTransitionYear': targetTransitionYear,
      'careerCollegeGoals': careerCollegeGoals,
      'mfaEnabled': mfaEnabled,
      'offlinePersistenceEnabled': offlinePersistenceEnabled,
      'demographicCompleted': demographicCompleted,
      'demographicSummary': demographicSummary,
    };
  }

  factory UserProfile.fromMap(String id, Map<String, dynamic> data) {
    final rawTrack = data['serviceTrack'] as String?;
    final resolvedTrack =
        serviceTracks.contains(rawTrack) ? rawTrack! : serviceTracks.first;

    return UserProfile(
      id: id,
      firstName: (data['firstName'] as String?) ?? '',
      lastName: (data['lastName'] as String?) ?? '',
      email: (data['email'] as String?) ?? '',
      pronouns: data['pronouns'] as String?,
      age: data['age'] is num ? (data['age'] as num).toInt() : null,
      serviceTrack: resolvedTrack,
      targetTransitionYear: (data['targetTransitionYear'] as String?) ?? '2027',
      careerCollegeGoals: (data['careerCollegeGoals'] as String?) ?? '',
      mfaEnabled: (data['mfaEnabled'] as bool?) ?? false,
      offlinePersistenceEnabled:
          (data['offlinePersistenceEnabled'] as bool?) ?? false,
      demographicCompleted: (data['demographicCompleted'] as bool?) ?? false,
      demographicSummary: data['demographicSummary'] as String?,
    );
  }

  factory UserProfile.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    return UserProfile.fromMap(doc.id, doc.data() ?? <String, dynamic>{});
  }
}
