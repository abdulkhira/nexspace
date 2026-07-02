import 'package:nexspace/modules/home/cubit/home_cubit.dart';
import 'package:nexspace/modules/home/cubit/home_swipe_cubit.dart';
import 'package:nexspace/modules/auth/cubit/auth_cubit.dart';
import 'package:nexspace/modules/connections/cubit/connection_cubit.dart';
import 'package:nexspace/modules/profile/cubit/edit_profile_cubit.dart';
import 'package:nexspace/modules/settings/cubit/language_cubit.dart';
import 'package:nexspace/modules/map/cubit/map_cubit.dart';
import 'package:nexspace/modules/nexspaces/cubit/match_cubit.dart';
import 'package:nexspace/modules/onboarding/cubit/onboarding_cubit.dart';
import 'package:nexspace/modules/settings/cubit/theme_cubit.dart';
import 'package:nexspace/core/network/dio_client.dart';
import 'package:nexspace/core/network/prefrences.dart';
import 'package:nexspace/core/routes.dart';
import 'package:nexspace/firebase_notification_helper.dart';
import 'package:nexspace/firebase_options.dart';
import 'package:nexspace/language/localization/app_localization_setup.dart';
import 'package:nexspace/presentation/firebase/chatting_provider.dart';
import 'package:nexspace/presentation/screens/BottomNavBar/homeProvider/homeprovier.dart';
import 'package:nexspace/presentation/screens/BottomNavBar/map/near_by_user_provider.dart';
import 'package:nexspace/presentation/screens/BottomNavBar/match/matchprovider.dart';
import 'package:nexspace/presentation/screens/BottomNavBar/notification/notification_provider.dart';
import 'package:nexspace/presentation/screens/other/editProfile/editprofile_provider.dart';
import 'package:nexspace/presentation/screens/other/likeMatch/likematch_provider.dart';
import 'package:nexspace/presentation/screens/other/premium/premium_provider.dart';
import 'package:nexspace/presentation/screens/other/premium/subscription_provider.dart';
import 'package:nexspace/presentation/screens/other/profileAbout/detailprovider.dart';
import 'package:nexspace/presentation/screens/other/profileScreen/profile_provider.dart';
import 'package:nexspace/presentation/screens/other/profileScreen/user_profile_provider.dart';
import 'package:nexspace/presentation/screens/other/search/search_provider.dart';
import 'package:nexspace/presentation/screens/other/wishlist/wishlist_provider.dart';
import 'package:nexspace/modules/spaces/provider/space_provider.dart';
import 'package:nexspace/presentation/screens/splash_bording/onBordingProvider/onbording_provider.dart';
import 'package:nexspace/presentation/screens/splash_bording/splash_screen.dart';
import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:stream_chat_flutter/stream_chat_flutter.dart';
import 'package:stream_chat_localizations/stream_chat_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:nexspace/modules/settings/cubit/theme_state.dart';
import 'package:nexspace/modules/settings/cubit/premium_cubit.dart';

Preferences preferences = Preferences();
DioClient dioClient = DioClient();
final StreamChatClient streamChatClient =
    StreamChatClient('qsq2yafxs2yg', logLevel: Level.INFO);

/// Global route observer — used by [ScreenTimeMixin] and for analytics.
final RouteObserver<ModalRoute<void>> routeObserver =
    RouteObserver<ModalRoute<void>>();

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // cameras = await availableCameras();
  // MobileAds.instance.initialize();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  await Preferences().init();
  FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);
  runApp(const MyApp());
  initializeNotifications();
  listenFCM();
  loadFCM();
  SharedPreferences prefs = await SharedPreferences.getInstance();
  prefs.setDouble("rediuse", 0);
}

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (context) => ThemeBloc()),
        BlocProvider(create: (context) => AuthCubit()),
        BlocProvider(create: (context) => OnbordingCubit()),
        BlocProvider(create: (context) => HomePageCubit()),
        BlocProvider(create: (context) => HomeSwipeCubit()),
        BlocProvider(create: (context) => EditProfileCubit()),
        BlocProvider(create: (context) => MatchCubit()),
        BlocProvider(create: (context) => ConnectionCubit()),
        BlocProvider(create: (context) => MapCubit()),
        BlocProvider(create: (context) => LanguageCubit()),
        BlocProvider(create: (context) => PremiumBloc()),
      ],
      child: BlocBuilder<ThemeBloc, ThemeState>(builder: (context, theme) {
        return BlocBuilder<LanguageCubit, LanguageState>(
            buildWhen: (previous, current) => previous != current,
            builder: (context, languageState) {
              return MultiProvider(
                  providers: [
                    ChangeNotifierProvider(
                        create: (context) => OnBordingProvider()),
                    ChangeNotifierProvider(
                        create: (context) => DetailProvider()),
                    ChangeNotifierProvider(create: (context) => HomeProvider()),
                    ChangeNotifierProvider(
                        create: (context) => NotificationProvider()),
                    ChangeNotifierProvider(
                        create: (context) => WishlistProvider()),
                    ChangeNotifierProvider(
                        create: (context) => SearchProvider()),
                    ChangeNotifierProvider(
                        create: (context) => NearByUserProvider()),
                    ChangeNotifierProvider(
                        create: (context) => ProfileProvider()),
                    ChangeNotifierProvider(
                        create: (context) => EditProfileProvider()),
                    ChangeNotifierProvider(
                        create: (context) => MatchProvider()),
                    ChangeNotifierProvider(
                        create: (context) => UserProfileProvider()),
                    ChangeNotifierProvider(
                        create: (context) => LikeMatchProvider()),
                    ChangeNotifierProvider(
                        create: (context) => ChattingProvider(),
                        lazy: false),
                    ChangeNotifierProvider(
                        create: (context) => SpaceProvider()),
                    // ChangeNotifierProvider(create: (context) => VcProvider()),
                    // ChangeNotifierProvider(create: (context) => AudioCallProvider()),
                    ChangeNotifierProvider(
                        create: (context) => PremiumProvider()),
                    ChangeNotifierProvider(
                        create: (context) => SubscriptionProvider()),
                  ],
                  child: MaterialApp(
                    debugShowCheckedModeBanner: false,
                    initialRoute: SplashScreen.splashScreenRoute,
                    // home: VideoCallPage(),
                    theme: theme.themeData,
                    navigatorKey: navigatorKey,
                    onGenerateRoute: Routes.onGenerateRoute,
                    navigatorObservers: [
                      FirebaseAnalyticsObserver(
                        analytics: FirebaseAnalytics.instance,
                        nameExtractor: (settings) {
                          // Use the route name as the screen name
                          final name = settings.name;
                          return name != null && name.isNotEmpty
                              ? name
                              : null;
                        },
                        onError: (e) {
                          // Silently swallow — never block navigation
                        },
                      ),
                      routeObserver,
                    ],
                    supportedLocales: AppLocalizationSetup.supportedLanguage,
                    localizationsDelegates: [
                      ...AppLocalizationSetup.localizationsDelegates,
                      GlobalStreamChatLocalizations.delegate,
                    ],
                    localeResolutionCallback:
                        AppLocalizationSetup.localeResolutionCallback,
                    locale: languageState.locale,
                    builder: (context, child) => StreamChat(
                      client: streamChatClient,
                      configData: StreamChatConfigurationData(
                        enforceUniqueReactions: true,
                      ),
                      child: child!,
                    ),
                  ));
            });
      }),
    );
  }
}

