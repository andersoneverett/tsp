import 'package:cloud_firestore/cloud_firestore.dart';

import 'model_helpers.dart';

class CheckInAttachment {
  final String id;
  final String fileName;
  final String downloadUrl;
  final String contentType;
  final int sizeBytes;
  final DateTime uploadedAt;

  const CheckInAttachment({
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

  factory CheckInAttachment.fromMap(Map<String, dynamic> map) {
    return CheckInAttachment(
      id: (map['id'] as String?) ?? '',
      fileName: (map['fileName'] as String?) ?? '',
      downloadUrl: (map['downloadUrl'] as String?) ?? '',
      contentType: (map['contentType'] as String?) ?? 'image/jpeg',
      sizeBytes: toIntValue(map['sizeBytes']),
      uploadedAt: parseFirestoreDate(map['uploadedAt']),
    );
  }
}

class MilestoneCheckIn {
  static const List<String> categories = [
    'Direct Service',
    'Planning & Outreach',
    'Listening & Reflection',
  ];

  final String id;
  final String userId;
  final String projectId;
  final DateTime date;
  final String title;
  final double hoursLogged;
  final String category;
  final String? milestoneId;
  final int milestoneDelta;
  final String listeningPartner;
  final String stakeholderInsight;
  final String impactReflection;
  final String evidenceNote;
  final String nextStep;
  final List<CheckInAttachment> attachments;
  final DateTime createdAt;

  const MilestoneCheckIn({
    required this.id,
    required this.userId,
    required this.projectId,
    required this.date,
    required this.title,
    required this.hoursLogged,
    this.category = 'Direct Service',
    this.milestoneId,
    this.milestoneDelta = 0,
    this.listeningPartner = '',
    this.stakeholderInsight = '',
    this.impactReflection = '',
    this.evidenceNote = '',
    this.nextStep = '',
    this.attachments = const [],
    required this.createdAt,
  });

  MilestoneCheckIn copyWith({
    String? id,
    String? userId,
    String? projectId,
    DateTime? date,
    String? title,
    double? hoursLogged,
    String? category,
    String? milestoneId,
    int? milestoneDelta,
    String? listeningPartner,
    String? stakeholderInsight,
    String? impactReflection,
    String? evidenceNote,
    String? nextStep,
    List<CheckInAttachment>? attachments,
    DateTime? createdAt,
  }) {
    return MilestoneCheckIn(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      projectId: projectId ?? this.projectId,
      date: date ?? this.date,
      title: title ?? this.title,
      hoursLogged: hoursLogged ?? this.hoursLogged,
      category: category ?? this.category,
      milestoneId: milestoneId ?? this.milestoneId,
      milestoneDelta: milestoneDelta ?? this.milestoneDelta,
      listeningPartner: listeningPartner ?? this.listeningPartner,
      stakeholderInsight: stakeholderInsight ?? this.stakeholderInsight,
      impactReflection: impactReflection ?? this.impactReflection,
      evidenceNote: evidenceNote ?? this.evidenceNote,
      nextStep: nextStep ?? this.nextStep,
      attachments: attachments ?? this.attachments,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'userId': userId,
      'projectId': projectId,
      'date': toFirestoreTimestamp(date),
      'title': title,
      'hoursLogged': hoursLogged,
      'category': category,
      'milestoneId': milestoneId,
      'milestoneDelta': milestoneDelta,
      'listeningPartner': listeningPartner,
      'stakeholderInsight': stakeholderInsight,
      'impactReflection': impactReflection,
      'evidenceNote': evidenceNote,
      'nextStep': nextStep,
      'attachments': attachments.map((a) => a.toMap()).toList(),
      'createdAt': toFirestoreTimestamp(createdAt),
    };
  }

  factory MilestoneCheckIn.fromMap(String id, Map<String, dynamic> data) {
    final rawAttachments = data['attachments'] as List<dynamic>? ?? const [];
    return MilestoneCheckIn(
      id: id,
      userId: (data['userId'] as String?) ?? '',
      projectId: (data['projectId'] as String?) ?? '',
      date: parseFirestoreDate(data['date']),
      title: (data['title'] as String?) ?? '',
      hoursLogged: toDoubleValue(data['hoursLogged']),
      category: (data['category'] as String?) ?? 'Direct Service',
      milestoneId: data['milestoneId'] as String?,
      milestoneDelta: toIntValue(data['milestoneDelta']),
      listeningPartner: (data['listeningPartner'] as String?) ?? '',
      stakeholderInsight: (data['stakeholderInsight'] as String?) ?? '',
      impactReflection: (data['impactReflection'] as String?) ?? '',
      evidenceNote: (data['evidenceNote'] as String?) ?? '',
      nextStep: (data['nextStep'] as String?) ?? '',
      attachments: rawAttachments
          .whereType<Map<String, dynamic>>()
          .map(CheckInAttachment.fromMap)
          .toList(),
      createdAt: parseFirestoreDate(data['createdAt']),
    );
  }

  factory MilestoneCheckIn.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    return MilestoneCheckIn.fromMap(doc.id, doc.data() ?? <String, dynamic>{});
  }
}
