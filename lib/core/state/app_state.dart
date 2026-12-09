import 'dart:async';
import 'dart:typed_data';

import 'package:firebase_auth/firebase_auth.dart';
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
    _loadSeedData(DemoPersona.highSchool);
    _initAuthListener();
  }

  final AuthService _authService;
  final FirestoreService _firestoreService;
  final StorageService _storageService;
  final AiCopilotService _copilotService;
  StreamSubscription<User?>? _authSub;

  bool _isSignedIn = false;
  bool _isDemoMode = true;
  bool _isAuthLoading = false;
  bool _isGeneratingArtifact = false;
  bool _offlinePersistenceEnabled = false;
  String? _authError;
  ThemeMode _themeMode = ThemeMode.light;
  DemoPersona _demoPersona = DemoPersona.highSchool;

  void _initAuthListener() {
    if (!_authService.isFirebaseReady) return;
    _authSub = _authService.authStateChanges.listen((user) {
      if (user != null) {
        if ((!_isSignedIn || _isDemoMode) && !_isAuthLoading) {
          unawaited(_restoreSessionForUser(user));
        }
      } else if (_isSignedIn && !_isDemoMode) {
        _isSignedIn = false;
        _isCopilotOpen = false;
        _authError = null;
        notifyListeners();
      }
    });
    final existing = _authService.currentFirebaseUser;
    if (existing != null) {
      unawaited(_restoreSessionForUser(existing));
    }
  }

  Future<void> _restoreSessionForUser(User user) async {
    _isAuthLoading = true;
    notifyListeners();
    try {
      final profile = await _authService.buildProfileFromUser(user);
      await _finishLiveSignIn(profile);
    } catch (e) {
      _authError = e.toString().replaceFirst('Bad state: ', '');
    } finally {
      _isAuthLoading = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _authSub?.cancel();
    super.dispose();
  }

  UserProfile _currentUser = SeedData.bundleFor(DemoPersona.highSchool).profile;
  List<ServiceProject> _projects = [];
  List<MilestoneCheckIn> _checkIns = [];
  List<CareerArtifactDraft> _artifacts = [];
  String _selectedProjectId = '';

  bool _isCopilotOpen = false;
  bool _isCopilotLoading = false;
  final List<CopilotMessage> _copilotMessages = [];

  // Getters
  bool get isSignedIn => _isSignedIn;
  bool get isDemoMode => _isDemoMode;
  bool get isFirebaseConfigured => _authService.isFirebaseReady;
  bool get isAuthLoading => _isAuthLoading;
  bool get isGeneratingArtifact => _isGeneratingArtifact;
  String? get authError => _authError;
  ThemeMode get themeMode => _themeMode;
  DemoPersona get demoPersona => _demoPersona;
  UserProfile get currentUser => _currentUser;
  bool get offlinePersistenceEnabled => _offlinePersistenceEnabled;
  String? get lastAiNotice => _copilotService.lastFallbackNotice;

  List<ServiceProject> get projects => List.unmodifiable(_projects);
  List<MilestoneCheckIn> get checkIns => List.unmodifiable(_checkIns);
  List<CareerArtifactDraft> get artifacts => List.unmodifiable(_artifacts);

  bool get isCopilotOpen => _isCopilotOpen;
  bool get isCopilotLoading => _isCopilotLoading;
  bool get isLiveAiActive => !_isDemoMode && _copilotService.isLiveAiAvailable;
  List<CopilotMessage> get copilotMessages =>
      List.unmodifiable(_copilotMessages);

  ServiceProject? get activeProject {
    if (_projects.isEmpty) return null;
    for (final p in _projects) {
      if (p.id == _selectedProjectId) return p;
    }
    for (final p in _projects) {
      if (p.status == 'active') return p;
    }
    return _projects.first;
  }

  ServiceProject? projectById(String id) {
    for (final p in _projects) {
      if (p.id == id) return p;
    }
    return null;
  }

  List<MilestoneCheckIn> checkInsForProject(String projectId) =>
      _checkIns.where((c) => c.projectId == projectId).toList();

  double totalHoursForProject(String projectId) {
    return checkInsForProject(projectId).fold<double>(
      0,
      (acc, c) => acc + c.hoursLogged,
    );
  }

  double hoursByCategory(String projectId, String category) {
    return checkInsForProject(projectId)
        .where((c) => c.category == category)
        .fold<double>(0, (acc, c) => acc + c.hoursLogged);
  }

  CareerArtifactDraft? artifactByType(String type, {String? projectId}) {
    final targetProj = projectId ?? activeProject?.id;
    for (final item in _artifacts) {
      if (item.type == type &&
          (targetProj == null || item.projectId == targetProj)) {
        return item;
      }
    }
    return null;
  }

  void _loadSeedData(DemoPersona persona) {
    _demoPersona = persona;
    final bundle = SeedData.bundleFor(persona);
    _currentUser = bundle.profile;
    _projects = bundle.projects;
    _checkIns = bundle.checkIns;
    _artifacts = bundle.artifacts;
    _selectedProjectId = _projects.isNotEmpty ? _projects.first.id : '';
    _seedInitialCopilotGreeting();
  }

  void _seedInitialCopilotGreeting() {
    final proj = activeProject;
    _copilotMessages
      ..clear()
      ..add(
        CopilotMessage(
          id: 'msg-welcome',
          isUser: false,
          timestamp: DateTime.now(),
          text:
              'Hey ${_currentUser.firstName}! I’m your TSP Writing & Artifact Coach. '
              '${proj != null ? 'Active project: "${proj.title}". ' : ''}'
              'Generate Resume Bullets, Common App / Essay drafts, or a Verified Civic Portfolio directly from your logged scope, Concept Cards, and check-ins.',
        ),
      );
  }

  void toggleThemeMode() {
    _themeMode =
        _themeMode == ThemeMode.light ? ThemeMode.dark : ThemeMode.light;
    notifyListeners();
  }

  void enterDemoMode({DemoPersona persona = DemoPersona.highSchool}) {
    _isDemoMode = true;
    _isSignedIn = true;
    _authError = null;
    _loadSeedData(persona);
    notifyListeners();
  }

  void switchDemoPersona(DemoPersona persona) {
    if (!_isDemoMode || _demoPersona == persona) return;
    _loadSeedData(persona);
    notifyListeners();
  }

  Future<bool> setOfflinePersistence(bool enabled) async {
    _offlinePersistenceEnabled = enabled;
    _currentUser = _currentUser.copyWith(offlinePersistenceEnabled: enabled);
    var appliedNow = true;
    if (_firestoreService.isFirebaseReady) {
      appliedNow = await _firestoreService.configureOfflinePersistence(enabled);
    }
    if (!_isDemoMode && _isSignedIn) {
      await _firestoreService.saveUserProfile(_currentUser);
    }
    notifyListeners();
    return appliedNow;
  }

  Future<bool> signInWithEmail({
    required String email,
    required String password,
  }) async {
    return _runAuth(() async {
      final profile = await _authService.signInWithEmail(
        email: email,
        password: password,
      );
      await _finishLiveSignIn(profile);
    });
  }

  Future<bool> registerWithEmail({
    required String firstName,
    required String lastName,
    required String email,
    required String password,
  }) async {
    return _runAuth(() async {
      final profile = await _authService.registerWithEmail(
        firstName: firstName,
        lastName: lastName,
        email: email,
        password: password,
      );
      _isDemoMode = false;
      _isSignedIn = true;
      _currentUser = profile.copyWith(
        offlinePersistenceEnabled: _currentUser.offlinePersistenceEnabled,
      );
      _firestoreService.configureOfflinePersistence(
        _currentUser.offlinePersistenceEnabled,
      );
      await _firestoreService.saveUserProfile(_currentUser);
      await _hydrateFromFirestore(_currentUser);
      _seedInitialCopilotGreeting();
    });
  }

  Future<bool> signInWithGoogle() async {
    return _runAuth(() async {
      final profile = await _authService.signInWithGoogle();
      await _finishLiveSignIn(profile);
    });
  }

  Future<bool> _runAuth(Future<void> Function() action) async {
    _isAuthLoading = true;
    _authError = null;
    notifyListeners();

    try {
      await action();
      return true;
    } catch (e) {
      _authError = e.toString().replaceFirst('Bad state: ', '');
      return false;
    } finally {
      _isAuthLoading = false;
      notifyListeners();
    }
  }

  Future<void> _finishLiveSignIn(UserProfile profile) async {
    _isDemoMode = false;
    _isSignedIn = true;
    final desiredOffline = _offlinePersistenceEnabled;
    await _firestoreService.configureOfflinePersistence(desiredOffline);
    final stored = await _firestoreService.fetchUserProfile(profile.id);
    _currentUser = (stored ?? profile).copyWith(
      offlinePersistenceEnabled: desiredOffline,
    );
    if (stored == null) {
      await _firestoreService.saveUserProfile(_currentUser);
    }
    await _hydrateFromFirestore(_currentUser);
    _seedInitialCopilotGreeting();
  }

  Future<void> _hydrateFromFirestore(UserProfile profile) async {
    try {
      final remoteProjects = await _firestoreService.fetchProjects(profile.id);
      _projects = remoteProjects;
      _selectedProjectId = _projects.isNotEmpty ? _projects.first.id : '';

      final remoteCheckIns = await _firestoreService.fetchCheckIns(profile.id);
      _checkIns = remoteCheckIns;

      final remoteArtifacts =
          await _firestoreService.fetchArtifacts(profile.id);
      _artifacts = remoteArtifacts;
    } catch (_) {
      // Keep empty/clean list if Firestore has no documents yet.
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
    int? age,
    String? serviceTrack,
    String? targetTransitionYear,
    String? careerCollegeGoals,
    bool? mfaEnabled,
    bool? demographicCompleted,
    String? demographicSummary,
  }) {
    _currentUser = _currentUser.copyWith(
      firstName: firstName,
      lastName: lastName,
      pronouns: pronouns,
      age: age,
      serviceTrack: serviceTrack,
      targetTransitionYear: targetTransitionYear,
      careerCollegeGoals: careerCollegeGoals,
      mfaEnabled: mfaEnabled,
      demographicCompleted: demographicCompleted,
      demographicSummary: demographicSummary,
    );
    if (!_isDemoMode) {
      _firestoreService.saveUserProfile(_currentUser);
    }
    notifyListeners();
  }

  void selectProject(String projectId) {
    _selectedProjectId = projectId;
    notifyListeners();
  }

  void createProject(ServiceProject project) {
    _projects = [project, ..._projects];
    _selectedProjectId = project.id;
    if (!_isDemoMode) {
      _firestoreService.saveProject(project);
    }
    notifyListeners();
  }

  void updateProject(ServiceProject updated) {
    final stamped = updated.copyWith(updatedAt: DateTime.now());
    _projects = [
      for (final p in _projects)
        if (p.id == stamped.id) stamped else p,
    ];
    if (!_isDemoMode) {
      _firestoreService.saveProject(stamped);
    }
    notifyListeners();
  }

  void saveProjectConceptResponse(
    String projectId,
    String conceptId,
    Map<String, String> responses,
  ) {
    final target = projectById(projectId);
    if (target == null) return;
    final nextMap = Map<String, Map<String, String>>.from(
      target.conceptResponses,
    );
    nextMap[conceptId] = Map<String, String>.from(responses);
    updateProject(target.copyWith(conceptResponses: nextMap));
  }

  void logMilestoneCheckIn(MilestoneCheckIn checkIn) {
    _checkIns = [checkIn, ..._checkIns];
    if (!_isDemoMode) {
      _firestoreService.saveCheckIn(checkIn);
    }

    if (checkIn.milestoneId != null && checkIn.milestoneDelta != 0) {
      final project = projectById(checkIn.projectId);
      if (project != null) {
        final nextMilestones = [
          for (final m in project.milestones)
            if (m.id == checkIn.milestoneId)
              m.copyWith(
                currentCount: (m.currentCount + checkIn.milestoneDelta)
                    .clamp(0, m.targetCount * 2),
              )
            else
              m,
        ];
        updateProject(project.copyWith(milestones: nextMilestones));
        return;
      }
    }
    notifyListeners();
  }

  void deleteCheckIn(String checkInId) {
    _checkIns = _checkIns.where((c) => c.id != checkInId).toList();
    if (!_isDemoMode) {
      _firestoreService.deleteCheckIn(checkInId);
    }
    notifyListeners();
  }

  Future<CheckInAttachment> uploadCheckInMedia({
    required String fileName,
    required Uint8List bytes,
    required String contentType,
  }) async {
    return _storageService.uploadCheckInMedia(
      userId: _currentUser.id,
      fileName: fileName,
      bytes: bytes,
      contentType: contentType,
    );
  }

  void saveArtifact(CareerArtifactDraft draft) {
    final stamped = draft.copyWith(updatedAt: DateTime.now());
    final exists = _artifacts.any((a) => a.id == stamped.id);
    if (exists) {
      _artifacts = [
        for (final a in _artifacts)
          if (a.id == stamped.id) stamped else a,
      ];
    } else {
      _artifacts = [stamped, ..._artifacts];
    }
    if (!_isDemoMode) {
      _firestoreService.saveArtifact(stamped);
    }
    notifyListeners();
  }

  Future<CareerArtifactDraft> generateArtifact(
    String type, {
    bool useAi = true,
  }) async {
    final project = activeProject;
    final projectCheckIns = project != null
        ? checkInsForProject(project.id)
        : _checkIns;

    _isGeneratingArtifact = true;
    notifyListeners();

    try {
      String title = 'Verified Civic Portfolio Summary';
      String commonAppSummary = '';
      String content = '';

      if (type == 'resume_bullets') {
        title = 'Service-to-Career Resume Bullets';
        content = await _copilotService.generateResumeBullets(
          user: _currentUser,
          project: project,
          checkIns: projectCheckIns,
          forceDemoFallback: _isDemoMode || !useAi,
        );
      } else if (type == 'college_essay') {
        title = 'Common App Activity & Supplemental Narrative';
        final generated = await _copilotService.generateCollegeEssayDraft(
          user: _currentUser,
          project: project,
          checkIns: projectCheckIns,
          forceDemoFallback: _isDemoMode || !useAi,
        );
        commonAppSummary = generated.commonAppSummary;
        content = generated.essayDraft;
      } else {
        content = await _copilotService.generateVerifiedPortfolioSummary(
          user: _currentUser,
          project: project,
          checkIns: projectCheckIns,
        );
      }

      final existing = artifactByType(type, projectId: project?.id);
      final draft = (existing ??
              CareerArtifactDraft(
                id: 'art-${project?.id ?? 'default'}-$type',
                userId: _currentUser.id,
                projectId: project?.id ?? '',
                type: type,
                title: title,
                commonAppSummary: commonAppSummary,
                content: content,
                updatedAt: DateTime.now(),
              ))
          .copyWith(
        title: title,
        commonAppSummary: commonAppSummary.isNotEmpty
            ? commonAppSummary
            : existing?.commonAppSummary ?? '',
        content: content,
        updatedAt: DateTime.now(),
        isAiAssisted: useAi,
      );
      saveArtifact(draft);
      return draft;
    } finally {
      _isGeneratingArtifact = false;
      notifyListeners();
    }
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

  Future<void> openCopilotWithPrompt(String prompt) async {
    _isCopilotOpen = true;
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

    final project = activeProject;
    final projectCheckIns = project != null
        ? checkInsForProject(project.id)
        : _checkIns;

    final reply = await _copilotService.generateCoachingReply(
      userPrompt: trimmed,
      user: _currentUser,
      project: project,
      checkIns: projectCheckIns,
      forceDemoFallback: _isDemoMode,
    );

    _copilotMessages.add(
      CopilotMessage(
        id: 'a-${DateTime.now().microsecondsSinceEpoch}',
        isUser: false,
        text: reply,
        isDraft: reply.contains('Draft'),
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
