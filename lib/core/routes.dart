import 'package:nexspace/presentation/screens/BottomNavBar/bottombar.dart';
import 'package:nexspace/modules/nexspaces/screens/browse_screen.dart';
import 'package:nexspace/modules/map/screens/map_screen.dart';
import 'package:nexspace/modules/notifications/screens/notification_page.dart';
import 'package:nexspace/presentation/screens/Splash_Bording/auth_screen.dart';
import 'package:nexspace/presentation/screens/auth/email_login_screen.dart';
import 'package:nexspace/modules/connections/screens/connection_request_screen.dart';
import 'package:nexspace/presentation/screens/other/editProfile/editprofile.dart';
import 'package:nexspace/presentation/screens/other/likeMatch/like_match.dart';
import 'package:nexspace/presentation/screens/other/premium/plandetials.dart';
import 'package:nexspace/presentation/screens/other/premium/premium.dart';
import 'package:nexspace/presentation/screens/other/profileScreen/faqpage.dart';
import 'package:nexspace/modules/profile/screens/user_profile_page.dart';
import 'package:nexspace/modules/search/screens/search_screen.dart';
import 'package:nexspace/modules/settings/screens/settings_screen.dart';
import 'package:nexspace/presentation/screens/other/settings/find_people_screen.dart';
import 'package:nexspace/presentation/screens/other/settings/import_contacts_scanning_screen.dart';
import 'package:nexspace/presentation/screens/other/settings/help_center.dart';
import 'package:nexspace/presentation/screens/other/settings/subscription_screen.dart';
import 'package:nexspace/presentation/screens/other/settings/payment_methods_screen.dart';
import 'package:nexspace/modules/profile/screens/profile_page.dart';
import 'package:nexspace/presentation/screens/other/premium/who_viewed_screen.dart';
import 'package:nexspace/presentation/screens/other/premium/boost_profile_screen.dart';
import 'package:nexspace/presentation/screens/other/premium/subscription_screen.dart' as premium_sub;
import 'package:nexspace/presentation/screens/other/qr/qr_code_screen.dart';
import 'package:nexspace/presentation/screens/other/qr/qr_scanner_screen.dart';
import 'package:nexspace/modules/spaces/screens/spaces_list_screen.dart';
import 'package:nexspace/modules/spaces/screens/space_detail_screen.dart';
import 'package:nexspace/presentation/screens/other/workbuddy/work_buddy_screen.dart';
import 'package:nexspace/presentation/screens/splash_bording/creat_steps.dart';
import 'package:nexspace/presentation/screens/auth/mobile_login_screen.dart';
import 'package:nexspace/presentation/screens/splash_bording/recover_email.dart';
import 'package:nexspace/presentation/screens/splash_bording/splash_screen.dart';
import 'package:flutter/cupertino.dart';
import 'package:nexspace/modules/home/screens/home_screen.dart';
import 'package:nexspace/presentation/screens/other/settings/dynamic_page.dart';
import '../presentation/screens/other/wishlist/wishlist_screen.dart';
import '../presentation/screens/other/settings/about_us.dart';
import '../presentation/screens/other/settings/contact_us.dart';
import '../presentation/screens/other/settings/faq_screen.dart';
import '../presentation/screens/other/settings/privacy_policy.dart';
import '../presentation/screens/other/settings/terms_and_conditions.dart';
import 'package:nexspace/modules/skipped/screens/skipped_users_screen.dart';

class Routes {
  static Route? onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case SplashScreen.splashScreenRoute:
        return CupertinoPageRoute(builder: (context) => const SplashScreen());

      case AuthScreen.authScreenRoute:
        return CupertinoPageRoute(builder: (context) => const AuthScreen());

      case RecoverEmail.recoverEmailRoute:
        return CupertinoPageRoute(builder: (context) => const RecoverEmail());

      case CreatSteps.creatStepsRoute:
        return CupertinoPageRoute(builder: (context) => const CreatSteps());

      case BottomBar.bottomBarRoute:
        final index = settings.arguments as int? ?? 0;
        return CupertinoPageRoute(builder: (context) => BottomBar(initialIndex: index));

      case HomeScreen.homeScrennRoute:
        return CupertinoPageRoute(builder: (context) => const HomeScreen());
      case WishlistScreen.wishlistScreenRoute:
        return CupertinoPageRoute(builder: (context) => const WishlistScreen());

      case BrowesPage.browsPageRoute:
        return CupertinoPageRoute(builder: (context) => const BrowesPage());
      case MapScreen.mapScreenRoute:
        return CupertinoPageRoute(builder: (context) => const MapScreen());

      case ProfilePage.profilePageRoute:
        return CupertinoPageRoute(builder: (context) => const ProfilePage());

      case PremiumScreen.premiumScreenRoute:
        return CupertinoPageRoute(builder: (context) => const PremiumScreen());

      case EditProfile.editProfileRoute:
        return CupertinoPageRoute(builder: (context) => const EditProfile());

      case UserProfilePage.profilePageRoute:
        final args = settings.arguments as Map<String, dynamic>?;
        final profileId = args?['profileId'];
        return CupertinoPageRoute(builder: (context) => UserProfilePage(profileId: profileId));

      case MobileLoginScreen.loginRoute:
        return CupertinoPageRoute(builder: (context) => const MobileLoginScreen());

      case EmailLoginScreen.loginRoute:
        return CupertinoPageRoute(builder: (context) => const EmailLoginScreen());

      case NotificationPage.notificationRoute:
        return CupertinoPageRoute(builder: (context) => const NotificationPage());

      case LikeMatchScreen.likeMatchScreenRoute:
        return CupertinoPageRoute(builder: (context) => const LikeMatchScreen());
      case FaqPage.faqRoute:
        return CupertinoPageRoute(builder: (context) => const FaqPage());
      case SearchScreen.searchScreenRoute:
        return CupertinoPageRoute(builder: (context) => const SearchScreen());
      case SettingsScreen.settingsScreenRoute:
        return CupertinoPageRoute(builder: (context) => const SettingsScreen());
      case ConnectionRequestScreen.route:
        return CupertinoPageRoute(builder: (context) => const ConnectionRequestScreen());
      case FindPeopleScreen.findPeopleScreenRoute:
        return CupertinoPageRoute(builder: (context) => const FindPeopleScreen());
      case ImportContactsScanningScreen.importContactsScanningRoute:
        return CupertinoPageRoute(builder: (context) => const ImportContactsScanningScreen());
      case SubscriptionScreen.subscriptionScreenRoute:
        return CupertinoPageRoute(builder: (context) => const SubscriptionScreen());
      case PaymentMethodsScreen.paymentMethodsScreenRoute:
        return CupertinoPageRoute(builder: (context) => const PaymentMethodsScreen());
      case AddNewPaymentScreen.addNewPaymentRoute:
        return CupertinoPageRoute(builder: (context) => const AddNewPaymentScreen());
      case HelpCenterScreen.helpCenterScreenRoute:
        return CupertinoPageRoute(builder: (context) => const HelpCenterScreen());
      case FaqsPage.faqsPageRoute:
        return CupertinoPageRoute(builder: (context) => const FaqsPage());
      case TermsAndConditionsPage.termsAndConditionsPageRoute:
        return CupertinoPageRoute(builder: (context) => const TermsAndConditionsPage());
      case PrivacyPolicyPage.privacyPolicyPageRoute:
        return CupertinoPageRoute(builder: (context) => const PrivacyPolicyPage());
      case ContactUsPage.contactUsPageRoute:
        return CupertinoPageRoute(builder: (context) => const ContactUsPage());
      case AboutNexSpacePage.aboutNexSpacePageRoute:
        return CupertinoPageRoute(builder: (context) => const AboutNexSpacePage());
      case PlanDetils.planRoutes:
        return CupertinoPageRoute(builder: (context) => const PlanDetils());

      case WhoViewedScreen.route:
        return CupertinoPageRoute(builder: (context) => const WhoViewedScreen());

      case BoostProfileScreen.route:
        return CupertinoPageRoute(builder: (context) => const BoostProfileScreen());

      case premium_sub.PremiumPlansScreen.route:
        return CupertinoPageRoute(builder: (context) => const premium_sub.PremiumPlansScreen());

      case SpacesListScreen.route:
        return CupertinoPageRoute(builder: (context) => const SpacesListScreen());

      case SpaceDetailScreen.route:
        final args = settings.arguments as Map<String, dynamic>?;
        final spaceId = args?['spaceId'] as int? ?? 0;
        final qrSource = args?['qrSource'] as String?;
        return CupertinoPageRoute(
          builder: (context) => SpaceDetailScreen(
            spaceId: spaceId,
            qrSource: qrSource,
          ),
        );

      case QrScannerScreen.route:
        final args = settings.arguments as Map<String, dynamic>?;
        final mode = args?['mode'] as String? ?? 'checkin';
        return CupertinoPageRoute(builder: (context) => QrScannerScreen(mode: mode));

      case QrCodeScreen.route:
        final args = settings.arguments as Map<String, dynamic>?;
        return CupertinoPageRoute(
          builder: (context) => QrCodeScreen(
            qrData: args?['qrData'] ?? '',
            title: args?['title'] ?? 'QR Code',
          ),
        );

      case WorkBuddyScreen.route:
        return CupertinoPageRoute(builder: (context) => const WorkBuddyScreen());

      case SkippedUsersScreen.route:
        return CupertinoPageRoute(builder: (context) => const SkippedUsersScreen());

      case DynamicPage.route:
        final args = settings.arguments as Map<String, dynamic>?;
        final title = args?['title'] as String? ?? '';
        final content = args?['content'] as String? ?? '';
        return CupertinoPageRoute(
          builder: (context) => DynamicPage(title: title, content: content),
        );

      default:
        return null;
    }
  }
}
