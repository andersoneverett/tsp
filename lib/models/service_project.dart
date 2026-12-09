import 'package:cloud_firestore/cloud_firestore.dart';

import 'concept_card.dart';
import 'model_helpers.dart';

class CommunityAsset {
  static const List<String> buckets = [
    'Individuals',
    'Associations',
    'Institutions',
    'Physical Spaces',
    'Local Economy',
  ];

  final String id;
  final String name;
  final String bucket;
  final String strengthNote;

  const CommunityAsset({
    required this.id,
    required this.name,
    required this.bucket,
    this.strengthNote = '',
  });

  CommunityAsset copyWith({
    String? id,
    String? name,
    String? bucket,
    String? strengthNote,
  }) {
    return CommunityAsset(
      id: id ?? this.id,
      name: name ?? this.name,
      bucket: bucket ?? this.bucket,
      strengthNote: strengthNote ?? this.strengthNote,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'bucket': bucket,
      'strengthNote': strengthNote,
    };
  }

  factory CommunityAsset.fromMap(Map<String, dynamic> map) {
    final rawBucket = (map['bucket'] as String?) ?? buckets.first;
    final resolvedBucket =
        buckets.contains(rawBucket) ? rawBucket : buckets.first;
    return CommunityAsset(
      id: (map['id'] as String?) ?? '',
      name: (map['name'] as String?) ?? '',
      bucket: resolvedBucket,
      strengthNote: (map['strengthNote'] as String?) ?? '',
    );
  }
}

class ProjectMilestone {
  final String id;
  final String title;
  final String metricLabel;
  final int targetCount;
  final int currentCount;

  const ProjectMilestone({
    required this.id,
    required this.title,
    required this.metricLabel,
    required this.targetCount,
    required this.currentCount,
  });

  double get progress {
    if (targetCount <= 0) return 0;
    return (currentCount / targetCount).clamp(0.0, 1.0);
  }

  ProjectMilestone copyWith({
    String? id,
    String? title,
    String? metricLabel,
    int? targetCount,
    int? currentCount,
  }) {
    return ProjectMilestone(
      id: id ?? this.id,
      title: title ?? this.title,
      metricLabel: metricLabel ?? this.metricLabel,
      targetCount: targetCount ?? this.targetCount,
      currentCount: currentCount ?? this.currentCount,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'metricLabel': metricLabel,
      'targetCount': targetCount,
      'currentCount': currentCount,
    };
  }

  factory ProjectMilestone.fromMap(Map<String, dynamic> map) {
    return ProjectMilestone(
      id: (map['id'] as String?) ?? '',
      title: (map['title'] as String?) ?? '',
      metricLabel: (map['metricLabel'] as String?) ?? 'Outputs',
      targetCount: toIntValue(map['targetCount'], fallback: 10),
      currentCount: toIntValue(map['currentCount']),
    );
  }
}

class ServiceProject {
  static const List<String> advisorRoles = [
    'Guidance Counselor',
    'IB CAS Coordinator',
    'NHS Advisor',
    'Civics Teacher',
    'Club Faculty Advisor',
  ];

  final String id;
  final String userId;
  final String title;
  final String communityNeed;
  final String partnerOrg;
  final String serviceTrack;
  final DateTime startDate;
  final DateTime endDate;
  final double targetHours;
  final String status; // 'active' | 'completed'
  final List<String> issueAreas;
  final List<ProjectMilestone> milestones;
  final List<CommunityAsset> mappedAssets;
  final Map<String, Map<String, String>> conceptResponses;

  // Community Steward & Sustainability Charter
  final String stewardName;
  final String stewardRole;
  final String stewardOrg;
  final String stewardEmail;
  final String handoffPlan;
  final bool handoffCompleted;

  // Educator / Guidance Counselor
  final String advisorName;
  final String advisorRole;
  final String advisorEmail;

  final DateTime updatedAt;

  const ServiceProject({
    required this.id,
    required this.userId,
    required this.title,
    required this.communityNeed,
    required this.partnerOrg,
    required this.serviceTrack,
    required this.startDate,
    required this.endDate,
    required this.targetHours,
    required this.status,
    required this.issueAreas,
    required this.milestones,
    this.mappedAssets = const [],
    this.conceptResponses = const {},
    this.stewardName = '',
    this.stewardRole = '',
    this.stewardOrg = '',
    this.stewardEmail = '',
    this.handoffPlan = '',
    this.handoffCompleted = false,
    this.advisorName = '',
    this.advisorRole = '',
    this.advisorEmail = '',
    required this.updatedAt,
  });

  double get milestoneProgress {
    if (milestones.isEmpty) return 0;
    final total = milestones.fold<double>(
      0,
      (acc, m) => acc + m.progress,
    );
    return (total / milestones.length).clamp(0.0, 1.0);
  }

  bool isConceptSaved(String conceptId) {
    final map = conceptResponses[conceptId];
    if (map == null) return false;
    return map.entries.any(
      (e) => e.key != 'quick_check_passed' && e.value.trim().isNotEmpty,
    );
  }

  bool isQuickCheckPassed(String conceptId) {
    return responsesForConcept(conceptId)['quick_check_passed'] == 'true';
  }

  int get savedConceptsCount {
    var count = 0;
    for (final c in ConceptCardCatalog.all) {
      if (isConceptSaved(c.id)) {
        count++;
      }
    }
    return count;
  }

  Map<String, String> responsesForConcept(String conceptId) {
    return conceptResponses[conceptId] ?? const {};
  }

  bool get isStage1Complete => isConceptSaved(ConceptCardCatalog.stage1Foundation);

  bool get isStage2Complete =>
      mappedAssets.length >= 5 && isConceptSaved(ConceptCardCatalog.stage2Assets);

  bool get isStage3Complete =>
      stewardName.trim().isNotEmpty &&
      handoffPlan.trim().isNotEmpty &&
      isConceptSaved(ConceptCardCatalog.stage3Charter);

  bool get isStage4Complete =>
      handoffCompleted && isConceptSaved(ConceptCardCatalog.stage4Sustain);

  int get currentStage {
    if (!isStage1Complete) return 1;
    if (!isStage2Complete) return 2;
    if (!isStage3Complete) return 3;
    return 4;
  }

  List<String> get completedStageLabels {
    return [
      if (isStage1Complete) 'Stage 1: Foundation',
      if (isStage2Complete) 'Stage 2: 5-Asset Map',
      if (isStage3Complete) 'Stage 3: Steward Charter',
      if (isStage4Complete) 'Stage 4: Sustain & Present',
    ];
  }

  ServiceProject copyWith({
    String? id,
    String? userId,
    String? title,
    String? communityNeed,
    String? partnerOrg,
    String? serviceTrack,
    DateTime? startDate,
    DateTime? endDate,
    double? targetHours,
    String? status,
    List<String>? issueAreas,
    List<ProjectMilestone>? milestones,
    List<CommunityAsset>? mappedAssets,
    Map<String, Map<String, String>>? conceptResponses,
    String? stewardName,
    String? stewardRole,
    String? stewardOrg,
    String? stewardEmail,
    String? handoffPlan,
    bool? handoffCompleted,
    String? advisorName,
    String? advisorRole,
    String? advisorEmail,
    DateTime? updatedAt,
  }) {
    return ServiceProject(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      title: title ?? this.title,
      communityNeed: communityNeed ?? this.communityNeed,
      partnerOrg: partnerOrg ?? this.partnerOrg,
      serviceTrack: serviceTrack ?? this.serviceTrack,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      targetHours: targetHours ?? this.targetHours,
      status: status ?? this.status,
      issueAreas: issueAreas ?? this.issueAreas,
      milestones: milestones ?? this.milestones,
      mappedAssets: mappedAssets ?? this.mappedAssets,
      conceptResponses: conceptResponses ?? this.conceptResponses,
      stewardName: stewardName ?? this.stewardName,
      stewardRole: stewardRole ?? this.stewardRole,
      stewardOrg: stewardOrg ?? this.stewardOrg,
      stewardEmail: stewardEmail ?? this.stewardEmail,
      handoffPlan: handoffPlan ?? this.handoffPlan,
      handoffCompleted: handoffCompleted ?? this.handoffCompleted,
      advisorName: advisorName ?? this.advisorName,
      advisorRole: advisorRole ?? this.advisorRole,
      advisorEmail: advisorEmail ?? this.advisorEmail,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'userId': userId,
      'title': title,
      'communityNeed': communityNeed,
      'partnerOrg': partnerOrg,
      'serviceTrack': serviceTrack,
      'startDate': toFirestoreTimestamp(startDate),
      'endDate': toFirestoreTimestamp(endDate),
      'targetHours': targetHours,
      'status': status,
      'issueAreas': issueAreas,
      'milestones': milestones.map((m) => m.toMap()).toList(),
      'mappedAssets': mappedAssets.map((a) => a.toMap()).toList(),
      'conceptResponses': conceptResponses,
      'stewardName': stewardName,
      'stewardRole': stewardRole,
      'stewardOrg': stewardOrg,
      'stewardEmail': stewardEmail,
      'handoffPlan': handoffPlan,
      'handoffCompleted': handoffCompleted,
      'advisorName': advisorName,
      'advisorRole': advisorRole,
      'advisorEmail': advisorEmail,
      'updatedAt': toFirestoreTimestamp(updatedAt),
    };
  }

  factory ServiceProject.fromMap(String id, Map<String, dynamic> data) {
    final rawAreas = data['issueAreas'] as List<dynamic>? ?? const [];
    final rawMilestones = data['milestones'] as List<dynamic>? ?? const [];
    final rawAssets = data['mappedAssets'] as List<dynamic>? ?? const [];
    final rawConcepts =
        data['conceptResponses'] as Map<String, dynamic>? ?? const {};

    final parsedConcepts = <String, Map<String, String>>{};
    for (final entry in rawConcepts.entries) {
      if (entry.value is Map) {
        final inner = <String, String>{};
        (entry.value as Map).forEach((k, v) {
          inner[k.toString()] = (v ?? '').toString();
        });
        parsedConcepts[entry.key] = inner;
      }
    }

    return ServiceProject(
      id: id,
      userId: (data['userId'] as String?) ?? '',
      title: (data['title'] as String?) ?? '',
      communityNeed: (data['communityNeed'] as String?) ?? '',
      partnerOrg: (data['partnerOrg'] as String?) ?? '',
      serviceTrack: (data['serviceTrack'] as String?) ??
          'High School Graduation Requirement',
      startDate: parseFirestoreDate(data['startDate']),
      endDate: parseFirestoreDate(data['endDate']),
      targetHours: toDoubleValue(data['targetHours'], fallback: 60),
      status: (data['status'] as String?) ?? 'active',
      issueAreas: rawAreas.map((e) => e.toString()).toList(),
      milestones: rawMilestones
          .whereType<Map<String, dynamic>>()
          .map(ProjectMilestone.fromMap)
          .toList(),
      mappedAssets: rawAssets
          .whereType<Map<String, dynamic>>()
          .map(CommunityAsset.fromMap)
          .toList(),
      conceptResponses: parsedConcepts,
      stewardName: (data['stewardName'] as String?) ?? '',
      stewardRole: (data['stewardRole'] as String?) ?? '',
      stewardOrg: (data['stewardOrg'] as String?) ?? '',
      stewardEmail: (data['stewardEmail'] as String?) ?? '',
      handoffPlan: (data['handoffPlan'] as String?) ?? '',
      handoffCompleted: (data['handoffCompleted'] as bool?) ?? false,
      advisorName: (data['advisorName'] as String?) ?? '',
      advisorRole: (data['advisorRole'] as String?) ?? '',
      advisorEmail: (data['advisorEmail'] as String?) ?? '',
      updatedAt: parseFirestoreDate(data['updatedAt']),
    );
  }

  factory ServiceProject.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    return ServiceProject.fromMap(doc.id, doc.data() ?? <String, dynamic>{});
  }
}
