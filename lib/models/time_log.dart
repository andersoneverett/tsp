import 'package:cloud_firestore/cloud_firestore.dart';

import 'model_helpers.dart';

class TimeLogEntry {
  final DateTime date;
  final double placementHours;
  final double fundraisingHours;
  final double projectHours; // e.g., TSP
  final double serviceDayHours;
  final double trainingHours;
  final bool isLate;
  final bool isAbsent;
  final String? note;

  const TimeLogEntry({
    required this.date,
    this.placementHours = 0,
    this.fundraisingHours = 0,
    this.projectHours = 0,
    this.serviceDayHours = 0,
    this.trainingHours = 0,
    this.isLate = false,
    this.isAbsent = false,
    this.note,
  });

  double get dailyTotal =>
      placementHours +
      fundraisingHours +
      projectHours +
      serviceDayHours +
      trainingHours;

  bool get isWeekend =>
      date.weekday == DateTime.saturday || date.weekday == DateTime.sunday;

  TimeLogEntry copyWith({
    DateTime? date,
    double? placementHours,
    double? fundraisingHours,
    double? projectHours,
    double? serviceDayHours,
    double? trainingHours,
    bool? isLate,
    bool? isAbsent,
    String? note,
    bool clearNote = false,
  }) {
    return TimeLogEntry(
      date: date ?? this.date,
      placementHours: placementHours ?? this.placementHours,
      fundraisingHours: fundraisingHours ?? this.fundraisingHours,
      projectHours: projectHours ?? this.projectHours,
      serviceDayHours: serviceDayHours ?? this.serviceDayHours,
      trainingHours: trainingHours ?? this.trainingHours,
      isLate: isLate ?? this.isLate,
      isAbsent: isAbsent ?? this.isAbsent,
      note: clearNote ? null : (note ?? this.note),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'date': toFirestoreTimestamp(date),
      'placementHours': placementHours,
      'fundraisingHours': fundraisingHours,
      'projectHours': projectHours,
      'serviceDayHours': serviceDayHours,
      'trainingHours': trainingHours,
      'isLate': isLate,
      'isAbsent': isAbsent,
      'note': note,
    };
  }

  factory TimeLogEntry.fromMap(Map<String, dynamic> map) {
    return TimeLogEntry(
      date: parseFirestoreDate(map['date']),
      placementHours: toDoubleValue(map['placementHours']),
      fundraisingHours: toDoubleValue(map['fundraisingHours']),
      projectHours: toDoubleValue(map['projectHours']),
      serviceDayHours: toDoubleValue(map['serviceDayHours']),
      trainingHours: toDoubleValue(map['trainingHours']),
      isLate: (map['isLate'] as bool?) ?? false,
      isAbsent: (map['isAbsent'] as bool?) ?? false,
      note: map['note'] as String?,
    );
  }
}

class TimeLogPeriod {
  final String id;
  final String placementId;
  final String memberId;
  final String memberName;
  final String supervisorId;
  final String supervisorName;
  final String positionTitle;
  final String cohortTrack;
  final DateTime startDate;
  final DateTime endDate;
  final String slotType; // e.g., "Full-Time (1700 Hours)"
  final double targetCommitmentHours;
  final double priorSubmittedTotal;
  final double priorPlacementHours;
  final double priorFundraisingHours;
  final double priorProjectHours;
  final double priorServiceDayHours;
  final double priorTrainingHours;
  final String status; // 'draft' | 'submitted' | 'approved'
  final List<TimeLogEntry> entries;

  const TimeLogPeriod({
    required this.id,
    required this.placementId,
    required this.memberId,
    required this.memberName,
    required this.supervisorId,
    required this.supervisorName,
    required this.positionTitle,
    required this.cohortTrack,
    required this.startDate,
    required this.endDate,
    required this.slotType,
    required this.targetCommitmentHours,
    required this.priorSubmittedTotal,
    this.priorPlacementHours = 0,
    this.priorFundraisingHours = 0,
    this.priorProjectHours = 0,
    this.priorServiceDayHours = 0,
    this.priorTrainingHours = 0,
    required this.status,
    required this.entries,
  });

  double get placementTotal =>
      entries.fold<double>(0, (sum, e) => sum + e.placementHours);

  double get fundraisingTotal =>
      entries.fold<double>(0, (sum, e) => sum + e.fundraisingHours);

  double get projectTotal =>
      entries.fold<double>(0, (sum, e) => sum + e.projectHours);

  double get serviceDayTotal =>
      entries.fold<double>(0, (sum, e) => sum + e.serviceDayHours);

  double get trainingTotal =>
      entries.fold<double>(0, (sum, e) => sum + e.trainingHours);

  double get periodTotal =>
      placementTotal +
      fundraisingTotal +
      projectTotal +
      serviceDayTotal +
      trainingTotal;

  double get cumulativeTotal => priorSubmittedTotal + periodTotal;

  double get commitmentPercent {
    if (targetCommitmentHours <= 0) return 0;
    return (cumulativeTotal / targetCommitmentHours).clamp(0.0, 1.0);
  }

  int get lateCount => entries.where((e) => e.isLate).length;
  int get absentCount => entries.where((e) => e.isAbsent).length;

  double cumulativePercentFor(double categoryCumulative) {
    if (targetCommitmentHours <= 0) return 0;
    return (categoryCumulative / targetCommitmentHours) * 100;
  }

  TimeLogPeriod copyWith({
    String? id,
    String? placementId,
    String? memberId,
    String? memberName,
    String? supervisorId,
    String? supervisorName,
    String? positionTitle,
    String? cohortTrack,
    DateTime? startDate,
    DateTime? endDate,
    String? slotType,
    double? targetCommitmentHours,
    double? priorSubmittedTotal,
    double? priorPlacementHours,
    double? priorFundraisingHours,
    double? priorProjectHours,
    double? priorServiceDayHours,
    double? priorTrainingHours,
    String? status,
    List<TimeLogEntry>? entries,
  }) {
    return TimeLogPeriod(
      id: id ?? this.id,
      placementId: placementId ?? this.placementId,
      memberId: memberId ?? this.memberId,
      memberName: memberName ?? this.memberName,
      supervisorId: supervisorId ?? this.supervisorId,
      supervisorName: supervisorName ?? this.supervisorName,
      positionTitle: positionTitle ?? this.positionTitle,
      cohortTrack: cohortTrack ?? this.cohortTrack,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      slotType: slotType ?? this.slotType,
      targetCommitmentHours:
          targetCommitmentHours ?? this.targetCommitmentHours,
      priorSubmittedTotal: priorSubmittedTotal ?? this.priorSubmittedTotal,
      priorPlacementHours: priorPlacementHours ?? this.priorPlacementHours,
      priorFundraisingHours:
          priorFundraisingHours ?? this.priorFundraisingHours,
      priorProjectHours: priorProjectHours ?? this.priorProjectHours,
      priorServiceDayHours: priorServiceDayHours ?? this.priorServiceDayHours,
      priorTrainingHours: priorTrainingHours ?? this.priorTrainingHours,
      status: status ?? this.status,
      entries: entries ?? this.entries,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'placementId': placementId,
      'memberId': memberId,
      'memberName': memberName,
      'supervisorId': supervisorId,
      'supervisorName': supervisorName,
      'positionTitle': positionTitle,
      'cohortTrack': cohortTrack,
      'startDate': toFirestoreTimestamp(startDate),
      'endDate': toFirestoreTimestamp(endDate),
      'slotType': slotType,
      'targetCommitmentHours': targetCommitmentHours,
      'priorSubmittedTotal': priorSubmittedTotal,
      'priorPlacementHours': priorPlacementHours,
      'priorFundraisingHours': priorFundraisingHours,
      'priorProjectHours': priorProjectHours,
      'priorServiceDayHours': priorServiceDayHours,
      'priorTrainingHours': priorTrainingHours,
      'status': status,
      'entries': entries.map((e) => e.toMap()).toList(),
    };
  }

  factory TimeLogPeriod.fromMap(String id, Map<String, dynamic> data) {
    final rawEntries = data['entries'] as List<dynamic>? ?? const [];
    return TimeLogPeriod(
      id: id,
      placementId: (data['placementId'] as String?) ?? '',
      memberId: (data['memberId'] as String?) ?? '',
      memberName: (data['memberName'] as String?) ?? '',
      supervisorId: (data['supervisorId'] as String?) ?? '',
      supervisorName: (data['supervisorName'] as String?) ?? '',
      positionTitle: (data['positionTitle'] as String?) ?? '',
      cohortTrack: (data['cohortTrack'] as String?) ?? '',
      startDate: parseFirestoreDate(data['startDate']),
      endDate: parseFirestoreDate(data['endDate']),
      slotType: (data['slotType'] as String?) ?? '',
      targetCommitmentHours: toDoubleValue(
        data['targetCommitmentHours'],
        fallback: 900,
      ),
      priorSubmittedTotal: toDoubleValue(data['priorSubmittedTotal']),
      priorPlacementHours: toDoubleValue(data['priorPlacementHours']),
      priorFundraisingHours: toDoubleValue(data['priorFundraisingHours']),
      priorProjectHours: toDoubleValue(data['priorProjectHours']),
      priorServiceDayHours: toDoubleValue(data['priorServiceDayHours']),
      priorTrainingHours: toDoubleValue(data['priorTrainingHours']),
      status: (data['status'] as String?) ?? 'draft',
      entries: rawEntries
          .whereType<Map<String, dynamic>>()
          .map(TimeLogEntry.fromMap)
          .toList(),
    );
  }

  factory TimeLogPeriod.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    return TimeLogPeriod.fromMap(doc.id, doc.data() ?? <String, dynamic>{});
  }
}
