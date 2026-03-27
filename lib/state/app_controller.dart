import 'package:flutter/foundation.dart';

import '../data/models/app_models.dart';
import '../data/services/app_service.dart';

class AppController extends ChangeNotifier {
  AppController({
    required AppService service,
    required AppService liveService,
  })  : _service = service,
        _liveService = liveService;

  final AppService _service;
  final AppService _liveService;

  bool _initialized = false;
  bool get initialized => _initialized;

  late List<LanguageOption> languages;
  late List<DemoCredential> demoCredentials;
  late ProfileData profile;
  late List<MetricValue> quickStats;
  late List<SearchSuggestion> searchSuggestions;
  late List<ProgressPoint> homeProgress;
  late List<Decree> decrees;
  late List<Decree> recommendedDecrees;
  late List<ExamDefinition> exams;
  late List<CertificateRecord> certificates;
  late List<AppNotification> notifications;
  late Map<String, bool> notificationSettings;
  late DecreeUploadDashboardData decreeUploadDashboard;
  late InspectionDashboardData inspectionDashboard;
  late SystemAdminData systemAdminData;

  AppUser? user;
  String selectedLanguage = 'pashto';
  final Set<String> registeredExamIds = <String>{'2'};

  Future<void> initialize() async {
    final data = await _service.loadBootstrap();
    languages = List<LanguageOption>.from(data.languages);
    demoCredentials = List<DemoCredential>.from(data.demoCredentials);
    profile = data.profile;
    quickStats = List<MetricValue>.from(data.quickStats);
    searchSuggestions = List<SearchSuggestion>.from(data.searchSuggestions);
    homeProgress = List<ProgressPoint>.from(data.homeProgress);
    decrees = List<Decree>.from(data.decrees);
    recommendedDecrees = List<Decree>.from(data.recommendedDecrees);
    exams = List<ExamDefinition>.from(data.exams);
    certificates = List<CertificateRecord>.from(data.certificates);
    notifications = List<AppNotification>.from(data.notifications);
    notificationSettings = Map<String, bool>.from(data.notificationSettings);
    decreeUploadDashboard = data.decreeUploadDashboard;
    inspectionDashboard = data.inspectionDashboard;
    systemAdminData = data.systemAdminData;
    _initialized = true;
    notifyListeners();
  }

  int get unreadNotificationCount =>
      notifications.where((notification) => !notification.read).length;

  List<ExamDefinition> get upcomingExams =>
      exams.where((exam) => exam.status != ExamStatus.completed).toList();

  Future<AuthResult> login({
    required String phone,
    required String password,
    bool useLiveApi = false,
  }) async {
    final result = await (useLiveApi ? _liveService : _service).login(
      phone: phone,
      password: password,
    );
    if (result.success) {
      user = result.user;
      notifyListeners();
    }
    return result;
  }

  Future<VerificationResult> verifyOtp({
    required String phone,
    required String code,
    required String name,
  }) async {
    final result = await _service.verifyOtp(
      phone: phone,
      code: code,
      name: name,
    );
    if (result.success) {
      user = result.user;
      notifyListeners();
    }
    return result;
  }

  Future<void> registerPublicUser({
    required String name,
    required String phone,
  }) async {
    user = await _service.registerPublicUser(name: name, phone: phone);
    notifyListeners();
  }

  void selectLanguage(String code) {
    selectedLanguage = code;
    notifyListeners();
  }

  void logout() {
    user = null;
    notifyListeners();
  }

  Decree? decreeById(String id) {
    for (final decree in decrees) {
      if (decree.id == id) return decree;
    }
    return null;
  }

  ExamDefinition? examById(String id) {
    for (final exam in exams) {
      if (exam.id == id) return exam;
    }
    return null;
  }

  CertificateRecord? certificateById(String id) {
    for (final certificate in certificates) {
      if (certificate.id == id) return certificate;
    }
    return null;
  }

  void toggleDecreeBookmark(String decreeId) {
    decrees = decrees
        .map(
          (decree) => decree.id == decreeId
              ? decree.copyWith(bookmarked: !decree.bookmarked)
              : decree,
        )
        .toList();
    recommendedDecrees = recommendedDecrees
        .map(
          (decree) => decree.id == decreeId
              ? decree.copyWith(bookmarked: !decree.bookmarked)
              : decree,
        )
        .toList();
    notifyListeners();
  }

  void markNotificationRead(String notificationId) {
    notifications = notifications
        .map(
          (notification) => notification.id == notificationId
              ? notification.copyWith(read: true)
              : notification,
        )
        .toList();
    notifyListeners();
  }

  void markAllNotificationsRead() {
    notifications = notifications
        .map((notification) => notification.copyWith(read: true))
        .toList();
    notifyListeners();
  }

  void registerExam(String examId) {
    registeredExamIds.add(examId);
    notifyListeners();
  }

  Future<ExamSubmissionResult> submitExam({
    required ExamDefinition exam,
    required Map<String, dynamic> answers,
  }) {
    return _service.submitExam(exam: exam, answers: answers);
  }

  Future<CertificateRecord?> verifyCertificate(String certificateId) {
    return _service.verifyCertificate(certificateId);
  }

  void updateProfile(ProfileData nextProfile) {
    profile = nextProfile;
    user = user?.copyWith(name: nextProfile.name);
    notifyListeners();
  }

  void updateNotificationSetting(String key, bool value) {
    notificationSettings[key] = value;
    notifyListeners();
  }
}
