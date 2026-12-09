import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../models/models.dart';
import '../../services/artifact_builder_service.dart';
import '../../services/auth_service.dart';
import '../../services/firestore_service.dart';
import '../../services/seed_data.dart';

class AppState extends ChangeNotifier {
  AppState({
    AuthService? authService,
    FirestoreService? firestoreService,
    ArtifactBuilderService? artifactBuilder,
  })  : _authService = authService ?? AuthService(),
        _firestoreService = firestoreService ?? FirestoreService(),
        _artifactBuilder = artifactBuilder ?? const ArtifactBuilderService() {
    _loadSeedData();
    _initAuthListener();
  }

  final AuthService _authService;
  final FirestoreService _firestoreService;
  final ArtifactBuilderService _artifactBuilder;
  StreamSubscription<User?>? _authSub;

  bool _isSignedIn = false;
  bool _isDemoMode = true;
  bool _isAuthLoading = false;
  String? _authError;

  UserProfile _currentUser = SeedData.highSchoolSample().profile;
  List<ServiceProject> _projects = [];
  List<MilestoneCheckIn> _checkIns = [];
  List<CareerArtifactDraft> _artifacts = [];
  List<VerificationRequest> _verifications = [];
  String _selectedProjectId = '';

  void _initAuthListener() {
    if (!_authService.isFirebaseReady) return;
    _authSub = _authService.authStateChanges.listen((user) {
      if (user != null) {
        if ((!_isSignedIn || _isDemoMode) && !_isAuthLoading) {
          unawaited(_restoreSessionForUser(user));
        }
      } else if (_isSignedIn && !_isDemoMode) {
        _isSignedIn = false;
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

  // Getters
  bool get isSignedIn => _isSignedIn;
  bool get isDemoMode => _isDemoMode;
  bool get isFirebaseConfigured => _authService.isFirebaseReady;
  bool get isAuthLoading => _isAuthLoading;
  String? get authError => _authError;
  UserProfile get currentUser => _currentUser;

  List<ServiceProject> get projects => List.unmodifiable(_projects);
  List<MilestoneCheckIn> get checkIns => List.unmodifiable(_checkIns);
  List<CareerArtifactDraft> get artifacts => List.unmodifiable(_artifacts);
  List<VerificationRequest> get verifications =>
      List.unmodifiable(_verifications);

  List<VerificationRequest> verificationsForProject(String projectId) =>
      _verifications.where((v) => v.projectId == projectId).toList();

  VerificationRequest? latestVerificationForRole(
    String projectId,
    String roleType,
  ) {
    final matching = _verifications
        .where((v) => v.projectId == projectId && v.verifierRoleType == roleType)
        .toList();
    if (matching.isEmpty) return null;
    matching.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return matching.first;
  }

  VerificationRequest? localVerificationByToken(String tokenId) {
    final target = tokenId.trim();
    for (final v in _verifications) {
      if (v.id == target) return v;
    }
    return null;
  }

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

  void _loadSeedData() {
    final bundle = SeedData.highSchoolSample();
    _currentUser = bundle.profile;
    _projects = bundle.projects;
    _checkIns = bundle.checkIns;
    _artifacts = bundle.artifacts;
    _verifications = [];
    _selectedProjectId = _projects.isNotEmpty ? _projects.first.id : '';
  }

  void enterDemoMode() {
    _isDemoMode = true;
    _isSignedIn = true;
    _authError = null;
    _loadSeedData();
    notifyListeners();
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
      _currentUser = profile;
      await _firestoreService.saveUserProfile(_currentUser);
      await _hydrateFromFirestore(_currentUser);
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
    final stored = await _firestoreService.fetchUserProfile(profile.id);
    _currentUser = stored ?? profile;
    if (stored == null) {
      await _firestoreService.saveUserProfile(_currentUser);
    }
    await _hydrateFromFirestore(_currentUser);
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

      final remoteVerifications =
          await _firestoreService.fetchVerifications(profile.id);
      _verifications = remoteVerifications;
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
    final merged = Map<String, String>.from(nextMap[conceptId] ?? const {});
    merged.addAll(responses);
    nextMap[conceptId] = merged;
    updateProject(target.copyWith(conceptResponses: nextMap));
  }

  void addProjectAsset(String projectId, CommunityAsset asset) {
    final target = projectById(projectId);
    if (target == null) return;
    updateProject(
      target.copyWith(mappedAssets: [...target.mappedAssets, asset]),
    );
  }

  void removeProjectAsset(String projectId, String assetId) {
    final target = projectById(projectId);
    if (target == null) return;
    updateProject(
      target.copyWith(
        mappedAssets: target.mappedAssets.where((a) => a.id != assetId).toList(),
      ),
    );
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

  CareerArtifactDraft buildArtifact(String type) {
    final project = activeProject;
    final projectCheckIns = project != null
        ? checkInsForProject(project.id)
        : _checkIns;

    String title = 'Verified High School Service Summary';
    String commonAppSummary = '';
    String content = '';

    if (type == 'resume_bullets') {
      title = 'Service-to-Career Resume Bullets';
      content = _artifactBuilder.buildResumeBullets(
        _currentUser,
        project,
        projectCheckIns,
      );
    } else if (type == 'college_essay') {
      title = 'Common App Activity & Reflection Outline';
      final scaffold = _artifactBuilder.buildCommonAppAndEssayScaffold(
        _currentUser,
        project,
        projectCheckIns,
      );
      commonAppSummary = scaffold.commonApp150;
      content = scaffold.essayScaffold;
    } else if (type == 'steward_handoff') {
      title = 'Community Steward Handoff Brief';
      content = _artifactBuilder.buildStewardHandoffBrief(
        _currentUser,
        project,
        projectCheckIns,
      );
    } else {
      content = _artifactBuilder.buildVerifiedPortfolioSummary(
        _currentUser,
        project,
        projectCheckIns,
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
              isAiAssisted: false,
            ))
        .copyWith(
      title: title,
      commonAppSummary: commonAppSummary.isNotEmpty
          ? commonAppSummary
          : existing?.commonAppSummary ?? '',
      content: content,
      updatedAt: DateTime.now(),
      isAiAssisted: false,
    );
    saveArtifact(draft);
    return draft;
  }

  Future<VerificationRequest> createVerificationRequest({
    required ServiceProject project,
    required String verifierRoleType,
    required String verifierName,
    String verifierTitle = '',
    String verifierOrg = '',
    String verifierEmail = '',
  }) async {
    final projectCheckIns = checkInsForProject(project.id);
    final totalHours =
        projectCheckIns.fold<double>(0, (acc, c) => acc + c.hoursLogged);

    final categoryTotals = <String, double>{};
    for (final c in projectCheckIns) {
      final cat = c.category.trim().isNotEmpty ? c.category.trim() : 'General';
      categoryTotals[cat] = (categoryTotals[cat] ?? 0) + c.hoursLogged;
    }

    final evidence = projectCheckIns
        .map((c) => c.evidenceNote.trim())
        .where((note) => note.isNotEmpty)
        .take(10)
        .toList();

    final now = DateTime.now();
    final request = VerificationRequest(
      id: VerificationRequest.generateToken(),
      userId: _currentUser.id,
      projectId: project.id,
      verifierRoleType: verifierRoleType,
      verifierName: verifierName.trim(),
      verifierTitle: verifierTitle.trim(),
      verifierOrg: verifierOrg.trim(),
      verifierEmail: verifierEmail.trim(),
      status: VerificationRequest.statusPending,
      studentName: _currentUser.fullName,
      serviceTrack: _currentUser.serviceTrack,
      projectTitle: project.title,
      partnerOrg: project.partnerOrg,
      dateRange:
          '${DateFormat.yMMMd().format(project.startDate)} – ${DateFormat.yMMMd().format(project.endDate)}',
      snapshotTotalHours: totalHours,
      hoursByCategory: categoryTotals,
      completedStages: project.completedStageLabels,
      mappedAssetCount: project.mappedAssets.length,
      handoffPlanSummary: project.handoffPlan.trim(),
      evidenceHighlights: evidence,
      signedName: '',
      endorsementNote: '',
      verifiedAt: null,
      createdAt: now,
      expiresAt: now.add(const Duration(days: 30)),
    );

    _verifications = [request, ..._verifications];
    if (!_isDemoMode) {
      await _firestoreService.createVerificationRequest(request);
    }
    notifyListeners();
    return request;
  }

  /// Resolves a verification token, checking local state first (covers Sample
  /// High School Preview / widget tests) before querying public Firestore doc.
  Future<VerificationRequest?> fetchVerificationByToken(String tokenId) async {
    final local = localVerificationByToken(tokenId);
    if (local != null) return local;
    return _firestoreService.fetchVerificationByToken(tokenId);
  }

  Future<VerificationRequest> completeVerificationSignOff({
    required VerificationRequest request,
    required String signedName,
    required String endorsementNote,
  }) async {
    if (request.isExpired) {
      throw StateError('This verification link has expired.');
    }
    if (!request.isPending) {
      throw StateError('This verification request has already been signed.');
    }
    if (signedName.trim().isEmpty) {
      throw StateError('Please enter your full name as an electronic signature.');
    }

    final verifiedAt = DateTime.now();
    final isLocalOnly =
        _isDemoMode && _verifications.any((v) => v.id == request.id);
    if (!isLocalOnly) {
      await _firestoreService.submitVerificationSignOff(
        tokenId: request.id,
        signedName: signedName,
        endorsementNote: endorsementNote,
        verifiedAt: verifiedAt,
      );
    }

    final updated = request.copyWith(
      status: VerificationRequest.statusVerified,
      signedName: signedName.trim(),
      endorsementNote: endorsementNote.trim(),
      verifiedAt: verifiedAt,
    );

    if (_verifications.any((v) => v.id == updated.id)) {
      _verifications = [
        for (final v in _verifications)
          if (v.id == updated.id) updated else v,
      ];
      notifyListeners();
    }
    return updated;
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
