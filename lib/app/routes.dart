abstract final class AppRoutes {
  static const splash = '/';
  static const language = '/language';
  static const register = '/register';
  static const phone = '/phone';
  static const otp = '/otp';
  static const login = '/login';
  static const home = '/home';
  static const decrees = '/decrees';
  static const decreeDetail = '/decree-detail';
  static const exams = '/exams';
  static const examInstructions = '/exam-instructions';
  static const examSession = '/exam-session';
  static const examResults = '/exam-results';
  static const certificates = '/certificates';
  static const certificateDetail = '/certificate-detail';
  static const certificateVerify = '/certificate-verify';
  static const profile = '/profile';
  static const editProfile = '/edit-profile';
  static const notifications = '/notifications';
  static const notificationSettings = '/notification-settings';
  static const adminDecreeUpload = '/admin/decree-upload';
  static const adminInspection = '/admin/inspection';
  static const adminSystem = '/admin/system-admin';

  static const publicTabs = <String>{
    home,
    decrees,
    exams,
    certificates,
    profile,
  };

  static bool isAdmin(String? routeName) {
    return routeName == adminDecreeUpload ||
        routeName == adminInspection ||
        routeName == adminSystem;
  }
}
