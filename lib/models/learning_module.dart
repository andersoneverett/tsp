import 'package:cloud_firestore/cloud_firestore.dart';

import 'model_helpers.dart';

class QuizQuestion {
  final String id;
  final String question;
  final List<String> options;
  final int correctIndex;
  final String explanation;

  const QuizQuestion({
    required this.id,
    required this.question,
    required this.options,
    required this.correctIndex,
    required this.explanation,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'question': question,
      'options': options,
      'correctIndex': correctIndex,
      'explanation': explanation,
    };
  }

  factory QuizQuestion.fromMap(Map<String, dynamic> map) {
    final rawOptions = map['options'] as List<dynamic>? ?? const [];
    return QuizQuestion(
      id: (map['id'] as String?) ?? '',
      question: (map['question'] as String?) ?? '',
      options: rawOptions.map((e) => e.toString()).toList(),
      correctIndex: toIntValue(map['correctIndex']),
      explanation: (map['explanation'] as String?) ?? '',
    );
  }
}

class LessonItem {
  final String id;
  final String title;
  final int durationMinutes;
  final String summary;
  final List<String> keyPoints;
  final String appliedPrompt;
  final QuizQuestion quiz;
  final bool completed;
  final String? userReflectionNote;

  const LessonItem({
    required this.id,
    required this.title,
    required this.durationMinutes,
    required this.summary,
    required this.keyPoints,
    required this.appliedPrompt,
    required this.quiz,
    this.completed = false,
    this.userReflectionNote,
  });

  LessonItem copyWith({
    String? id,
    String? title,
    int? durationMinutes,
    String? summary,
    List<String>? keyPoints,
    String? appliedPrompt,
    QuizQuestion? quiz,
    bool? completed,
    String? userReflectionNote,
  }) {
    return LessonItem(
      id: id ?? this.id,
      title: title ?? this.title,
      durationMinutes: durationMinutes ?? this.durationMinutes,
      summary: summary ?? this.summary,
      keyPoints: keyPoints ?? this.keyPoints,
      appliedPrompt: appliedPrompt ?? this.appliedPrompt,
      quiz: quiz ?? this.quiz,
      completed: completed ?? this.completed,
      userReflectionNote: userReflectionNote ?? this.userReflectionNote,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'durationMinutes': durationMinutes,
      'summary': summary,
      'keyPoints': keyPoints,
      'appliedPrompt': appliedPrompt,
      'quiz': quiz.toMap(),
      'completed': completed,
      'userReflectionNote': userReflectionNote,
    };
  }

  factory LessonItem.fromMap(Map<String, dynamic> map) {
    final rawPoints = map['keyPoints'] as List<dynamic>? ?? const [];
    final rawQuiz = map['quiz'] as Map<String, dynamic>? ?? const {};
    return LessonItem(
      id: (map['id'] as String?) ?? '',
      title: (map['title'] as String?) ?? '',
      durationMinutes: toIntValue(map['durationMinutes'], fallback: 5),
      summary: (map['summary'] as String?) ?? '',
      keyPoints: rawPoints.map((e) => e.toString()).toList(),
      appliedPrompt: (map['appliedPrompt'] as String?) ?? '',
      quiz: QuizQuestion.fromMap(rawQuiz),
      completed: (map['completed'] as bool?) ?? false,
      userReflectionNote: map['userReflectionNote'] as String?,
    );
  }
}

class LearningModule {
  final String id;
  final String title;
  final String track;
  final int durationMinutes;
  final bool isRequired;
  final String badgeTitle;
  final String description;
  final List<LessonItem> lessons;
  final bool hoursSyncedToTimeLog;

  const LearningModule({
    required this.id,
    required this.title,
    required this.track,
    required this.durationMinutes,
    required this.isRequired,
    required this.badgeTitle,
    required this.description,
    required this.lessons,
    this.hoursSyncedToTimeLog = false,
  });

  int get completedLessonsCount => lessons.where((l) => l.completed).length;

  double get progressPercent {
    if (lessons.isEmpty) return 0;
    return (completedLessonsCount / lessons.length).clamp(0.0, 1.0);
  }

  String get status {
    if (lessons.isEmpty || completedLessonsCount == 0) return 'not_started';
    if (completedLessonsCount >= lessons.length) return 'completed';
    return 'in_progress';
  }

  double get durationHours =>
      double.parse((durationMinutes / 60.0).toStringAsFixed(2));

  LearningModule copyWith({
    String? id,
    String? title,
    String? track,
    int? durationMinutes,
    bool? isRequired,
    String? badgeTitle,
    String? description,
    List<LessonItem>? lessons,
    bool? hoursSyncedToTimeLog,
  }) {
    return LearningModule(
      id: id ?? this.id,
      title: title ?? this.title,
      track: track ?? this.track,
      durationMinutes: durationMinutes ?? this.durationMinutes,
      isRequired: isRequired ?? this.isRequired,
      badgeTitle: badgeTitle ?? this.badgeTitle,
      description: description ?? this.description,
      lessons: lessons ?? this.lessons,
      hoursSyncedToTimeLog: hoursSyncedToTimeLog ?? this.hoursSyncedToTimeLog,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'title': title,
      'track': track,
      'durationMinutes': durationMinutes,
      'isRequired': isRequired,
      'badgeTitle': badgeTitle,
      'description': description,
      'lessons': lessons.map((l) => l.toMap()).toList(),
      'hoursSyncedToTimeLog': hoursSyncedToTimeLog,
    };
  }

  factory LearningModule.fromMap(String id, Map<String, dynamic> data) {
    final rawLessons = data['lessons'] as List<dynamic>? ?? const [];
    return LearningModule(
      id: id,
      title: (data['title'] as String?) ?? '',
      track: (data['track'] as String?) ?? 'Civic Leadership',
      durationMinutes: toIntValue(data['durationMinutes'], fallback: 15),
      isRequired: (data['isRequired'] as bool?) ?? false,
      badgeTitle: (data['badgeTitle'] as String?) ?? 'Skill Milestone',
      description: (data['description'] as String?) ?? '',
      lessons: rawLessons
          .whereType<Map<String, dynamic>>()
          .map(LessonItem.fromMap)
          .toList(),
      hoursSyncedToTimeLog: (data['hoursSyncedToTimeLog'] as bool?) ?? false,
    );
  }

  factory LearningModule.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    return LearningModule.fromMap(doc.id, doc.data() ?? <String, dynamic>{});
  }
}
