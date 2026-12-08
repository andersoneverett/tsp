import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';

import '../../models/models.dart';
import '../../services/ai_copilot_service.dart';
import '../../services/auth_service.dart';
import '../../services/firestore_service.dart';
import '../../services/seed_data.dart';
import '../../services/storage_service.dart';

class AppState extends ChangeNotifier {
  AppState({
    AuthService? authService,
    FirestoreService? firestoreService,
    StorageService? storageService,
    AiCopilotService? copilotService,
  })  : _authService = authService ?? AuthService(),
        _firestoreService = firestoreService ?? FirestoreService(),
        _storageService = storageService ?? StorageService(),
        _copilotService = copilotService ?? AiCopilotService() {
    _loadSeedData();
  }

  final AuthService _authService;
  final FirestoreService _firestoreService;
  final StorageService _storageService;
  final AiCopilotService _copilotService;

  bool _isSignedIn = false;
  bool _isDemoMode = true;
  bool _isAuthLoading = false;
  String? _authError;
  ThemeMode _themeMode = ThemeMode.light;

  UserProfile _memberProfile = SeedData.memberProfile;
  UserProfile _supervisorProfile = SeedData.supervisorProfile;
  UserRole _activeRole = UserRole.member;

  List<Placement> _placements = [];
  List<TimeLogPeriod> _timeLogs = [];
  List<MonthlyReflection> _reflections = [];
  List<LearningModule> _learningModules = [];
  List<CohortAnnouncement> _announcements = [];

  String _selectedTimeLogId = '';
  String _selectedReflectionId = '';
  String? _activeModuleId;

  bool _isCopilotOpen = false;
  bool _isCopilotLoading = false;
  final List<CopilotMessage> _copilotMessages = [];

  // Getters
  bool get isSignedIn => _isSignedIn;
  bool get isDemoMode => _isDemoMode;
  bool get isFirebaseConfigured => _authService.isFirebaseReady;
  bool get isAuthLoading => _isAuthLoading;
  String? get authError => _authError;
  ThemeMode get themeMode => _themeMode;
  UserRole get activeRole => _activeRole;
  bool get isSupervisorView => _activeRole == UserRole.supervisor;

  UserProfile get currentUser =>
      _activeRole == UserRole.supervisor ? _supervisorProfile : _memberProfile;

  List<Placement> get placements => List.unmodifiable(_placements);
  List<TimeLogPeriod> get timeLogs => List.unmodifiable(_timeLogs);
  List<MonthlyReflection> get reflections => List.unmodifiable(_reflections);
  List<LearningModule> get learningModules =>
      List.unmodifiable(_learningModules);
  List<CohortAnnouncement> get announcements =>
      List.unmodifiable(_announcements);

  bool get isCopilotOpen => _isCopilotOpen;
  bool get isCopilotLoading => _isCopilotLoading;
  bool get isLiveAiActive => !_isDemoMode && _copilotService.isLiveAiAvailable;
  List<CopilotMessage> get copilotMessages =>
      List.unmodifiable(_copilotMessages);

  Placement? get primaryMemberPlacement {
    for (final p in _placements) {
      if (p.memberId == _memberProfile.id && p.status == 'approved') {
        return p;
      }
    }
    return _placements.isNotEmpty ? _placements.first : null;
  }

  Placement? placementById(String id) {
    for (final p in _placements) {
      if (p.id == id) return p;
    }
    return null;
  }

  LearningModule? moduleById(String id) {
    for (final m in _learningModules) {
      if (m.id == id) return m;
    }
    return null;
  }

  List<TimeLogPeriod> get visibleTimeLogs {
    if (isSupervisorView) return _timeLogs;
    return _timeLogs.where((t) => t.memberId == _memberProfile.id).toList();
  }

  TimeLogPeriod? get selectedTimeLog {
    final list = visibleTimeLogs;
    if (list.isEmpty) return null;
    for (final item in list) {
      if (item.id == _selectedTimeLogId) return item;
    }
    return list.first;
  }

  List<MonthlyReflection> get visibleReflections {
    if (isSupervisorView) return _reflections;
    return _reflections.where((r) => r.memberId == _memberProfile.id).toList();
  }

  MonthlyReflection? get selectedReflection {
    final list = visibleReflections;
    if (list.isEmpty) return null;
    for (final item in list) {
      if (item.id == _selectedReflectionId) return item;
    }
    return list.first;
  }

  List<TimeLogPeriod> get pendingTimeLogApprovals =>
      _timeLogs.where((t) => t.status == 'submitted').toList();

  List<MonthlyReflection> get pendingReflectionApprovals =>
      _reflections.where((r) => r.status == 'submitted').toList();

  List<Placement> get pendingPlacementApprovals =>
      _placements.where((p) => p.status == 'pending').toList();

  double get overallLearningProgress {
    if (_learningModules.isEmpty) return 0;
    final total = _learningModules.fold<double>(
      0,
      (sum, m) => sum + m.progressPercent,
    );
    return (total / _learningModules.length).clamp(0.0, 1.0);
  }

  List<UpNextAction> get upNextActions {
    final actions = <UpNextAction>[];

    // 1. Open draft time log
    for (final log in visibleTimeLogs) {
      if (log.status == 'draft') {
        actions.add(
          UpNextAction(
            id: 'up-tl-${log.id}',
            title: 'Log hours for Mar 16–31',
            subtitle:
                '${log.periodTotal.toStringAsFixed(1)} hrs logged so far • Ready for updates',
            dueLabel: 'Due Apr 2',
            route: '/timelogs',
            actionType: 'timelog',
            isUrgent: true,
          ),
        );
        break;
      }
    }

    // 2. Open draft monthly reflection
    for (final msr in visibleReflections) {
      if (msr.status == 'draft') {
        actions.add(
          UpNextAction(
            id: 'up-msr-${msr.id}',
            title: 'Complete ${msr.periodLabel} Reflection',
            subtitle:
                '${(msr.completionRatio * 100).round()}% drafted • Finish final comments & pathways',
            dueLabel: 'Due Apr 2',
            route: '/reflections',
            actionType: 'reflection',
            isUrgent: true,
          ),
        );
        break;
      }
    }

    // 3. In-progress learning module
    for (final mod in _learningModules) {
      if (mod.status != 'completed') {
        actions.add(
          UpNextAction(
            id: 'up-learn-${mod.id}',
            title: 'Continue ${mod.title.split(':').first}',
            subtitle:
                '${mod.completedLessonsCount}/${mod.lessons.length} lessons done • ${mod.durationMinutes} min total',
            dueLabel: mod.isRequired ? 'Required' : 'Elective',
            route: '/learning/${mod.id}',
            actionType: 'learning',
          ),
        );
        break;
      }
    }

    // 4. Profile / MFA setup check
    if (!currentUser.mfaEnabled || !currentUser.demographicCompleted) {
      actions.add(
        const UpNextAction(
          id: 'up-profile-mfa',
          title: 'Complete Profile & MFA Setup',
          subtitle:
              'Enable two-factor security and review optional cohort demographics',
          dueLabel: 'Recommended',
          route: '/home',
          actionType: 'profile',
        ),
      );
    }

    return actions;
  }

  void _loadSeedData() {
    _placements = SeedData.placements();
    _timeLogs = SeedData.timeLogPeriods();
    _reflections = SeedData.reflections();
    _learningModules = SeedData.learningModules();
    _announcements = SeedData.announcements();
    _selectedTimeLogId = _timeLogs.first.id;
    _selectedReflectionId = _reflections.first.id;
    _seedInitialCopilotGreeting();
  }

  void _seedInitialCopilotGreeting() {
    _copilotMessages
      ..clear()
      ..add(
        CopilotMessage(
          id: 'msg-welcome',
          isUser: false,
          timestamp: DateTime.now(),
          text:
              'Hey ${currentUser.firstName}! I’m your TSP AI Copilot (powered by ${AiCopilotService.modelName}). '
              'Pick a quick prompt below or paste rough notes and I’ll help draft reflections, '
              'break objectives into weekly tasks, summarize time logs, or prep a 30-second supervisor brief.',
        ),
      );
  }

  void toggleThemeMode() {
    _themeMode =
        _themeMode == ThemeMode.light ? ThemeMode.dark : ThemeMode.light;
    notifyListeners();
  }

  void enterDemoMode({UserRole role = UserRole.member}) {
    _isDemoMode = true;
    _isSignedIn = true;
    _authError = null;
    _activeRole = role == UserRole.admin ? UserRole.member : role;
    _loadSeedData();
    notifyListeners();
  }

  void switchRole(UserRole role) {
    final target = role == UserRole.admin ? UserRole.supervisor : role;
    if (_activeRole == target) return;
    _activeRole = target;
    final logs = visibleTimeLogs;
    if (logs.isNotEmpty) {
      _selectedTimeLogId = logs.first.id;
    }
    final refs = visibleReflections;
    if (refs.isNotEmpty) {
      _selectedReflectionId = refs.first.id;
    }
    _seedInitialCopilotGreeting();
    notifyListeners();
  }

  Future<bool> signInWithEmail({
    required String email,
    required String password,
  }) async {
    _isAuthLoading = true;
    _authError = null;
    notifyListeners();

    try {
      final profile = await _authService.signInWithEmail(
        email: email,
        password: password,
      );
      _isDemoMode = false;
      _isSignedIn = true;
      _activeRole = profile.role == UserRole.admin
          ? UserRole.supervisor
          : profile.role;
      final stored = await _firestoreService.fetchUserProfile(profile.id);
      final resolved = stored ?? profile;
      if (_activeRole == UserRole.supervisor) {
        _supervisorProfile = resolved;
      } else {
        _memberProfile = resolved;
      }
      await _hydrateFromFirestore(resolved);
      _seedInitialCopilotGreeting();
      return true;
    } catch (e) {
      _authError = e.toString().replaceFirst('Bad state: ', '');
      return false;
    } finally {
      _isAuthLoading = false;
      notifyListeners();
    }
  }

  Future<bool> registerWithEmail({
    required String firstName,
    required String lastName,
    required String email,
    required String password,
  }) async {
    _isAuthLoading = true;
    _authError = null;
    notifyListeners();

    try {
      final profile = await _authService.registerWithEmail(
        firstName: firstName,
        lastName: lastName,
        email: email,
        password: password,
      );
      _isDemoMode = false;
      _isSignedIn = true;
      _activeRole = UserRole.member;
      _memberProfile = profile;
      await _firestoreService.saveUserProfile(profile);
      await _hydrateFromFirestore(profile);
      _seedInitialCopilotGreeting();
      return true;
    } catch (e) {
      _authError = e.toString().replaceFirst('Bad state: ', '');
      return false;
    } finally {
      _isAuthLoading = false;
      notifyListeners();
    }
  }

  Future<void> _hydrateFromFirestore(UserProfile profile) async {
    try {
      final remotePlacements = await _firestoreService.fetchPlacements(
        userId: profile.id,
        role: profile.role,
      );
      if (remotePlacements.isNotEmpty) {
        _placements = remotePlacements;
      }
      final remoteLogs = await _firestoreService.fetchTimeLogs(
        userId: profile.id,
        role: profile.role,
      );
      if (remoteLogs.isNotEmpty) {
        _timeLogs = remoteLogs;
        _selectedTimeLogId = _timeLogs.first.id;
      }
      final remoteReflections = await _firestoreService.fetchReflections(
        userId: profile.id,
        role: profile.role,
      );
      if (remoteReflections.isNotEmpty) {
        _reflections = remoteReflections;
        _selectedReflectionId = _reflections.first.id;
      }
      final remoteModules = await _firestoreService.fetchLearningModules();
      if (remoteModules.isNotEmpty) {
        _learningModules = remoteModules;
      }
      final remoteAnnouncements = await _firestoreService.fetchAnnouncements();
      if (remoteAnnouncements.isNotEmpty) {
        _announcements = remoteAnnouncements;
      }
    } catch (_) {
      // Keep local seed fallback if Firestore collections are not seeded yet.
    }
  }

  Future<void> sendPasswordReset(String email) async {
    await _authService.sendPasswordReset(email);
  }

  Future<void> signOut() async {
    if (!_isDemoMode) {
      await _authService.signOut();
    }
    _isSignedIn = false;
    _isCopilotOpen = false;
    _authError = null;
    notifyListeners();
  }

  void updateProfile({
    String? firstName,
    String? lastName,
    String? pronouns,
    String? phone,
    bool? mfaEnabled,
    bool? demographicCompleted,
    String? demographicSummary,
  }) {
    final updated = currentUser.copyWith(
      firstName: firstName,
      lastName: lastName,
      pronouns: pronouns,
      phone: phone,
      mfaEnabled: mfaEnabled,
      demographicCompleted: demographicCompleted,
      demographicSummary: demographicSummary,
    );
    if (_activeRole == UserRole.supervisor) {
      _supervisorProfile = updated;
    } else {
      _memberProfile = updated;
    }
    if (!_isDemoMode) {
      _firestoreService.saveUserProfile(updated);
    }
    notifyListeners();
  }

  void approvePlacement(String placementId) {
    _placements = [
      for (final p in _placements)
        if (p.id == placementId) p.copyWith(status: 'approved') else p,
    ];
    notifyListeners();
  }

  void selectTimeLogPeriod(String id) {
    _selectedTimeLogId = id;
    notifyListeners();
  }

  void updateTimeLogEntry(
    String periodId,
    int entryIndex,
    TimeLogEntry updatedEntry,
  ) {
    _timeLogs = [
      for (final period in _timeLogs)
        if (period.id == periodId)
          period.copyWith(
            entries: [
              for (var i = 0; i < period.entries.length; i++)
                if (i == entryIndex) updatedEntry else period.entries[i],
            ],
          )
        else
          period,
    ];
    final saved = _timeLogs.firstWhere((p) => p.id == periodId);
    if (!_isDemoMode) {
      _firestoreService.saveTimeLogPeriod(saved);
    }
    notifyListeners();
  }

  bool copyPreviousWeekday(String periodId) {
    final periodIdx = _timeLogs.indexWhere((p) => p.id == periodId);
    if (periodIdx == -1) return false;
    final period = _timeLogs[periodIdx];

    TimeLogEntry? template;
    var lastPopulatedIndex = -1;
    for (var i = 0; i < period.entries.length; i++) {
      final entry = period.entries[i];
      if (!entry.isWeekend && entry.dailyTotal > 0) {
        template = entry;
        lastPopulatedIndex = i;
      }
    }
    if (template == null) return false;

    for (var i = lastPopulatedIndex + 1; i < period.entries.length; i++) {
      final target = period.entries[i];
      if (!target.isWeekend && target.dailyTotal == 0 && !target.isAbsent) {
        final copied = target.copyWith(
          placementHours: template.placementHours,
          fundraisingHours: template.fundraisingHours,
          projectHours: template.projectHours,
          serviceDayHours: template.serviceDayHours,
          trainingHours: template.trainingHours,
        );
        updateTimeLogEntry(periodId, i, copied);
        return true;
      }
    }
    return false;
  }

  void submitTimeLog(String periodId) {
    _timeLogs = [
      for (final period in _timeLogs)
        if (period.id == periodId)
          period.copyWith(status: 'submitted')
        else
          period,
    ];
    final saved = _timeLogs.firstWhere((p) => p.id == periodId);
    if (!_isDemoMode) {
      _firestoreService.saveTimeLogPeriod(saved);
    }
    notifyListeners();
  }

  void approveTimeLog(String periodId) {
    _timeLogs = [
      for (final period in _timeLogs)
        if (period.id == periodId)
          period.copyWith(status: 'approved')
        else
          period,
    ];
    final saved = _timeLogs.firstWhere((p) => p.id == periodId);
    if (!_isDemoMode) {
      _firestoreService.saveTimeLogPeriod(saved);
    }
    notifyListeners();
  }

  void selectReflection(String id) {
    _selectedReflectionId = id;
    notifyListeners();
  }

  void saveReflection(MonthlyReflection updated) {
    _reflections = [
      for (final r in _reflections)
        if (r.id == updated.id) updated else r,
    ];
    if (!_isDemoMode) {
      _firestoreService.saveReflection(updated);
    }
    notifyListeners();
  }

  void submitReflection(String id) {
    _reflections = [
      for (final r in _reflections)
        if (r.id == id)
          r.copyWith(status: 'submitted', submittedAt: DateTime.now())
        else
          r,
    ];
    final saved = _reflections.firstWhere((r) => r.id == id);
    if (!_isDemoMode) {
      _firestoreService.saveReflection(saved);
    }
    notifyListeners();
  }

  void approveReflection(String id, {String? feedback}) {
    _reflections = [
      for (final r in _reflections)
        if (r.id == id)
          r.copyWith(
            status: 'approved',
            approvedAt: DateTime.now(),
            supervisorFeedback:
                (feedback != null && feedback.trim().isNotEmpty)
                    ? feedback.trim()
                    : r.supervisorFeedback,
          )
        else
          r,
    ];
    final saved = _reflections.firstWhere((r) => r.id == id);
    if (!_isDemoMode) {
      _firestoreService.saveReflection(saved);
    }
    notifyListeners();
  }

  Future<SnapshotAttachment> uploadSnapshotAttachment(
    String reflectionId, {
    required String fileName,
    required Uint8List bytes,
    required String contentType,
  }) async {
    final attachment = await _storageService.uploadSnapshotMedia(
      userId: currentUser.id,
      fileName: fileName,
      bytes: bytes,
      contentType: contentType,
    );
    final reflection = _reflections.firstWhere((r) => r.id == reflectionId);
    saveReflection(
      reflection.copyWith(
        snapshotAttachments: [...reflection.snapshotAttachments, attachment],
      ),
    );
    return attachment;
  }

  void completeLesson(
    String moduleId,
    String lessonId, {
    String? reflectionNote,
  }) {
    _learningModules = [
      for (final module in _learningModules)
        if (module.id == moduleId)
          module.copyWith(
            lessons: [
              for (final lesson in module.lessons)
                if (lesson.id == lessonId)
                  lesson.copyWith(
                    completed: true,
                    userReflectionNote: reflectionNote ?? lesson.userReflectionNote,
                  )
                else
                  lesson,
            ],
          )
        else
          module,
    ];
    final updated = _learningModules.firstWhere((m) => m.id == moduleId);
    if (!_isDemoMode) {
      _firestoreService.saveLearningProgress(currentUser.id, updated);
    }
    notifyListeners();
  }

  bool syncModuleHoursToTimeLog(String moduleId) {
    final modIdx = _learningModules.indexWhere((m) => m.id == moduleId);
    if (modIdx == -1) return false;
    final module = _learningModules[modIdx];
    if (module.hoursSyncedToTimeLog) return false;

    final draftLogIdx = _timeLogs.indexWhere(
      (t) => t.memberId == _memberProfile.id && t.status == 'draft',
    );
    if (draftLogIdx == -1) return false;

    final draftLog = _timeLogs[draftLogIdx];
    var targetEntryIdx = draftLog.entries.lastIndexWhere(
      (e) => !e.isWeekend && e.dailyTotal > 0,
    );
    if (targetEntryIdx == -1) {
      targetEntryIdx = draftLog.entries.indexWhere((e) => !e.isWeekend);
    }
    if (targetEntryIdx == -1) return false;

    final entry = draftLog.entries[targetEntryIdx];
    final existingNote = entry.note?.trim() ?? '';
    final syncLabel = 'Synced E-Learning: ${module.title}';
    final updatedEntry = entry.copyWith(
      trainingHours: double.parse(
        (entry.trainingHours + module.durationHours).toStringAsFixed(2),
      ),
      note: existingNote.isEmpty ? syncLabel : '$existingNote • $syncLabel',
    );

    updateTimeLogEntry(draftLog.id, targetEntryIdx, updatedEntry);

    _learningModules = [
      for (final m in _learningModules)
        if (m.id == moduleId) m.copyWith(hoursSyncedToTimeLog: true) else m,
    ];
    if (!_isDemoMode) {
      _firestoreService.saveLearningProgress(
        currentUser.id,
        _learningModules[modIdx],
      );
    }
    notifyListeners();
    return true;
  }

  void setActiveModuleId(String? moduleId) {
    _activeModuleId = moduleId;
  }

  void toggleCopilot() {
    _isCopilotOpen = !_isCopilotOpen;
    notifyListeners();
  }

  void closeCopilot() {
    if (!_isCopilotOpen) return;
    _isCopilotOpen = false;
    notifyListeners();
  }

  Future<void> openCopilotWithPrompt(
    String prompt, {
    String? moduleId,
  }) async {
    _isCopilotOpen = true;
    if (moduleId != null) {
      _activeModuleId = moduleId;
    }
    notifyListeners();
    await sendCopilotMessage(prompt);
  }

  Future<void> sendCopilotMessage(String prompt) async {
    final trimmed = prompt.trim();
    if (trimmed.isEmpty) return;

    _copilotMessages.add(
      CopilotMessage(
        id: 'u-${DateTime.now().microsecondsSinceEpoch}',
        isUser: true,
        text: trimmed,
        timestamp: DateTime.now(),
      ),
    );
    _isCopilotLoading = true;
    notifyListeners();

    final reply = await _copilotService.generateResponse(
      userPrompt: trimmed,
      activeRole: _activeRole,
      currentUser: currentUser,
      activePlacement: primaryMemberPlacement,
      activeTimeLog: selectedTimeLog,
      activeReflection: selectedReflection,
      activeModule:
          _activeModuleId != null ? moduleById(_activeModuleId!) : null,
      forceDemoFallback: _isDemoMode,
    );

    _copilotMessages.add(
      CopilotMessage(
        id: 'a-${DateTime.now().microsecondsSinceEpoch}',
        isUser: false,
        text: reply,
        isDraft: reply.contains('Draft') || reply.contains('Brief'),
        timestamp: DateTime.now(),
      ),
    );
    _isCopilotLoading = false;
    notifyListeners();
  }

  void clearCopilotHistory() {
    _seedInitialCopilotGreeting();
    notifyListeners();
  }
}

class AppStateScope extends InheritedNotifier<AppState> {
  const AppStateScope({
    super.key,
    required AppState state,
    required super.child,
  }) : super(notifier: state);

  static AppState of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppStateScope>();
    assert(scope != null, 'No AppStateScope found in widget tree');
    return scope!.notifier!;
  }

  static AppState read(BuildContext context) {
    final element =
        context.getElementForInheritedWidgetOfExactType<AppStateScope>();
    final scope = element?.widget as AppStateScope?;
    assert(scope != null, 'No AppStateScope found in widget tree');
    return scope!.notifier!;
  }
}
