import 'package:cloud_firestore/cloud_firestore.dart';

import 'model_helpers.dart';

class CohortAnnouncement {
  final String id;
  final String title;
  final String category;
  final String summary;
  final String fullBody;
  final String author;
  final DateTime publishedAt;
  final bool isPinned;

  const CohortAnnouncement({
    required this.id,
    required this.title,
    required this.category,
    required this.summary,
    required this.fullBody,
    required this.author,
    required this.publishedAt,
    this.isPinned = false,
  });

  Map<String, dynamic> toFirestore() {
    return {
      'title': title,
      'category': category,
      'summary': summary,
      'fullBody': fullBody,
      'author': author,
      'publishedAt': toFirestoreTimestamp(publishedAt),
      'isPinned': isPinned,
    };
  }

  factory CohortAnnouncement.fromMap(String id, Map<String, dynamic> data) {
    return CohortAnnouncement(
      id: id,
      title: (data['title'] as String?) ?? '',
      category: (data['category'] as String?) ?? 'Cohort Update',
      summary: (data['summary'] as String?) ?? '',
      fullBody: (data['fullBody'] as String?) ?? '',
      author: (data['author'] as String?) ?? 'TSP Program Team',
      publishedAt: parseFirestoreDate(data['publishedAt']),
      isPinned: (data['isPinned'] as bool?) ?? false,
    );
  }

  factory CohortAnnouncement.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    return CohortAnnouncement.fromMap(
      doc.id,
      doc.data() ?? <String, dynamic>{},
    );
  }
}

class UpNextAction {
  final String id;
  final String title;
  final String subtitle;
  final String dueLabel;
  final String route;
  final String actionType; // 'timelog' | 'reflection' | 'learning' | 'profile'
  final bool isUrgent;

  const UpNextAction({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.dueLabel,
    required this.route,
    required this.actionType,
    this.isUrgent = false,
  });
}
