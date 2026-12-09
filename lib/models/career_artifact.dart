import 'package:cloud_firestore/cloud_firestore.dart';

import 'model_helpers.dart';

class CareerArtifactDraft {
  final String id;
  final String userId;
  final String projectId;
  final String type; // 'resume_bullets' | 'college_essay' | 'project_summary' | 'steward_handoff'
  final String title;
  final String commonAppSummary;
  final String content;
  final DateTime updatedAt;
  final bool isAiAssisted;

  const CareerArtifactDraft({
    required this.id,
    required this.userId,
    required this.projectId,
    required this.type,
    required this.title,
    this.commonAppSummary = '',
    required this.content,
    required this.updatedAt,
    this.isAiAssisted = false,
  });

  String get typeLabel {
    switch (type) {
      case 'resume_bullets':
        return 'Resume Bullets';
      case 'college_essay':
        return 'Common App & Essay';
      case 'steward_handoff':
        return 'Steward Handoff Brief';
      case 'project_summary':
      default:
        return 'Verification Packet';
    }
  }

  CareerArtifactDraft copyWith({
    String? id,
    String? userId,
    String? projectId,
    String? type,
    String? title,
    String? commonAppSummary,
    String? content,
    DateTime? updatedAt,
    bool? isAiAssisted,
  }) {
    return CareerArtifactDraft(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      projectId: projectId ?? this.projectId,
      type: type ?? this.type,
      title: title ?? this.title,
      commonAppSummary: commonAppSummary ?? this.commonAppSummary,
      content: content ?? this.content,
      updatedAt: updatedAt ?? this.updatedAt,
      isAiAssisted: isAiAssisted ?? this.isAiAssisted,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'userId': userId,
      'projectId': projectId,
      'type': type,
      'title': title,
      'commonAppSummary': commonAppSummary,
      'content': content,
      'updatedAt': toFirestoreTimestamp(updatedAt),
      'isAiAssisted': isAiAssisted,
    };
  }

  factory CareerArtifactDraft.fromMap(String id, Map<String, dynamic> data) {
    return CareerArtifactDraft(
      id: id,
      userId: (data['userId'] as String?) ?? '',
      projectId: (data['projectId'] as String?) ?? '',
      type: (data['type'] as String?) ?? 'resume_bullets',
      title: (data['title'] as String?) ?? '',
      commonAppSummary: (data['commonAppSummary'] as String?) ?? '',
      content: (data['content'] as String?) ?? '',
      updatedAt: parseFirestoreDate(data['updatedAt']),
      isAiAssisted: (data['isAiAssisted'] as bool?) ?? false,
    );
  }

  factory CareerArtifactDraft.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    return CareerArtifactDraft.fromMap(
      doc.id,
      doc.data() ?? <String, dynamic>{},
    );
  }
}
