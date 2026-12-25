import 'package:sabhaya_parivar/app/routes/app_routes.dart';
import 'package:sabhaya_parivar/app/ui/pages/authentication/forgot_password_screen.dart';
import 'package:sabhaya_parivar/app/ui/pages/authentication/reset_password_screen.dart';
import 'package:sabhaya_parivar/app/ui/pages/authentication/sign_up_screen.dart';
import 'package:sabhaya_parivar/app/ui/pages/authentication/sign_in_screen.dart';
import 'package:sabhaya_parivar/app/ui/pages/authentication/varification_screen.dart';
import 'package:sabhaya_parivar/app/ui/pages/home/business_screen.dart';
import 'package:sabhaya_parivar/app/ui/pages/home/navigation_menu.dart';
import 'package:sabhaya_parivar/app/ui/pages/home/past_events_screen.dart';
import 'package:sabhaya_parivar/app/ui/pages/home/sabhaya_parivar_screen.dart';
import 'package:sabhaya_parivar/app/ui/pages/profile/member_details_screen.dart';
import 'package:sabhaya_parivar/app/ui/pages/profile/update_profile_screen.dart';
import 'package:sabhaya_parivar/app/ui/pages/profile/view_profile_screen.dart';
import 'package:sabhaya_parivar/app/ui/pages/my_business/add_business_screen.dart';
import 'package:sabhaya_parivar/app/ui/pages/setting/select_language_screen.dart';
import 'package:sabhaya_parivar/app/ui/pages/setting/delete_account_screen.dart';
import 'package:sabhaya_parivar/app/ui/pages/admin/announcements_screen.dart';
import 'package:sabhaya_parivar/app/ui/pages/admin/add_announcement_screen.dart';
import 'package:sabhaya_parivar/app/ui/pages/admin/business_pending_approval_screen.dart';
import 'package:sabhaya_parivar/app/ui/pages/admin/pending_approval_screen.dart';
import 'package:sabhaya_parivar/app/ui/pages/setting/privacy_policy_screen.dart';
import 'package:sabhaya_parivar/app/ui/pages/setting/terms_and_conditions_screen.dart';
import 'package:sabhaya_parivar/app/ui/pages/splash/splash_page.dart';
import 'package:sabhaya_parivar/app/ui/pages/home/business_details_screen.dart';
import 'package:sabhaya_parivar/app/ui/pages/home/upload_results_screen.dart';
import 'package:sabhaya_parivar/app/ui/pages/home/villages_screen.dart';
import 'package:sabhaya_parivar/app/ui/pages/my_business/my_business_screen.dart';
import 'package:get/get.dart';

class AppPages {
  static final routes = [
    GetPage(name: AppRoutes.splash, page: () => const SplashPage()),
    // Get Satred Screen

    // Sign In Screen
    GetPage(name: AppRoutes.signIn, page: SignInScreen.new),
    // Sign Up Screen
    GetPage(name: AppRoutes.signUp, page: SignUpScreen.new),
    // Forgot Password Screen
    GetPage(
      name: AppRoutes.forgotPasswordScreen,
      page: ForgotPasswordScreen.new,
    ),
    // Varification Screen
    GetPage(name: AppRoutes.varificationScreen, page: VarificationScreen.new),
    // Reset Password Screen
    GetPage(name: AppRoutes.resetPasswordScreen, page: ResetPasswordScreen.new),
    // Navigation Menu
    GetPage(name: AppRoutes.navigationMenu, page: NavigationMenu.new),
    // Business Screen
    GetPage(name: AppRoutes.businessScreen, page: BusinessScreen.new),
    // Select Language Screen
    GetPage(
      name: AppRoutes.selectLanguageScreen,
      page: SelectLanguageScreen.new,
    ),
    // Delete Account Screen
    GetPage(name: AppRoutes.deleteAccountScreen, page: DeleteAccountScreen.new),
    // Past Events Screen
    GetPage(name: AppRoutes.pastEventsScreen, page: PastEventsScreen.new),
    // View Profile Screen
    GetPage(name: AppRoutes.viewProfileScreen, page: ViewProfileScreen.new),
    // Sabhaya Parivar Screen
    GetPage(
      name: AppRoutes.sabhayaParivarScreen,
      page: SabhayaParivarScreen.new,
    ),
    // Add Business Screen
    GetPage(name: AppRoutes.addBusinessScreen, page: AddBusinessScreen.new),
    // Update Profile Screen
    GetPage(name: AppRoutes.updateProfileScreen, page: UpdateProfileScreen.new),
    // Pending Approval Screen (Admin only)
    GetPage(
      name: AppRoutes.pendingApprovalScreen,
      page: PendingApprovalScreen.new,
    ),
    // Privacy Policy Screen
    GetPage(
      name: AppRoutes.privacyPolicyScreen,
      page: () => const PrivacyPolicyScreen(),
    ),
    // Terms and Conditions Screen
    GetPage(
      name: AppRoutes.termsAndConditionsScreen,
      page: () => const TermsAndConditionsScreen(),
    ),
    // Member Details screen
    GetPage(
      name: AppRoutes.memberDetailsScreen,
      page: () => const MemberDetailsScreen(),
    ),
    // Business Pending Approval Screen (Admin only)
    GetPage(
      name: AppRoutes.businessPendingApprovalScreen,
      page: () => const BusinessPendingApprovalScreen(),
    ),
    // Announcements Screen (Admin only)
    GetPage(
      name: AppRoutes.announcementsScreen,
      page: () => const AnnouncementsScreen(),
    ),
    // Add Announcement Screen (Admin only)
    GetPage(
      name: AppRoutes.addAnnouncementScreen,
      page: AddAnnouncementScreen.new,
    ),
    // Business Details Screen
    GetPage(
      name: AppRoutes.businessDetailsScreen,
      page: () => const BusinessDetailsScreen(),
    ),
    // Upload Results Screen
    GetPage(
      name: AppRoutes.uploadResultsScreen,
      page: () => UploadResultsScreen(),
    ),
    // Villages Screen
    GetPage(
      name: AppRoutes.villagesScreen,
      page: VillagesScreen.new,
    ),
    // My Business Screen
    GetPage(
      name: AppRoutes.myBusinessScreen,
      page: () => MyBusinessScreen(),
    ),
  ];
}
