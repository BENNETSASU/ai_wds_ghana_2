import 'package:ai_wds_ghana/app/views/home/home_view.dart';
import 'package:ai_wds_ghana/app/views/onboarding/onboarding_view.dart';
import 'package:ai_wds_ghana/app/views/ai/ai_chat_view.dart'; // ✅ NEW: Import AI Chat View
import 'package:get/get.dart'; 
import 'app_routes.dart';

class AppPages {
  static final routes = [
    GetPage(
      name: Routes.ONBOARDING,
      page: () => const OnboardingView(),
    ),
    GetPage(
      name: Routes.HOME,
      page: () => const HomeView(),
      transition: Transition.fadeIn, // Smooth transition for all platforms
    ),
    // ✅ NEW: AI Chat Route
    GetPage(
      name: Routes.AI_CHAT,
      page: () => const AIChatView(),
      transition: Transition.rightToLeft,
    ),
  ];
}
// // app/routes/app_pages.dart
// import 'package:ai_wds_ghana/app/routes/app_routes.dart';
// import 'package:ai_wds_ghana/app/views/dashboard_view.dart';
// import 'package:ai_wds_ghana/app/views/general_home.dart';
// import 'package:ai_wds_ghana/app/views/home_view.dart';
// import 'package:ai_wds_ghana/app/views/onboarding_view.dart';
// import 'package:ai_wds_ghana/app/views/report_hazard_view.dart';
// import 'package:get/get.dart';

// class AppPages {
//   static const INITIAL = Routes.ONBOARDING;

//   static final routes = [
//     GetPage(name: Routes.ONBOARDING, page: () => OnboardingView()),
//     GetPage(name: Routes.HOME, page: () => const HomeView()),
//     GetPage(name: Routes.DASHBOARD, page: () => const DashboardView()),
//     GetPage(name: Routes.REPORT_HAZARD, page: () => const ReportHazardView()),
//     GetPage(name: Routes.GHOME, page: () => const HomePage()), // ✅ Fixed!
//   ];
// }