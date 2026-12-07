import 'package:cloud_firestore/cloud_firestore.dart';

import 'model_helpers.dart';

class ServiceObjective {
  final String id;
  final String title;
  final String description;
  final String metricLabel;
  final String? metricDetails;
  final int targetValue;
  final int cumulativeValue;

  const ServiceObjective({
    required this.id,
    required this.title,
    required this.description,
    required this.metricLabel,
    this.metricDetails,
    required this.targetValue,
    required this.cumulativeValue,
  });

  double get progress {
    if (targetValue <= 0) return 0;
    return (cumulativeValue / targetValue).clamp(0.0, 1.0);
  }

  ServiceObjective copyWith({
    String? id,
    String? title,
    String? description,
    String? metricLabel,
    String? metricDetails,
    int? targetValue,
    int? cumulativeValue,
  }) {
    return ServiceObjective(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      metricLabel: metricLabel ?? this.metricLabel,
      metricDetails: metricDetails ?? this.metricDetails,
      targetValue: targetValue ?? this.targetValue,
      cumulativeValue: cumulativeValue ?? this.cumulativeValue,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'metricLabel': metricLabel,
      'metricDetails': metricDetails,
      'targetValue': targetValue,
      'cumulativeValue': cumulativeValue,
    };
  }

  factory ServiceObjective.fromMap(Map<String, dynamic> map) {
    return ServiceObjective(
      id: (map['id'] as String?) ?? '',
      title: (map['title'] as String?) ?? '',
      description: (map['description'] as String?) ?? '',
      metricLabel: (map['metricLabel'] as String?) ?? '',
      metricDetails: map['metricDetails'] as String?,
      targetValue: toIntValue(map['targetValue']),
      cumulativeValue: toIntValue(map['cumulativeValue']),
    );
  }
}

class Placement {
  final String id;
  final String title;
  final String memberId;
  final String memberName;
  final String supervisorId;
  final String supervisorName;
  final String partnerOrg;
  final String programCohort;
  final DateTime startDate;
  final DateTime endDate;
  final String status; // 'pending' | 'approved' | 'completed'
  final List<String> issueAreas;
  final String mission;
  final String communityBenefit;
  final String expectedOutcomes;
  final List<ServiceObjective> objectives;

  const Placement({
    required this.id,
    required this.title,
    required this.memberId,
    required this.memberName,
    required this.supervisorId,
    required this.supervisorName,
    required this.partnerOrg,
    required this.programCohort,
    required this.startDate,
    required this.endDate,
    required this.status,
    required this.issueAreas,
    required this.mission,
    required this.communityBenefit,
    required this.expectedOutcomes,
    required this.objectives,
  });

  double get overallObjectiveProgress {
    if (objectives.isEmpty) return 0;
    final total = objectives.fold<double>(
      0,
      (sum, item) => sum + item.progress,
    );
    return (total / objectives.length).clamp(0.0, 1.0);
  }

  Placement copyWith({
    String? id,
    String? title,
    String? memberId,
    String? memberName,
    String? supervisorId,
    String? supervisorName,
    String? partnerOrg,
    String? programCohort,
    DateTime? startDate,
    DateTime? endDate,
    String? status,
    List<String>? issueAreas,
    String? mission,
    String? communityBenefit,
    String? expectedOutcomes,
    List<ServiceObjective>? objectives,
  }) {
    return Placement(
      id: id ?? this.id,
      title: title ?? this.title,
      memberId: memberId ?? this.memberId,
      memberName: memberName ?? this.memberName,
      supervisorId: supervisorId ?? this.supervisorId,
      supervisorName: supervisorName ?? this.supervisorName,
      partnerOrg: partnerOrg ?? this.partnerOrg,
      programCohort: programCohort ?? this.programCohort,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      status: status ?? this.status,
      issueAreas: issueAreas ?? this.issueAreas,
      mission: mission ?? this.mission,
      communityBenefit: communityBenefit ?? this.communityBenefit,
      expectedOutcomes: expectedOutcomes ?? this.expectedOutcomes,
      objectives: objectives ?? this.objectives,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'title': title,
      'memberId': memberId,
      'memberName': memberName,
      'supervisorId': supervisorId,
      'supervisorName': supervisorName,
      'partnerOrg': partnerOrg,
      'programCohort': programCohort,
      'startDate': toFirestoreTimestamp(startDate),
      'endDate': toFirestoreTimestamp(endDate),
      'status': status,
      'issueAreas': issueAreas,
      'mission': mission,
      'communityBenefit': communityBenefit,
      'expectedOutcomes': expectedOutcomes,
      'objectives': objectives.map((o) => o.toMap()).toList(),
    };
  }

  factory Placement.fromMap(String id, Map<String, dynamic> data) {
    final rawAreas = data['issueAreas'] as List<dynamic>? ?? const [];
    final rawObjectives = data['objectives'] as List<dynamic>? ?? const [];

    return Placement(
      id: id,
      title: (data['title'] as String?) ?? '',
      memberId: (data['memberId'] as String?) ?? '',
      memberName: (data['memberName'] as String?) ?? '',
      supervisorId: (data['supervisorId'] as String?) ?? '',
      supervisorName: (data['supervisorName'] as String?) ?? '',
      partnerOrg: (data['partnerOrg'] as String?) ?? '',
      programCohort: (data['programCohort'] as String?) ?? '',
      startDate: parseFirestoreDate(data['startDate']),
      endDate: parseFirestoreDate(data['endDate']),
      status: (data['status'] as String?) ?? 'pending',
      issueAreas: rawAreas.map((e) => e.toString()).toList(),
      mission: (data['mission'] as String?) ?? '',
      communityBenefit: (data['communityBenefit'] as String?) ?? '',
      expectedOutcomes: (data['expectedOutcomes'] as String?) ?? '',
      objectives: rawObjectives
          .whereType<Map<String, dynamic>>()
          .map(ServiceObjective.fromMap)
          .toList(),
    );
  }

  factory Placement.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    return Placement.fromMap(doc.id, doc.data() ?? <String, dynamic>{});
  }
}
