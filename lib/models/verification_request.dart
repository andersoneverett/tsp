import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';

import 'model_helpers.dart';

/// Magic-link adult verification record stored at `verifications/{tokenId}`.
class VerificationRequest {
  static const String roleSteward = 'steward';
  static const String roleAdvisor = 'advisor';

  static const String statusPending = 'pending';
  static const String statusVerified = 'verified';

  static const String _tokenAlphabet =
      'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789';

  final String id; // 32-character cryptographically random tokenId
  final String userId;
  final String projectId;
  final String verifierRoleType; // 'steward' | 'advisor'
  final String verifierName;
  final String verifierTitle;
  final String verifierOrg;
  final String verifierEmail;
  final String status; // 'pending' | 'verified'

  // Frozen project snapshot captured when the token is created
  final String studentName;
  final String serviceTrack;
  final String projectTitle;
  final String partnerOrg;
  final String dateRange;
  final double snapshotTotalHours;
  final Map<String, double> hoursByCategory;
  final List<String> completedStages;
  final int mappedAssetCount;
  final String handoffPlanSummary;
  final List<String> evidenceHighlights;

  // Adult sign-off fields
  final String signedName;
  final String endorsementNote;
  final DateTime? verifiedAt;
  final DateTime createdAt;
  final DateTime expiresAt;

  const VerificationRequest({
    required this.id,
    required this.userId,
    required this.projectId,
    required this.verifierRoleType,
    required this.verifierName,
    this.verifierTitle = '',
    this.verifierOrg = '',
    this.verifierEmail = '',
    this.status = statusPending,
    required this.studentName,
    this.serviceTrack = '',
    required this.projectTitle,
    this.partnerOrg = '',
    this.dateRange = '',
    required this.snapshotTotalHours,
    this.hoursByCategory = const {},
    this.completedStages = const [],
    this.mappedAssetCount = 0,
    this.handoffPlanSummary = '',
    this.evidenceHighlights = const [],
    this.signedName = '',
    this.endorsementNote = '',
    this.verifiedAt,
    required this.createdAt,
    required this.expiresAt,
  });

  /// Generates a cryptographically random 32-character alphanumeric token.
  static String generateToken() {
    final rng = Random.secure();
    return List<String>.generate(
      32,
      (_) => _tokenAlphabet[rng.nextInt(_tokenAlphabet.length)],
    ).join();
  }

  bool get isPending => status == statusPending;
  bool get isVerified => status == statusVerified;
  bool get isExpired => DateTime.now().isAfter(expiresAt);

  String get shortId =>
      id.length >= 8 ? id.substring(0, 8).toUpperCase() : id.toUpperCase();

  String get verifyUrl => 'https://app.teenserviceproject.org/verify/$id';

  String get verifierRoleLabel => verifierRoleType == roleSteward
      ? 'Community Steward'
      : 'Guidance Counselor / Advisor';

  bool isModifiedSinceVerification(double currentLoggedHours) {
    return isVerified &&
        (currentLoggedHours - snapshotTotalHours).abs() > 0.01;
  }

  String buildShareMessage() {
    final greeting = verifierName.trim().isNotEmpty
        ? 'Hi ${verifierName.trim()},'
        : 'Hello,';
    return '$greeting\n\n'
        'I logged ${snapshotTotalHours.toStringAsFixed(1)} hours on my Teen Service Project ("$projectTitle") '
        'and listed you as my $verifierRoleLabel. Could you review and sign off on this summary using the secure link below? No account or login is needed:\n\n'
        '$verifyUrl\n\n'
        'Thank you,\n$studentName';
  }

  String buildMailtoUrl() {
    final subject = Uri.encodeComponent(
      'Service-Learning Verification Request: $studentName — $projectTitle',
    );
    final body = Uri.encodeComponent(buildShareMessage());
    final recipient = Uri.encodeComponent(verifierEmail.trim());
    return 'mailto:$recipient?subject=$subject&body=$body';
  }

  VerificationRequest copyWith({
    String? id,
    String? userId,
    String? projectId,
    String? verifierRoleType,
    String? verifierName,
    String? verifierTitle,
    String? verifierOrg,
    String? verifierEmail,
    String? status,
    String? studentName,
    String? serviceTrack,
    String? projectTitle,
    String? partnerOrg,
    String? dateRange,
    double? snapshotTotalHours,
    Map<String, double>? hoursByCategory,
    List<String>? completedStages,
    int? mappedAssetCount,
    String? handoffPlanSummary,
    List<String>? evidenceHighlights,
    String? signedName,
    String? endorsementNote,
    DateTime? verifiedAt,
    DateTime? createdAt,
    DateTime? expiresAt,
  }) {
    return VerificationRequest(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      projectId: projectId ?? this.projectId,
      verifierRoleType: verifierRoleType ?? this.verifierRoleType,
      verifierName: verifierName ?? this.verifierName,
      verifierTitle: verifierTitle ?? this.verifierTitle,
      verifierOrg: verifierOrg ?? this.verifierOrg,
      verifierEmail: verifierEmail ?? this.verifierEmail,
      status: status ?? this.status,
      studentName: studentName ?? this.studentName,
      serviceTrack: serviceTrack ?? this.serviceTrack,
      projectTitle: projectTitle ?? this.projectTitle,
      partnerOrg: partnerOrg ?? this.partnerOrg,
      dateRange: dateRange ?? this.dateRange,
      snapshotTotalHours: snapshotTotalHours ?? this.snapshotTotalHours,
      hoursByCategory: hoursByCategory ?? this.hoursByCategory,
      completedStages: completedStages ?? this.completedStages,
      mappedAssetCount: mappedAssetCount ?? this.mappedAssetCount,
      handoffPlanSummary: handoffPlanSummary ?? this.handoffPlanSummary,
      evidenceHighlights: evidenceHighlights ?? this.evidenceHighlights,
      signedName: signedName ?? this.signedName,
      endorsementNote: endorsementNote ?? this.endorsementNote,
      verifiedAt: verifiedAt ?? this.verifiedAt,
      createdAt: createdAt ?? this.createdAt,
      expiresAt: expiresAt ?? this.expiresAt,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'id': id,
      'userId': userId,
      'projectId': projectId,
      'verifierRoleType': verifierRoleType,
      'verifierName': verifierName,
      'verifierTitle': verifierTitle,
      'verifierOrg': verifierOrg,
      'verifierEmail': verifierEmail,
      'status': status,
      'studentName': studentName,
      'serviceTrack': serviceTrack,
      'projectTitle': projectTitle,
      'partnerOrg': partnerOrg,
      'dateRange': dateRange,
      'snapshotTotalHours': snapshotTotalHours,
      'hoursByCategory': hoursByCategory,
      'completedStages': completedStages,
      'mappedAssetCount': mappedAssetCount,
      'handoffPlanSummary': handoffPlanSummary,
      'evidenceHighlights': evidenceHighlights,
      'signedName': signedName,
      'endorsementNote': endorsementNote,
      'verifiedAt': verifiedAt != null ? toFirestoreTimestamp(verifiedAt!) : null,
      'createdAt': toFirestoreTimestamp(createdAt),
      'expiresAt': toFirestoreTimestamp(expiresAt),
    };
  }

  /// Strict 4-field payload permitted by `firestore.rules` for unauthenticated
  /// single-use sign-off updates.
  static Map<String, dynamic> toAdultSignOffUpdate({
    required String signedName,
    required String endorsementNote,
    required DateTime verifiedAt,
  }) {
    return {
      'status': statusVerified,
      'signedName': signedName.trim(),
      'endorsementNote': endorsementNote.trim(),
      'verifiedAt': toFirestoreTimestamp(verifiedAt),
    };
  }

  factory VerificationRequest.fromMap(String id, Map<String, dynamic> data) {
    final rawHoursMap = data['hoursByCategory'] as Map<String, dynamic>?;
    final parsedHours = <String, double>{};
    if (rawHoursMap != null) {
      rawHoursMap.forEach((key, value) {
        parsedHours[key] = toDoubleValue(value);
      });
    }

    return VerificationRequest(
      id: (data['id'] as String?) ?? id,
      userId: (data['userId'] as String?) ?? '',
      projectId: (data['projectId'] as String?) ?? '',
      verifierRoleType: (data['verifierRoleType'] as String?) ?? roleSteward,
      verifierName: (data['verifierName'] as String?) ?? '',
      verifierTitle: (data['verifierTitle'] as String?) ?? '',
      verifierOrg: (data['verifierOrg'] as String?) ?? '',
      verifierEmail: (data['verifierEmail'] as String?) ?? '',
      status: (data['status'] as String?) ?? statusPending,
      studentName: (data['studentName'] as String?) ?? '',
      serviceTrack: (data['serviceTrack'] as String?) ?? '',
      projectTitle: (data['projectTitle'] as String?) ?? '',
      partnerOrg: (data['partnerOrg'] as String?) ?? '',
      dateRange: (data['dateRange'] as String?) ?? '',
      snapshotTotalHours: toDoubleValue(data['snapshotTotalHours']),
      hoursByCategory: parsedHours,
      completedStages: (data['completedStages'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          const [],
      mappedAssetCount: toIntValue(data['mappedAssetCount']),
      handoffPlanSummary: (data['handoffPlanSummary'] as String?) ?? '',
      evidenceHighlights: (data['evidenceHighlights'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          const [],
      signedName: (data['signedName'] as String?) ?? '',
      endorsementNote: (data['endorsementNote'] as String?) ?? '',
      verifiedAt: data['verifiedAt'] != null
          ? parseFirestoreDate(data['verifiedAt'])
          : null,
      createdAt: parseFirestoreDate(data['createdAt']),
      expiresAt: parseFirestoreDate(
        data['expiresAt'],
        fallback: DateTime.now().add(const Duration(days: 30)),
      ),
    );
  }

  factory VerificationRequest.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    return VerificationRequest.fromMap(
      doc.id,
      doc.data() ?? <String, dynamic>{},
    );
  }
}
