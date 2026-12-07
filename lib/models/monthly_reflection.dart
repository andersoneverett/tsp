import 'package:cloud_firestore/cloud_firestore.dart';

import 'model_helpers.dart';

class ObjectiveReflectionEntry {
  final String objectiveId;
  final String objectiveTitle;
  final String metricLabel;
  final int targetValue;
  final int priorCumulative;
  final int achievedThisPeriod;
  final String recentActivities;
  final String plannedNextSteps;
  final String learningNeeds;

  const ObjectiveReflectionEntry({
    required this.objectiveId,
    required this.objectiveTitle,
    required this.metricLabel,
    required this.targetValue,
    required this.priorCumulative,
    required this.achievedThisPeriod,
    required this.recentActivities,
    required this.plannedNextSteps,
    required this.learningNeeds,
  });

  int get totalCumulative => priorCumulative + achievedThisPeriod;

  ObjectiveReflectionEntry copyWith({
    String? objectiveId,
    String? objectiveTitle,
    String? metricLabel,
    int? targetValue,
    int? priorCumulative,
    int? achievedThisPeriod,
    String? recentActivities,
    String? plannedNextSteps,
    String? learningNeeds,
  }) {
    return ObjectiveReflectionEntry(
      objectiveId: objectiveId ?? this.objectiveId,
      objectiveTitle: objectiveTitle ?? this.objectiveTitle,
      metricLabel: metricLabel ?? this.metricLabel,
      targetValue: targetValue ?? this.targetValue,
      priorCumulative: priorCumulative ?? this.priorCumulative,
      achievedThisPeriod: achievedThisPeriod ?? this.achievedThisPeriod,
      recentActivities: recentActivities ?? this.recentActivities,
      plannedNextSteps: plannedNextSteps ?? this.plannedNextSteps,
      learningNeeds: learningNeeds ?? this.learningNeeds,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'objectiveId': objectiveId,
      'objectiveTitle': objectiveTitle,
      'metricLabel': metricLabel,
      'targetValue': targetValue,
      'priorCumulative': priorCumulative,
      'achievedThisPeriod': achievedThisPeriod,
      'recentActivities': recentActivities,
      'plannedNextSteps': plannedNextSteps,
      'learningNeeds': learningNeeds,
    };
  }

  factory ObjectiveReflectionEntry.fromMap(Map<String, dynamic> map) {
    return ObjectiveReflectionEntry(
      objectiveId: (map['objectiveId'] as String?) ?? '',
      objectiveTitle: (map['objectiveTitle'] as String?) ?? '',
      metricLabel: (map['metricLabel'] as String?) ?? '',
      targetValue: toIntValue(map['targetValue']),
      priorCumulative: toIntValue(map['priorCumulative']),
      achievedThisPeriod: toIntValue(map['achievedThisPeriod']),
      recentActivities: (map['recentActivities'] as String?) ?? '',
      plannedNextSteps: (map['plannedNextSteps'] as String?) ?? '',
      learningNeeds: (map['learningNeeds'] as String?) ?? '',
    );
  }
}

class ActionCommitmentItem {
  final String id;
  final String title;
  final String objectiveId;
  final String status; // 'in_progress' | 'completed' | 'blocked'
  final String targetWindow;

  const ActionCommitmentItem({
    required this.id,
    required this.title,
    required this.objectiveId,
    required this.status,
    required this.targetWindow,
  });

  ActionCommitmentItem copyWith({
    String? id,
    String? title,
    String? objectiveId,
    String? status,
    String? targetWindow,
  }) {
    return ActionCommitmentItem(
      id: id ?? this.id,
      title: title ?? this.title,
      objectiveId: objectiveId ?? this.objectiveId,
      status: status ?? this.status,
      targetWindow: targetWindow ?? this.targetWindow,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'objectiveId': objectiveId,
      'status': status,
      'targetWindow': targetWindow,
    };
  }

  factory ActionCommitmentItem.fromMap(Map<String, dynamic> map) {
    return ActionCommitmentItem(
      id: (map['id'] as String?) ?? '',
      title: (map['title'] as String?) ?? '',
      objectiveId: (map['objectiveId'] as String?) ?? '',
      status: (map['status'] as String?) ?? 'in_progress',
      targetWindow: (map['targetWindow'] as String?) ?? '',
    );
  }
}

class SnapshotAttachment {
  final String id;
  final String fileName;
  final String downloadUrl;
  final String contentType;
  final int sizeBytes;
  final DateTime uploadedAt;

  const SnapshotAttachment({
    required this.id,
    required this.fileName,
    required this.downloadUrl,
    required this.contentType,
    required this.sizeBytes,
    required this.uploadedAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'fileName': fileName,
      'downloadUrl': downloadUrl,
      'contentType': contentType,
      'sizeBytes': sizeBytes,
      'uploadedAt': toFirestoreTimestamp(uploadedAt),
    };
  }

  factory SnapshotAttachment.fromMap(Map<String, dynamic> map) {
    return SnapshotAttachment(
      id: (map['id'] as String?) ?? '',
      fileName: (map['fileName'] as String?) ?? '',
      downloadUrl: (map['downloadUrl'] as String?) ?? '',
      contentType: (map['contentType'] as String?) ?? 'image/jpeg',
      sizeBytes: toIntValue(map['sizeBytes']),
      uploadedAt: parseFirestoreDate(map['uploadedAt']),
    );
  }
}

class FuturePathwaysData {
  final String goal; // 'employment' | 'education' | 'both' | 'exploring'
  final bool fafsaCompleted;
  final bool scholarshipApplied;
  final int collegeAppsCount;
  final bool accepted;
  final bool financialAidDocsSubmitted;
  final bool registrationCompleted;
  final String targetInstitutionOrEmployer;
  final int networkingEventsCount;

  const FuturePathwaysData({
    this.goal = 'exploring',
    this.fafsaCompleted = false,
    this.scholarshipApplied = false,
    this.collegeAppsCount = 0,
    this.accepted = false,
    this.financialAidDocsSubmitted = false,
    this.registrationCompleted = false,
    this.targetInstitutionOrEmployer = '',
    this.networkingEventsCount = 0,
  });

  int get completedChecklistCount {
    var count = 0;
    if (fafsaCompleted) count++;
    if (scholarshipApplied) count++;
    if (accepted) count++;
    if (financialAidDocsSubmitted) count++;
    if (registrationCompleted) count++;
    return count;
  }

  FuturePathwaysData copyWith({
    String? goal,
    bool? fafsaCompleted,
    bool? scholarshipApplied,
    int? collegeAppsCount,
    bool? accepted,
    bool? financialAidDocsSubmitted,
    bool? registrationCompleted,
    String? targetInstitutionOrEmployer,
    int? networkingEventsCount,
  }) {
    return FuturePathwaysData(
      goal: goal ?? this.goal,
      fafsaCompleted: fafsaCompleted ?? this.fafsaCompleted,
      scholarshipApplied: scholarshipApplied ?? this.scholarshipApplied,
      collegeAppsCount: collegeAppsCount ?? this.collegeAppsCount,
      accepted: accepted ?? this.accepted,
      financialAidDocsSubmitted:
          financialAidDocsSubmitted ?? this.financialAidDocsSubmitted,
      registrationCompleted:
          registrationCompleted ?? this.registrationCompleted,
      targetInstitutionOrEmployer:
          targetInstitutionOrEmployer ?? this.targetInstitutionOrEmployer,
      networkingEventsCount:
          networkingEventsCount ?? this.networkingEventsCount,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'goal': goal,
      'fafsaCompleted': fafsaCompleted,
      'scholarshipApplied': scholarshipApplied,
      'collegeAppsCount': collegeAppsCount,
      'accepted': accepted,
      'financialAidDocsSubmitted': financialAidDocsSubmitted,
      'registrationCompleted': registrationCompleted,
      'targetInstitutionOrEmployer': targetInstitutionOrEmployer,
      'networkingEventsCount': networkingEventsCount,
    };
  }

  factory FuturePathwaysData.fromMap(Map<String, dynamic> map) {
    return FuturePathwaysData(
      goal: (map['goal'] as String?) ?? 'exploring',
      fafsaCompleted: (map['fafsaCompleted'] as bool?) ?? false,
      scholarshipApplied: (map['scholarshipApplied'] as bool?) ?? false,
      collegeAppsCount: toIntValue(map['collegeAppsCount']),
      accepted: (map['accepted'] as bool?) ?? false,
      financialAidDocsSubmitted:
          (map['financialAidDocsSubmitted'] as bool?) ?? false,
      registrationCompleted: (map['registrationCompleted'] as bool?) ?? false,
      targetInstitutionOrEmployer:
          (map['targetInstitutionOrEmployer'] as String?) ?? '',
      networkingEventsCount: toIntValue(map['networkingEventsCount']),
    );
  }
}

class MonthlyReflection {
  final String id;
  final String placementId;
  final String memberId;
  final String memberName;
  final String supervisorId;
  final String periodLabel; // e.g., "March 2026"
  final String status; // 'draft' | 'submitted' | 'approved'
  final List<ObjectiveReflectionEntry> objectiveReflections;
  final List<ActionCommitmentItem> actionCommitments;
  final String volunteerEngagement;
  final int communityMembersMobilized;
  final String partnershipsAndConnections;
  final String snapshotsOfSuccess;
  final List<SnapshotAttachment> snapshotAttachments;
  final FuturePathwaysData pathways;
  final String finalComments;
  final String? supervisorFeedback;
  final DateTime? submittedAt;
  final DateTime? approvedAt;

  const MonthlyReflection({
    required this.id,
    required this.placementId,
    required this.memberId,
    required this.memberName,
    required this.supervisorId,
    required this.periodLabel,
    required this.status,
    required this.objectiveReflections,
    required this.actionCommitments,
    required this.volunteerEngagement,
    this.communityMembersMobilized = 0,
    required this.partnershipsAndConnections,
    required this.snapshotsOfSuccess,
    this.snapshotAttachments = const [],
    required this.pathways,
    required this.finalComments,
    this.supervisorFeedback,
    this.submittedAt,
    this.approvedAt,
  });

  double get completionRatio {
    var score = 0;
    const total = 6;
    if (objectiveReflections.any((e) => e.recentActivities.trim().isNotEmpty)) {
      score++;
    }
    if (actionCommitments.isNotEmpty) score++;
    if (volunteerEngagement.trim().isNotEmpty ||
        partnershipsAndConnections.trim().isNotEmpty) {
      score++;
    }
    if (snapshotsOfSuccess.trim().isNotEmpty) score++;
    if (pathways.targetInstitutionOrEmployer.trim().isNotEmpty ||
        pathways.completedChecklistCount > 0) {
      score++;
    }
    if (finalComments.trim().isNotEmpty || status != 'draft') score++;
    return score / total;
  }

  MonthlyReflection copyWith({
    String? id,
    String? placementId,
    String? memberId,
    String? memberName,
    String? supervisorId,
    String? periodLabel,
    String? status,
    List<ObjectiveReflectionEntry>? objectiveReflections,
    List<ActionCommitmentItem>? actionCommitments,
    String? volunteerEngagement,
    int? communityMembersMobilized,
    String? partnershipsAndConnections,
    String? snapshotsOfSuccess,
    List<SnapshotAttachment>? snapshotAttachments,
    FuturePathwaysData? pathways,
    String? finalComments,
    String? supervisorFeedback,
    DateTime? submittedAt,
    DateTime? approvedAt,
  }) {
    return MonthlyReflection(
      id: id ?? this.id,
      placementId: placementId ?? this.placementId,
      memberId: memberId ?? this.memberId,
      memberName: memberName ?? this.memberName,
      supervisorId: supervisorId ?? this.supervisorId,
      periodLabel: periodLabel ?? this.periodLabel,
      status: status ?? this.status,
      objectiveReflections: objectiveReflections ?? this.objectiveReflections,
      actionCommitments: actionCommitments ?? this.actionCommitments,
      volunteerEngagement: volunteerEngagement ?? this.volunteerEngagement,
      communityMembersMobilized:
          communityMembersMobilized ?? this.communityMembersMobilized,
      partnershipsAndConnections:
          partnershipsAndConnections ?? this.partnershipsAndConnections,
      snapshotsOfSuccess: snapshotsOfSuccess ?? this.snapshotsOfSuccess,
      snapshotAttachments: snapshotAttachments ?? this.snapshotAttachments,
      pathways: pathways ?? this.pathways,
      finalComments: finalComments ?? this.finalComments,
      supervisorFeedback: supervisorFeedback ?? this.supervisorFeedback,
      submittedAt: submittedAt ?? this.submittedAt,
      approvedAt: approvedAt ?? this.approvedAt,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'placementId': placementId,
      'memberId': memberId,
      'memberName': memberName,
      'supervisorId': supervisorId,
      'periodLabel': periodLabel,
      'status': status,
      'objectiveReflections':
          objectiveReflections.map((e) => e.toMap()).toList(),
      'actionCommitments': actionCommitments.map((e) => e.toMap()).toList(),
      'volunteerEngagement': volunteerEngagement,
      'communityMembersMobilized': communityMembersMobilized,
      'partnershipsAndConnections': partnershipsAndConnections,
      'snapshotsOfSuccess': snapshotsOfSuccess,
      'snapshotAttachments':
          snapshotAttachments.map((e) => e.toMap()).toList(),
      'pathways': pathways.toMap(),
      'finalComments': finalComments,
      'supervisorFeedback': supervisorFeedback,
      'submittedAt':
          submittedAt != null ? toFirestoreTimestamp(submittedAt!) : null,
      'approvedAt':
          approvedAt != null ? toFirestoreTimestamp(approvedAt!) : null,
    };
  }

  factory MonthlyReflection.fromMap(String id, Map<String, dynamic> data) {
    final rawObj = data['objectiveReflections'] as List<dynamic>? ?? const [];
    final rawCommitments =
        data['actionCommitments'] as List<dynamic>? ?? const [];
    final rawAttachments =
        data['snapshotAttachments'] as List<dynamic>? ?? const [];
    final rawPathways =
        data['pathways'] as Map<String, dynamic>? ?? const <String, dynamic>{};

    return MonthlyReflection(
      id: id,
      placementId: (data['placementId'] as String?) ?? '',
      memberId: (data['memberId'] as String?) ?? '',
      memberName: (data['memberName'] as String?) ?? '',
      supervisorId: (data['supervisorId'] as String?) ?? '',
      periodLabel: (data['periodLabel'] as String?) ?? '',
      status: (data['status'] as String?) ?? 'draft',
      objectiveReflections: rawObj
          .whereType<Map<String, dynamic>>()
          .map(ObjectiveReflectionEntry.fromMap)
          .toList(),
      actionCommitments: rawCommitments
          .whereType<Map<String, dynamic>>()
          .map(ActionCommitmentItem.fromMap)
          .toList(),
      volunteerEngagement: (data['volunteerEngagement'] as String?) ?? '',
      communityMembersMobilized: toIntValue(data['communityMembersMobilized']),
      partnershipsAndConnections:
          (data['partnershipsAndConnections'] as String?) ?? '',
      snapshotsOfSuccess: (data['snapshotsOfSuccess'] as String?) ?? '',
      snapshotAttachments: rawAttachments
          .whereType<Map<String, dynamic>>()
          .map(SnapshotAttachment.fromMap)
          .toList(),
      pathways: FuturePathwaysData.fromMap(rawPathways),
      finalComments: (data['finalComments'] as String?) ?? '',
      supervisorFeedback: data['supervisorFeedback'] as String?,
      submittedAt: data['submittedAt'] != null
          ? parseFirestoreDate(data['submittedAt'])
          : null,
      approvedAt: data['approvedAt'] != null
          ? parseFirestoreDate(data['approvedAt'])
          : null,
    );
  }

  factory MonthlyReflection.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    return MonthlyReflection.fromMap(doc.id, doc.data() ?? <String, dynamic>{});
  }
}
