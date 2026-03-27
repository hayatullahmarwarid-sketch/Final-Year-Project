import 'package:http/http.dart' as http;

import '../../app/routes.dart';
import '../models/app_models.dart';
import 'api_client.dart';

abstract class AppService {
  Future<AppBootstrapData> loadBootstrap();
  Future<AuthResult> login({required String phone, required String password});
  Future<VerificationResult> verifyOtp({
    required String phone,
    required String code,
    required String name,
  });
  Future<AppUser> registerPublicUser({
    required String name,
    required String phone,
  });
  Future<ExamSubmissionResult> submitExam({
    required ExamDefinition exam,
    required Map<String, dynamic> answers,
  });
  Future<CertificateRecord?> verifyCertificate(String certificateId);
}

class HttpAppService implements AppService {
  HttpAppService({
    required String baseUrl,
    ApiClient? apiClient,
    http.Client? httpClient,
  }) : _api = apiClient ?? ApiClient(baseUrl: baseUrl, httpClient: httpClient);

  final ApiClient _api;
  final MockAppService _fallback = const MockAppService();

  @override
  Future<AppBootstrapData> loadBootstrap() async {
    await _api.getJson('/bootstrap');
    return _fallback.loadBootstrap();
  }

  @override
  Future<AuthResult> login({
    required String phone,
    required String password,
  }) async {
    final payload = await _api.postJson('/auth/login', {
      'phone': phone,
      'password': password,
    });
    final user = payload['user'];
    return AuthResult(
      success: payload['success'] == true,
      route: payload['route'] as String?,
      error: payload['error'] as String?,
      user: user is Map<String, dynamic> ? _userFromMap(user) : null,
    );
  }

  @override
  Future<VerificationResult> verifyOtp({
    required String phone,
    required String code,
    required String name,
  }) async {
    final payload = await _api.postJson('/auth/verify-otp', {
      'phone': phone,
      'code': code,
      'name': name,
    });
    final user = payload['user'];
    return VerificationResult(
      success: payload['success'] == true,
      message: (payload['message'] as String?) ?? 'Verification complete.',
      user: user is Map<String, dynamic> ? _userFromMap(user) : null,
    );
  }

  @override
  Future<AppUser> registerPublicUser({
    required String name,
    required String phone,
  }) async {
    final payload = await _api.postJson('/auth/register', {
      'name': name,
      'phone': phone,
    });
    final user = payload['user'];
    return user is Map<String, dynamic>
        ? _userFromMap(user)
        : AppUser(name: name, phone: phone, role: UserRole.publicUser);
  }

  @override
  Future<ExamSubmissionResult> submitExam({
    required ExamDefinition exam,
    required Map<String, dynamic> answers,
  }) async {
    final payload = await _api.postJson('/exams/${exam.id}/submit', {'answers': answers});
    final result = payload['result'];
    return result is Map<String, dynamic>
        ? _submissionFromMap(result, exam)
        : _evaluateSubmission(exam: exam, answers: answers);
  }

  @override
  Future<CertificateRecord?> verifyCertificate(String certificateId) async {
    final payload = await _api.getJson('/certificates/$certificateId/verify');
    final certificate = payload['certificate'];
    return certificate is Map<String, dynamic> ? _certificateFromMap(certificate) : null;
  }

  AppUser _userFromMap(Map<String, dynamic> map) {
    return AppUser(
      name: (map['name'] as String?) ?? 'Generated User',
      phone: (map['phone'] as String?) ?? '',
      role: _roleFromString(map['role'] as String?),
    );
  }

  ExamSubmissionResult _submissionFromMap(Map<String, dynamic> map, ExamDefinition exam) {
    final total = (map['totalQuestions'] as num?)?.round() ?? exam.totalQuestions;
    final correct = (map['correct'] as num?)?.round() ?? 0;
    final incorrect = (map['incorrect'] as num?)?.round() ?? 0;
    final unanswered = (map['unanswered'] as num?)?.round() ?? (total - correct - incorrect);
    return ExamSubmissionResult(
      score: (map['score'] as num?)?.round() ?? 0,
      totalQuestions: total,
      correct: correct,
      incorrect: incorrect,
      unanswered: unanswered.clamp(0, total),
      passMark: (map['passMark'] as num?)?.round() ?? exam.passMark,
      decreeNumber: (map['decreeNumber'] as num?)?.round() ?? exam.decreeNumber,
      decreeTitle: (map['decreeTitle'] as String?) ?? exam.title,
    );
  }

  CertificateRecord _certificateFromMap(Map<String, dynamic> map) {
    return CertificateRecord(
      id: (map['id'] as String?) ?? 'certificate',
      certificateId: (map['certificateId'] as String?) ?? 'UNKNOWN',
      decreeNumber: (map['decreeNumber'] as num?)?.round() ?? 0,
      decreeTitle: (map['decreeTitle'] as String?) ?? 'Untitled decree',
      level: _certificateLevelFromString(map['level'] as String?),
      score: (map['score'] as num?)?.round() ?? 0,
      dateEarned: (map['dateEarned'] as String?) ?? 'Pending',
      hijriDate: (map['hijriDate'] as String?) ?? 'Pending',
      holderName: (map['holderName'] as String?) ?? 'Unknown holder',
    );
  }
}

class MockAppService implements AppService {
  const MockAppService();

  @override
  Future<AppBootstrapData> loadBootstrap() async {
    await Future<void>.delayed(const Duration(milliseconds: 180));

    const questions = <ExamQuestion>[
      ExamQuestion(
        id: 'q1',
        type: ExamQuestionType.mcq,
        text: 'What is the minimum holding period before transfer under Decree 42?',
        options: <String>['6 months', '1 year', '2 years', 'No minimum period'],
      ),
      ExamQuestion(
        id: 'q2',
        type: ExamQuestionType.mcq,
        text: 'Which body approves high-value commercial property transfers?',
        options: <String>[
          'District Court',
          'Provincial Sharia Council',
          'Municipal Office',
          'Finance Directorate',
        ],
      ),
      ExamQuestion(
        id: 'q3',
        type: ExamQuestionType.trueFalse,
        text: 'A transfer is valid without witness signatures if both parties only provide written consent.',
      ),
      ExamQuestion(
        id: 'q4',
        type: ExamQuestionType.essay,
        text: 'Explain one benefit of the updated transfer workflow.',
      ),
    ];

    const decrees = <Decree>[
      Decree(
        id: '1',
        number: 42,
        title: 'Commercial Property Transactions',
        category: 'Economy',
        date: 'Feb 18, 2026',
        preview: 'Updated rules for commercial property transfers and witness documentation.',
        version: 'v2.1',
        bookmarked: true,
        content: <DecreeBlock>[
          DecreeBlock(type: 'section-header', text: 'Section 1. Scope'),
          DecreeBlock(
            type: 'paragraph',
            text: 'Transfers must include a written agreement, verified witnesses, and provincial review for high-value cases.',
          ),
          DecreeBlock(
            type: 'quran-verse',
            text: "Do not consume one another's wealth unjustly, but only in lawful trade by mutual consent.",
            reference: "Qur'an 4:29",
          ),
        ],
      ),
      Decree(
        id: '2',
        number: 41,
        title: 'Family Inheritance Distribution',
        category: 'Family',
        date: 'Feb 10, 2026',
        preview: 'Guidance on estate records, inheritance shares, and dispute prevention.',
        version: 'v1.0',
        bookmarked: false,
        content: <DecreeBlock>[
          DecreeBlock(type: 'section-header', text: 'Section 1. Record Keeping'),
          DecreeBlock(
            type: 'paragraph',
            text: 'Every estate file should record heirs, fixed shares, supporting documents, and outstanding obligations.',
          ),
        ],
      ),
      Decree(
        id: '3',
        number: 40,
        title: 'Charitable Endowments Registration',
        category: 'Social',
        date: 'Jan 28, 2026',
        preview: 'Courts must keep current waqf registration records and trustee updates.',
        version: 'v1.3',
        bookmarked: false,
        content: <DecreeBlock>[
          DecreeBlock(type: 'section-header', text: 'Section 1. Registration'),
          DecreeBlock(
            type: 'paragraph',
            text: 'All endowment properties must be registered with current ownership and trustee information.',
          ),
        ],
      ),
    ];

    const exams = <ExamDefinition>[
      ExamDefinition(
        id: '1',
        decreeNumber: 42,
        title: 'Commercial Property Transactions',
        durationLabel: '45 min',
        durationMinutes: 45,
        totalQuestions: 4,
        passMark: 55,
        status: ExamStatus.available,
        availableDate: 'Mar 28, 2026',
        questions: questions,
      ),
      ExamDefinition(
        id: '2',
        decreeNumber: 41,
        title: 'Family Inheritance Distribution',
        durationLabel: '30 min',
        durationMinutes: 30,
        totalQuestions: 4,
        passMark: 55,
        status: ExamStatus.upcoming,
        availableDate: 'Apr 05, 2026',
        questions: questions,
      ),
      ExamDefinition(
        id: '3',
        decreeNumber: 39,
        title: 'Interest-Free Banking Transition',
        durationLabel: '35 min',
        durationMinutes: 35,
        totalQuestions: 4,
        passMark: 55,
        status: ExamStatus.completed,
        availableDate: 'Jan 20, 2026',
        questions: questions,
        score: 75,
      ),
    ];

    const certificates = <CertificateRecord>[
      CertificateRecord(
        id: '1',
        certificateId: 'SHD-042-0001-2026',
        decreeNumber: 42,
        decreeTitle: 'Commercial Property Transactions',
        level: CertificateLevel.advanced,
        score: 94,
        dateEarned: 'Feb 28, 2026',
        hijriDate: 'Shaaban 3, 1447',
        holderName: 'Ahmad Farid Wardak',
      ),
      CertificateRecord(
        id: '2',
        certificateId: 'SHD-041-0002-2026',
        decreeNumber: 41,
        decreeTitle: 'Family Inheritance Distribution',
        level: CertificateLevel.intermediate,
        score: 78,
        dateEarned: 'Feb 22, 2026',
        hijriDate: 'Rajab 26, 1447',
        holderName: 'Ahmad Farid Wardak',
      ),
    ];

    return AppBootstrapData(
      languages: const [
        LanguageOption(code: 'pashto', name: 'Pashto', nativeName: 'Pashto', flag: 'PS'),
        LanguageOption(code: 'dari', name: 'Dari', nativeName: 'Dari', flag: 'DR'),
        LanguageOption(code: 'english', name: 'English', nativeName: 'English', flag: 'EN'),
      ],
      demoCredentials: const [
        DemoCredential(label: 'System Admin', phone: '0711111111', password: '111111', role: UserRole.admin, route: AppRoutes.adminSystem),
        DemoCredential(label: 'Inspector', phone: '0722222222', password: '222222', role: UserRole.inspector, route: AppRoutes.adminInspection),
        DemoCredential(label: 'Inspector Admin', phone: '0733333333', password: '333333', role: UserRole.inspectorAdmin, route: AppRoutes.adminInspection),
        DemoCredential(label: 'Decree Upload', phone: '0744444444', password: '444444', role: UserRole.decreeDepartment, route: AppRoutes.adminDecreeUpload),
      ],
      profile: const ProfileData(
        name: 'Ahmad Farid Wardak',
        roleLabel: 'Public User',
        location: 'Kabul, Afghanistan',
        memberSince: 'January 2025',
        avatarUrl: 'https://i.pravatar.cc/240?img=13',
        phone: '+93 700 123 456',
        email: 'ahmad.wardak@example.com',
        province: 'Kabul',
        district: 'Paghman',
        gender: 'male',
        certificates: 2,
        examsTaken: 3,
        passRate: 67,
        bookmarks: 5,
      ),
      quickStats: const [
        MetricValue(label: 'Decrees Read', value: '42', iconName: 'description', accentHex: '0xFF0B4F2E', route: AppRoutes.decrees),
        MetricValue(label: 'Upcoming Exams', value: '2', iconName: 'school', accentHex: '0xFF2563EB', route: AppRoutes.exams),
        MetricValue(label: 'Certificates', value: '2', iconName: 'workspace_premium', accentHex: '0xFFD4AF37', route: AppRoutes.certificates),
        MetricValue(label: 'Bookmarks', value: '5', iconName: 'bookmark', accentHex: '0xFF7C3AED', route: AppRoutes.decrees),
      ],
      searchSuggestions: const [
        SearchSuggestion(text: 'Commercial Property Transactions', type: 'Decree'),
        SearchSuggestion(text: 'Family Inheritance Distribution', type: 'Decree'),
        SearchSuggestion(text: 'Certificate Verification', type: 'Service'),
      ],
      homeProgress: const [
        ProgressPoint(label: 'Jan', primary: 4, secondary: 1),
        ProgressPoint(label: 'Feb', primary: 6, secondary: 2),
        ProgressPoint(label: 'Mar', primary: 7, secondary: 3),
        ProgressPoint(label: 'Apr', primary: 8, secondary: 3),
      ],
      decrees: decrees,
      recommendedDecrees: const [
        Decree(id: '1', number: 42, title: 'Commercial Property Transactions', category: 'Economy', date: 'Feb 18, 2026', preview: 'Updated rules for commercial property transfers and witness documentation.', version: 'v2.1', bookmarked: true, content: <DecreeBlock>[DecreeBlock(type: 'section-header', text: 'Section 1. Scope')]),
        Decree(id: '2', number: 41, title: 'Family Inheritance Distribution', category: 'Family', date: 'Feb 10, 2026', preview: 'Guidance on estate records, inheritance shares, and dispute prevention.', version: 'v1.0', bookmarked: false, content: <DecreeBlock>[DecreeBlock(type: 'section-header', text: 'Section 1. Record Keeping')]),
      ],
      exams: exams,
      certificates: certificates,
      notifications: const [
        AppNotification(id: 'n1', title: 'New decree published', body: 'Decree 42 is now available with updated guidance.', time: '5m ago', kind: NotificationKind.decree, read: false, targetRoute: AppRoutes.decreeDetail, targetId: '1', badgeLabel: 'New'),
        AppNotification(id: 'n2', title: 'Exam registration confirmed', body: 'You are registered for the next inheritance exam.', time: '1h ago', kind: NotificationKind.exam, read: false, targetRoute: AppRoutes.exams, badgeLabel: 'Upcoming'),
        AppNotification(id: 'n3', title: 'Certificate issued', body: 'Your Decree 42 certificate is ready to download.', time: 'Yesterday', kind: NotificationKind.certificate, read: true, targetRoute: AppRoutes.certificateDetail, targetId: '1'),
      ],
      notificationSettings: const {'enable_notifications': true, 'show_badges': true, 'sound': false, 'vibration': true, 'dark_mode': false},
      decreeUploadDashboard: const DecreeUploadDashboardData(
        records: [AdminDecreeRecord(id: 'dr1', number: 42, title: 'Commercial Property Transactions', category: 'Economy', status: DecreeRecordStatus.published, views: 1420, uploadDate: 'Feb 18, 2026', uploadedBy: 'M. Rahmani', fileSize: '2.4 MB')],
        notifications: [AdminNotification(id: 'ad1', text: 'One decree upload is waiting for approval.', time: '12m ago', read: false, type: 'warning')],
        activities: [AdminActivity(id: 'act1', action: 'Published', target: 'Decree 42', user: 'M. Rahmani', time: 'Today', details: 'Released to the public portal and search index.', colorHex: '0xFF0B4F2E')],
        viewsOverTime: [ProgressPoint(label: 'Jan', primary: 120, secondary: 80), ProgressPoint(label: 'Feb', primary: 210, secondary: 120), ProgressPoint(label: 'Mar', primary: 260, secondary: 140)],
        categoryBreakdown: [CategoryBreakdown(label: 'Economy', count: 12, percentage: 60, colorHex: '0xFF0B4F2E'), CategoryBreakdown(label: 'Family', count: 8, percentage: 40, colorHex: '0xFF2563EB')],
        mostViewedLabels: [MetricValue(label: 'Decree 42', value: '1,420 views', iconName: 'visibility', accentHex: '0xFF0B4F2E')],
      ),
      inspectionDashboard: const InspectionDashboardData(
        provinces: [ProvinceImplementation(id: 'p1', name: 'Kabul', localName: 'Central region', implementation: 88, activeInspections: 6, inspectors: 12, colorHex: '0xFF0B4F2E')],
        assignments: [AssignmentRecord(id: 'as1', inspector: 'M. Noori', inspectorAvatar: 'MN', decree: 'Commercial Property Transactions', decreeNumber: 42, province: 'Kabul', deadline: 'Apr 02, 2026', status: AssignmentStatus.inProgress, progress: 70, startDate: 'Mar 20, 2026', notes: 'Collect updated court records and witness verification samples.')],
        examResults: [ExamAuditRecord(id: 'er1', inspector: 'M. Noori', exam: 'Commercial Property Transactions', score: 86, passed: true, date: 'Mar 11, 2026', decree: 'Decree 42', totalQuestions: 4, correctAnswers: 3, duration: '31 min', certificateId: 'SHD-042-0001-2026')],
        notifications: [AdminNotification(id: 'in1', text: 'Two new assignments were issued this morning.', time: '30m ago', read: false, type: 'info')],
        formFields: ['Province selector', 'District selector', 'Compliance checklist', 'Witness notes'],
        decreeImplementation: [MetricValue(label: 'Decree 42', value: '88%', iconName: 'rule', accentHex: '0xFF0B4F2E')],
      ),
      systemAdminData: const SystemAdminData(
        metrics: [
          SystemMetric(label: 'Active Users', value: '12,480', helper: 'Last 30 days', accentHex: '0xFF0B4F2E'),
          SystemMetric(label: 'API Uptime', value: '99.96%', helper: 'Last 7 days', accentHex: '0xFF2563EB'),
        ],
        alerts: ['One storage node is above 80 percent capacity.', 'Review pending admin role requests before Friday.'],
        activeModules: ['Public mobile flow', 'Decree publishing', 'Exam engine', 'Certificate verification'],
        quickActions: ['Review alerts', 'Export metrics', 'Create admin user'],
      ),
    );
  }

  @override
  Future<AuthResult> login({required String phone, required String password}) async {
    await Future<void>.delayed(const Duration(milliseconds: 350));
    const credentials = <DemoCredential>[
      DemoCredential(label: 'System Admin', phone: '0711111111', password: '111111', role: UserRole.admin, route: AppRoutes.adminSystem),
      DemoCredential(label: 'Inspector', phone: '0722222222', password: '222222', role: UserRole.inspector, route: AppRoutes.adminInspection),
      DemoCredential(label: 'Inspector Admin', phone: '0733333333', password: '333333', role: UserRole.inspectorAdmin, route: AppRoutes.adminInspection),
      DemoCredential(label: 'Decree Upload', phone: '0744444444', password: '444444', role: UserRole.decreeDepartment, route: AppRoutes.adminDecreeUpload),
    ];
    for (final credential in credentials) {
      if (credential.phone == phone && credential.password == password) {
        return AuthResult(success: true, route: credential.route, user: AppUser(name: credential.label, phone: credential.phone, role: credential.role));
      }
    }
    if (phone == '0700000000' && password == '123456') {
      return const AuthResult(success: true, route: AppRoutes.home, user: AppUser(name: 'Public Learner', phone: '0700000000', role: UserRole.publicUser));
    }
    return const AuthResult(success: false, error: 'Invalid phone number or password.');
  }

  @override
  Future<VerificationResult> verifyOtp({
    required String phone,
    required String code,
    required String name,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 450));
    if (code == '123456' || code == '000000') {
      return VerificationResult(
        success: true,
        message: 'Phone number verified.',
        user: AppUser(name: name, phone: phone, role: UserRole.publicUser),
      );
    }
    return const VerificationResult(
      success: false,
      message: 'Invalid verification code. Use 123456 for the generated demo flow.',
    );
  }

  @override
  Future<AppUser> registerPublicUser({
    required String name,
    required String phone,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 250));
    return AppUser(name: name, phone: phone, role: UserRole.publicUser);
  }

  @override
  Future<ExamSubmissionResult> submitExam({
    required ExamDefinition exam,
    required Map<String, dynamic> answers,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 400));
    return _evaluateSubmission(exam: exam, answers: answers);
  }

  @override
  Future<CertificateRecord?> verifyCertificate(String certificateId) async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
    final target = certificateId.trim().toUpperCase();
    for (final certificate in (await loadBootstrap()).certificates) {
      if (certificate.certificateId.toUpperCase() == target) {
        return certificate;
      }
    }
    return null;
  }
}

ExamSubmissionResult _evaluateSubmission({
  required ExamDefinition exam,
  required Map<String, dynamic> answers,
}) {
  var correct = 0;
  var incorrect = 0;
  var answered = 0;
  for (final question in exam.questions) {
    final answer = answers[question.id];
    if (answer == null || (answer is String && answer.trim().isEmpty)) {
      continue;
    }
    answered += 1;
    if (_isCorrectAnswer(question, answer)) {
      correct += 1;
    } else {
      incorrect += 1;
    }
  }
  final total = exam.totalQuestions;
  return ExamSubmissionResult(
    score: total == 0 ? 0 : ((correct / total) * 100).round(),
    totalQuestions: total,
    correct: correct,
    incorrect: incorrect,
    unanswered: (total - answered).clamp(0, total),
    passMark: exam.passMark,
    decreeNumber: exam.decreeNumber,
    decreeTitle: exam.title,
  );
}

bool _isCorrectAnswer(ExamQuestion question, dynamic answer) {
  switch (question.id) {
    case 'q1':
    case 'q2':
    case 'q3':
      return answer == 1;
    case 'q4':
      return answer is String && answer.trim().length >= 20;
    default:
      return answer != null;
  }
}

UserRole _roleFromString(String? value) {
  switch (value) {
    case 'admin':
      return UserRole.admin;
    case 'inspector':
      return UserRole.inspector;
    case 'inspectorAdmin':
      return UserRole.inspectorAdmin;
    case 'decreeDepartment':
      return UserRole.decreeDepartment;
    default:
      return UserRole.publicUser;
  }
}

CertificateLevel _certificateLevelFromString(String? value) {
  switch (value) {
    case 'advanced':
      return CertificateLevel.advanced;
    case 'intermediate':
      return CertificateLevel.intermediate;
    default:
      return CertificateLevel.basic;
  }
}
