enum UserRole {
  admin,
  inspector,
  inspectorAdmin,
  decreeDepartment,
  publicUser,
}

extension UserRoleLabel on UserRole {
  String get label {
    switch (this) {
      case UserRole.admin:
        return 'System Admin';
      case UserRole.inspector:
        return 'Inspector';
      case UserRole.inspectorAdmin:
        return 'Inspector Admin';
      case UserRole.decreeDepartment:
        return 'Decree Upload Department';
      case UserRole.publicUser:
        return 'Public User';
    }
  }
}

enum ExamStatus { available, upcoming, completed }

enum ExamQuestionType { mcq, trueFalse, essay }

enum CertificateLevel { basic, intermediate, advanced }

enum NotificationKind { decree, exam, certificate, system }

enum DecreeRecordStatus { published, pending, draft, rejected }

enum AssignmentStatus { pending, inProgress, completed, overdue }

class LanguageOption {
  const LanguageOption({
    required this.code,
    required this.name,
    required this.nativeName,
    required this.flag,
  });

  final String code;
  final String name;
  final String nativeName;
  final String flag;
}

class DemoCredential {
  const DemoCredential({
    required this.label,
    required this.phone,
    required this.password,
    required this.role,
    required this.route,
  });

  final String label;
  final String phone;
  final String password;
  final UserRole role;
  final String route;
}

class AppUser {
  const AppUser({
    required this.name,
    required this.phone,
    required this.role,
  });

  final String name;
  final String phone;
  final UserRole role;

  AppUser copyWith({
    String? name,
    String? phone,
    UserRole? role,
  }) {
    return AppUser(
      name: name ?? this.name,
      phone: phone ?? this.phone,
      role: role ?? this.role,
    );
  }
}

class AuthResult {
  const AuthResult({
    required this.success,
    this.route,
    this.error,
    this.user,
  });

  final bool success;
  final String? route;
  final String? error;
  final AppUser? user;
}

class VerificationResult {
  const VerificationResult({
    required this.success,
    required this.message,
    this.user,
  });

  final bool success;
  final String message;
  final AppUser? user;
}

class SearchSuggestion {
  const SearchSuggestion({
    required this.text,
    required this.type,
  });

  final String text;
  final String type;
}

class MetricValue {
  const MetricValue({
    required this.label,
    required this.value,
    required this.iconName,
    required this.accentHex,
    this.route,
  });

  final String label;
  final String value;
  final String iconName;
  final String accentHex;
  final String? route;
}

class ProgressPoint {
  const ProgressPoint({
    required this.label,
    required this.primary,
    required this.secondary,
  });

  final String label;
  final double primary;
  final double secondary;
}

class DecreeBlock {
  const DecreeBlock({
    required this.type,
    required this.text,
    this.reference,
  });

  final String type;
  final String text;
  final String? reference;
}

class Decree {
  const Decree({
    required this.id,
    required this.number,
    required this.title,
    required this.category,
    required this.date,
    required this.preview,
    required this.version,
    required this.bookmarked,
    required this.content,
  });

  final String id;
  final int number;
  final String title;
  final String category;
  final String date;
  final String preview;
  final String version;
  final bool bookmarked;
  final List<DecreeBlock> content;

  Decree copyWith({bool? bookmarked}) {
    return Decree(
      id: id,
      number: number,
      title: title,
      category: category,
      date: date,
      preview: preview,
      version: version,
      bookmarked: bookmarked ?? this.bookmarked,
      content: content,
    );
  }
}

class ExamQuestion {
  const ExamQuestion({
    required this.id,
    required this.type,
    required this.text,
    this.options = const <String>[],
  });

  final String id;
  final ExamQuestionType type;
  final String text;
  final List<String> options;
}

class ExamDefinition {
  const ExamDefinition({
    required this.id,
    required this.decreeNumber,
    required this.title,
    required this.durationLabel,
    required this.durationMinutes,
    required this.totalQuestions,
    required this.passMark,
    required this.status,
    required this.availableDate,
    required this.questions,
    this.score,
  });

  final String id;
  final int decreeNumber;
  final String title;
  final String durationLabel;
  final int durationMinutes;
  final int totalQuestions;
  final int passMark;
  final ExamStatus status;
  final String availableDate;
  final List<ExamQuestion> questions;
  final int? score;
}

class ExamSubmissionResult {
  const ExamSubmissionResult({
    required this.score,
    required this.totalQuestions,
    required this.correct,
    required this.incorrect,
    required this.unanswered,
    required this.passMark,
    required this.decreeNumber,
    required this.decreeTitle,
  });

  final int score;
  final int totalQuestions;
  final int correct;
  final int incorrect;
  final int unanswered;
  final int passMark;
  final int decreeNumber;
  final String decreeTitle;

  bool get passed => score >= passMark;

  CertificateLevel? get certificateLevel {
    if (!passed) return null;
    if (score >= 90) return CertificateLevel.advanced;
    if (score >= 70) return CertificateLevel.intermediate;
    return CertificateLevel.basic;
  }
}

class CertificateRecord {
  const CertificateRecord({
    required this.id,
    required this.certificateId,
    required this.decreeNumber,
    required this.decreeTitle,
    required this.level,
    required this.score,
    required this.dateEarned,
    required this.hijriDate,
    required this.holderName,
  });

  final String id;
  final String certificateId;
  final int decreeNumber;
  final String decreeTitle;
  final CertificateLevel level;
  final int score;
  final String dateEarned;
  final String hijriDate;
  final String holderName;
}

class AppNotification {
  const AppNotification({
    required this.id,
    required this.title,
    required this.body,
    required this.time,
    required this.kind,
    required this.read,
    this.actionLabel,
    this.targetRoute,
    this.targetId,
    this.badgeLabel,
    this.badgeHex,
  });

  final String id;
  final String title;
  final String body;
  final String time;
  final NotificationKind kind;
  final bool read;
  final String? actionLabel;
  final String? targetRoute;
  final String? targetId;
  final String? badgeLabel;
  final String? badgeHex;

  AppNotification copyWith({bool? read}) {
    return AppNotification(
      id: id,
      title: title,
      body: body,
      time: time,
      kind: kind,
      read: read ?? this.read,
      actionLabel: actionLabel,
      targetRoute: targetRoute,
      targetId: targetId,
      badgeLabel: badgeLabel,
      badgeHex: badgeHex,
    );
  }
}

class ProfileData {
  const ProfileData({
    required this.name,
    required this.roleLabel,
    required this.location,
    required this.memberSince,
    required this.avatarUrl,
    required this.phone,
    required this.email,
    required this.province,
    required this.district,
    required this.gender,
    required this.certificates,
    required this.examsTaken,
    required this.passRate,
    required this.bookmarks,
  });

  final String name;
  final String roleLabel;
  final String location;
  final String memberSince;
  final String avatarUrl;
  final String phone;
  final String email;
  final String province;
  final String district;
  final String gender;
  final int certificates;
  final int examsTaken;
  final int passRate;
  final int bookmarks;

  ProfileData copyWith({
    String? name,
    String? roleLabel,
    String? location,
    String? memberSince,
    String? avatarUrl,
    String? phone,
    String? email,
    String? province,
    String? district,
    String? gender,
    int? certificates,
    int? examsTaken,
    int? passRate,
    int? bookmarks,
  }) {
    return ProfileData(
      name: name ?? this.name,
      roleLabel: roleLabel ?? this.roleLabel,
      location: location ?? this.location,
      memberSince: memberSince ?? this.memberSince,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      province: province ?? this.province,
      district: district ?? this.district,
      gender: gender ?? this.gender,
      certificates: certificates ?? this.certificates,
      examsTaken: examsTaken ?? this.examsTaken,
      passRate: passRate ?? this.passRate,
      bookmarks: bookmarks ?? this.bookmarks,
    );
  }
}

class AdminNotification {
  const AdminNotification({
    required this.id,
    required this.text,
    required this.time,
    required this.read,
    required this.type,
  });

  final String id;
  final String text;
  final String time;
  final bool read;
  final String type;
}

class AdminActivity {
  const AdminActivity({
    required this.id,
    required this.action,
    required this.target,
    required this.user,
    required this.time,
    required this.details,
    required this.colorHex,
  });

  final String id;
  final String action;
  final String target;
  final String user;
  final String time;
  final String details;
  final String colorHex;
}

class CategoryBreakdown {
  const CategoryBreakdown({
    required this.label,
    required this.count,
    required this.percentage,
    required this.colorHex,
  });

  final String label;
  final int count;
  final int percentage;
  final String colorHex;
}

class AdminDecreeRecord {
  const AdminDecreeRecord({
    required this.id,
    required this.number,
    required this.title,
    required this.category,
    required this.status,
    required this.views,
    required this.uploadDate,
    required this.uploadedBy,
    required this.fileSize,
  });

  final String id;
  final int number;
  final String title;
  final String category;
  final DecreeRecordStatus status;
  final int views;
  final String uploadDate;
  final String uploadedBy;
  final String fileSize;
}

class DecreeUploadDashboardData {
  const DecreeUploadDashboardData({
    required this.records,
    required this.notifications,
    required this.activities,
    required this.viewsOverTime,
    required this.categoryBreakdown,
    required this.mostViewedLabels,
  });

  final List<AdminDecreeRecord> records;
  final List<AdminNotification> notifications;
  final List<AdminActivity> activities;
  final List<ProgressPoint> viewsOverTime;
  final List<CategoryBreakdown> categoryBreakdown;
  final List<MetricValue> mostViewedLabels;
}

class ProvinceImplementation {
  const ProvinceImplementation({
    required this.id,
    required this.name,
    required this.localName,
    required this.implementation,
    required this.activeInspections,
    required this.inspectors,
    required this.colorHex,
  });

  final String id;
  final String name;
  final String localName;
  final int implementation;
  final int activeInspections;
  final int inspectors;
  final String colorHex;
}

class AssignmentRecord {
  const AssignmentRecord({
    required this.id,
    required this.inspector,
    required this.inspectorAvatar,
    required this.decree,
    required this.decreeNumber,
    required this.province,
    required this.deadline,
    required this.status,
    required this.progress,
    required this.startDate,
    required this.notes,
  });

  final String id;
  final String inspector;
  final String inspectorAvatar;
  final String decree;
  final int decreeNumber;
  final String province;
  final String deadline;
  final AssignmentStatus status;
  final int progress;
  final String startDate;
  final String notes;
}

class ExamAuditRecord {
  const ExamAuditRecord({
    required this.id,
    required this.inspector,
    required this.exam,
    required this.score,
    required this.passed,
    required this.date,
    required this.decree,
    required this.totalQuestions,
    required this.correctAnswers,
    required this.duration,
    this.certificateId,
  });

  final String id;
  final String inspector;
  final String exam;
  final int score;
  final bool passed;
  final String date;
  final String decree;
  final int totalQuestions;
  final int correctAnswers;
  final String duration;
  final String? certificateId;
}

class InspectionDashboardData {
  const InspectionDashboardData({
    required this.provinces,
    required this.assignments,
    required this.examResults,
    required this.notifications,
    required this.formFields,
    required this.decreeImplementation,
  });

  final List<ProvinceImplementation> provinces;
  final List<AssignmentRecord> assignments;
  final List<ExamAuditRecord> examResults;
  final List<AdminNotification> notifications;
  final List<String> formFields;
  final List<MetricValue> decreeImplementation;
}

class SystemMetric {
  const SystemMetric({
    required this.label,
    required this.value,
    required this.helper,
    required this.accentHex,
  });

  final String label;
  final String value;
  final String helper;
  final String accentHex;
}

class SystemAdminData {
  const SystemAdminData({
    required this.metrics,
    required this.alerts,
    required this.activeModules,
    required this.quickActions,
  });

  final List<SystemMetric> metrics;
  final List<String> alerts;
  final List<String> activeModules;
  final List<String> quickActions;
}

class AppBootstrapData {
  const AppBootstrapData({
    required this.languages,
    required this.demoCredentials,
    required this.profile,
    required this.quickStats,
    required this.searchSuggestions,
    required this.homeProgress,
    required this.decrees,
    required this.recommendedDecrees,
    required this.exams,
    required this.certificates,
    required this.notifications,
    required this.notificationSettings,
    required this.decreeUploadDashboard,
    required this.inspectionDashboard,
    required this.systemAdminData,
  });

  final List<LanguageOption> languages;
  final List<DemoCredential> demoCredentials;
  final ProfileData profile;
  final List<MetricValue> quickStats;
  final List<SearchSuggestion> searchSuggestions;
  final List<ProgressPoint> homeProgress;
  final List<Decree> decrees;
  final List<Decree> recommendedDecrees;
  final List<ExamDefinition> exams;
  final List<CertificateRecord> certificates;
  final List<AppNotification> notifications;
  final Map<String, bool> notificationSettings;
  final DecreeUploadDashboardData decreeUploadDashboard;
  final InspectionDashboardData inspectionDashboard;
  final SystemAdminData systemAdminData;
}
