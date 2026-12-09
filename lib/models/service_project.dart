import 'package:cloud_firestore/cloud_firestore.dart';

import 'model_helpers.dart';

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
  final Map<String, Map<String, String>> conceptResponses;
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
    this.conceptResponses = const {},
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
    return map.values.any((v) => v.trim().isNotEmpty);
  }

  int get savedConceptsCount {
    var count = 0;
    for (final entry in conceptResponses.entries) {
      if (entry.value.values.any((v) => v.trim().isNotEmpty)) {
        count++;
      }
    }
    return count;
  }

  Map<String, String> responsesForConcept(String conceptId) {
    return conceptResponses[conceptId] ?? const {};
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
    Map<String, Map<String, String>>? conceptResponses,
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
      conceptResponses: conceptResponses ?? this.conceptResponses,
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
      'conceptResponses': conceptResponses,
      'updatedAt': toFirestoreTimestamp(updatedAt),
    };
  }

  factory ServiceProject.fromMap(String id, Map<String, dynamic> data) {
    final rawAreas = data['issueAreas'] as List<dynamic>? ?? const [];
    final rawMilestones = data['milestones'] as List<dynamic>? ?? const [];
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
      conceptResponses: parsedConcepts,
      updatedAt: parseFirestoreDate(data['updatedAt']),
    );
  }

  factory ServiceProject.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    return ServiceProject.fromMap(doc.id, doc.data() ?? <String, dynamic>{});
  }
}
