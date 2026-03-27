import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/theme/app_theme.dart';
import '../features/admin/admin_screens.dart';
import '../features/auth/auth_screens.dart';
import '../features/certificates/certificate_screens.dart';
import '../features/decrees/decree_screens.dart';
import '../features/exams/exam_screens.dart';
import '../features/home/home_screen.dart';
import '../features/notifications/notification_screens.dart';
import '../features/profile/profile_screens.dart';
import '../state/app_controller.dart';
import '../widgets/shared_widgets.dart';
import 'routes.dart';

class ShariaDecreesFlutterApp extends StatelessWidget {
  const ShariaDecreesFlutterApp({
    super.key,
    required this.controller,
  });

  final AppController controller;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<AppController>.value(
      value: controller,
      child: MaterialApp(
        title: 'Sharia Decrees',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        initialRoute: AppRoutes.splash,
        onGenerateRoute: _onGenerateRoute,
      ),
    );
  }

  Route<dynamic> _onGenerateRoute(RouteSettings settings) {
    final route = settings.name ?? AppRoutes.splash;
    switch (route) {
      case AppRoutes.splash:
        return _route(settings, const PublicFrame(child: SplashScreen()));
      case AppRoutes.language:
        return _route(settings, const PublicFrame(child: LanguageSelectionScreen()));
      case AppRoutes.register:
        return _route(settings, const PublicFrame(child: RegistrationScreen()));
      case AppRoutes.phone:
        return _route(
          settings,
          PublicFrame(child: PhoneEntryScreen(seedData: settings.arguments as PendingAuthData?)),
        );
      case AppRoutes.otp:
        return _route(
          settings,
          PublicFrame(
            child: OtpVerificationScreen(seedData: settings.arguments as PendingAuthData?),
          ),
        );
      case AppRoutes.login:
        return _route(settings, const PublicFrame(child: LoginScreen()));
      case AppRoutes.home:
        return _route(settings, const PublicFrame(child: HomeScreen()));
      case AppRoutes.decrees:
        return _route(settings, const PublicFrame(child: DecreesScreen()));
      case AppRoutes.decreeDetail:
        return _route(
          settings,
          PublicFrame(child: DecreeDetailScreen(decreeId: settings.arguments as String)),
        );
      case AppRoutes.exams:
        return _route(settings, const PublicFrame(child: ExamsScreen()));
      case AppRoutes.examInstructions:
        return _route(
          settings,
          PublicFrame(child: ExamInstructionsScreen(examId: settings.arguments as String)),
        );
      case AppRoutes.examSession:
        return _route(
          settings,
          PublicFrame(child: ExamSessionScreen(examId: settings.arguments as String)),
        );
      case AppRoutes.examResults:
        return _route(
          settings,
          PublicFrame(child: ExamResultsScreen(args: settings.arguments as ExamResultArguments)),
        );
      case AppRoutes.certificates:
        return _route(settings, const PublicFrame(child: CertificatesScreen()));
      case AppRoutes.certificateDetail:
        return _route(
          settings,
          PublicFrame(
            child: CertificateDetailScreen(certificateId: settings.arguments as String),
          ),
        );
      case AppRoutes.certificateVerify:
        return _route(
          settings,
          PublicFrame(
            child: CertificateVerifyScreen(
              prefilledCertificateId: settings.arguments as String?,
            ),
          ),
        );
      case AppRoutes.profile:
        return _route(settings, const PublicFrame(child: ProfileScreen()));
      case AppRoutes.editProfile:
        return _route(settings, const PublicFrame(child: EditProfileScreen()));
      case AppRoutes.notifications:
        return _route(settings, const PublicFrame(child: NotificationsScreen()));
      case AppRoutes.notificationSettings:
        return _route(settings, const PublicFrame(child: NotificationSettingsScreen()));
      case AppRoutes.adminDecreeUpload:
        return _route(settings, const DecreeUploadDashboardScreen());
      case AppRoutes.adminInspection:
        return _route(settings, const InspectionDashboardScreen());
      case AppRoutes.adminSystem:
        return _route(settings, const SystemAdminDashboardScreen());
      default:
        return _route(
          settings,
          const Scaffold(body: Center(child: Text('Route not found'))),
        );
    }
  }

  MaterialPageRoute<void> _route(RouteSettings settings, Widget page) {
    return MaterialPageRoute<void>(builder: (_) => page, settings: settings);
  }
}
