import 'package:nexspace/modules/home/cubit/home_states_old.dart';
import 'package:nexspace/presentation/widgets/skeleton_loader.dart';
import 'package:nexspace/presentation/screens/BottomNavBar/notification/notification_provider.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nexspace/modules/home/cubit/home_cubit.dart';
import 'package:nexspace/modules/home/cubit/home_swipe_cubit.dart';
import 'package:nexspace/presentation/screens/BottomNavBar/homeProvider/homeprovier.dart';
import 'package:nexspace/modules/notifications/screens/notification_page.dart';
import 'package:nexspace/modules/home/widgets/profile_swipe_card.dart';
import 'package:nexspace/presentation/screens/other/editProfile/editprofile_provider.dart';
import 'package:nexspace/presentation/screens/other/wishlist/wishlist_screen.dart';
import 'package:nexspace/presentation/screens/other/wishlist/wishlist_provider.dart';
import 'package:nexspace/presentation/widgets/custom_image.dart';
import 'package:nexspace/modules/search/screens/search_screen.dart';
import 'package:nexspace/presentation/widgets/main_button.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:nexspace/modules/onboarding/cubit/onboarding_cubit.dart';
import 'package:nexspace/data/models/homemodel.dart';
import 'package:nexspace/core/app_design_system.dart';
import 'package:nexspace/core/config.dart';
import 'package:nexspace/main.dart';
import 'package:nexspace/language/localization/app_localization.dart';
import 'package:nexspace/core/referral_service.dart';
import 'package:nexspace/modules/home/widgets/discovery_hub_filters_sheet.dart';
import 'package:nexspace/modules/home/widgets/no_more_profiles_popup.dart';
import 'package:nexspace/modules/profile/screens/profile_page.dart';
import 'package:nexspace/core/analytics/screen_time_mixin.dart';

class HomeScreen extends StatefulWidget {
  static const String homeScrennRoute = "/homeScreen";
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

int sum = 0;
List selectedItems = [];
List imagelist = [];
List coinlist = [];

class _HomeScreenState extends State<HomeScreen>
    with TickerProviderStateMixin, ScreenTimeMixin, RouteAware {
  @override
  String get analyticsScreenName => 'home_screen';

  late HomeProvider homeProvider;
  late EditProfileProvider editProfileProvider;
  late OnbordingCubit onbordingCubit;
  String? _referralSpaceName;
  bool _showReferralBanner = false;
  int? _lastIndex;

  @override
  void initState() {
    super.initState();

    homeProvider = Provider.of<HomeProvider>(context, listen: false);
    _lastIndex = homeProvider.selectPageIndex;
    editProfileProvider = Provider.of<EditProfileProvider>(
      context,
      listen: false,
    );

    homeProvider.controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );

    homeProvider.animation = Tween<Offset>(
      begin: Offset.zero,
      end: const Offset(-1.0, -1.0),
    ).animate(homeProvider.controller);

    // ✅ RESTORE API CALLS
    BlocProvider.of<HomePageCubit>(context).initforHome(context);
    // initForHome();

    homeProvider.localData(context);
    _checkReferralBanner();

    // createInterstitialAd();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    routeObserver.subscribe(this, ModalRoute.of(context)!);
  }

  @override
  void didPopNext() {
    _checkAndReloadHomeIfNecessary();
  }

  void _checkAndReloadHomeIfNecessary() {
    if (!mounted) return;
    final cubit = BlocProvider.of<HomePageCubit>(context, listen: false);
    if (cubit.state is HomeErrorState ||
        cubit.state is HomeInitState ||
        cubit.state is HomeLoadingState) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          cubit.initforHome(context);
        }
      });
    }
  }

  // initForHome() {
  //   BlocProvider.of<OnbordingCubit>(context).religionApi().then((value) {
  //     editProfileProvider.valuInReligion(value.religionlist!);
  //
  //     BlocProvider.of<OnbordingCubit>(context)
  //         .relationGoalListApi()
  //         .then((value) {
  //       editProfileProvider.valuInrelationShip(value.goallist!);
  //
  //       BlocProvider.of<OnbordingCubit>(context)
  //           .languagelistApi()
  //           .then((value) {
  //         editProfileProvider.valuInLanguage(value.languagelist!);
  //
  //         BlocProvider.of<OnbordingCubit>(context)
  //             .getInterestApi()
  //             .then((value) {
  //           editProfileProvider.valuInIntrest(value.interestlist!);
  //         });
  //       });
  //     });
  //   });
  // }

  String emapty = '';
  String emapty1 = '';

  Future<void> _checkReferralBanner() async {
    final show = await ReferralService().shouldShowBanner;
    if (!show) return;
    final name = await ReferralService().pendingSpaceName;
    if (mounted) {
      setState(() {
        _showReferralBanner = true;
        _referralSpaceName = name;
      });
    }
  }

  @override
  void dispose() {
    routeObserver.unsubscribe(this);
    homeProvider.controller.dispose();
    super.dispose();
  }

  bool ontapvarable = false;

  @override
  Widget build(BuildContext context) {
    homeProvider = Provider.of<HomeProvider>(context);
    onbordingCubit = Provider.of<OnbordingCubit>(context);

    final currentIndex = homeProvider.selectPageIndex;
    if (_lastIndex != null && _lastIndex != 0 && currentIndex == 0) {
      _checkAndReloadHomeIfNecessary();
    }
    _lastIndex = currentIndex;

    return Scaffold(
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(64),
        child: Container(
          color: Theme.of(context).scaffoldBackgroundColor,
          child: SafeArea(
            bottom: false,
            child: SizedBox(
              height: 64,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    // Hamburger
                    GestureDetector(
                      onTap: () => Scaffold.of(context).openDrawer(),
                      child: Icon(
                        Icons.menu_rounded,
                        size: 26,
                        color: Theme.of(context).indicatorColor,
                      ),
                    ),
                    const SizedBox(width: 12),
                    // Pill search bar
                    Expanded(
                      child: GestureDetector(
                        onTap: () => Navigator.pushNamed(
                          context,
                          SearchScreen.searchScreenRoute,
                        ),
                        child: Container(
                          height: 42,
                          decoration: BoxDecoration(
                            color:
                                Theme.of(context).brightness == Brightness.dark
                                ? Colors.white.withOpacity(0.08)
                                : const Color(0xFFF2F5F8),
                            borderRadius: BorderRadius.circular(50),
                          ),
                          padding: const EdgeInsets.symmetric(horizontal: 14),
                          child: Row(
                            children: [
                              Icon(
                                Icons.search_rounded,
                                size: 18,
                                color: LColors.textSecondary,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                AppLocalizations.of(
                                      context,
                                    )?.translate('Search') ??
                                    'Search',
                                style: TextStyle(
                                  color: LColors.textSecondary,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w400,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    // const SizedBox(width: 12),
                    // const _ActiveStatusToggle(),
                    const SizedBox(width: 16),
                    // Favorite / Wishlist
                    Consumer<WishlistProvider>(
                      builder: (context, wishlistProvider, _) {
                        return GestureDetector(
                          onTap: () {
                            wishlistProvider.clearNewItemBadge();
                            Navigator.pushNamed(
                              context,
                              WishlistScreen.wishlistScreenRoute,
                            );
                          },
                          child: Badge(
                            isLabelVisible: wishlistProvider.hasNewItem,
                            backgroundColor: Colors.red,
                            child: Icon(
                              Icons.favorite_border_rounded,
                              size: 24,
                              color: Theme.of(context).indicatorColor,
                            ),
                          ),
                        );
                      },
                    ),
                    const SizedBox(width: 16),
                    // Notification with badge
                    Consumer<NotificationProvider>(
                      builder: (context, notifProvider, _) {
                        final unread = notifProvider.unreadCount;
                        return GestureDetector(
                          onTap: () => Navigator.pushNamed(
                            context,
                            NotificationPage.notificationRoute,
                          ),
                          child: Badge(
                            isLabelVisible: unread > 0,
                            label: Text(
                              unread > 9 ? '9+' : '$unread',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 9,
                              ),
                            ),
                            backgroundColor: Colors.red,
                            child: Icon(
                              Icons.notifications_outlined,
                              size: 24,
                              color: Theme.of(context).indicatorColor,
                            ),
                          ),
                        );
                      },
                    ),
                    const SizedBox(width: 14),
                    // Profile avatar
                    GestureDetector(
                      onTap: () => Navigator.pushNamed(
                        context,
                        ProfilePage.profilePageRoute,
                      ),
                      child: Stack(
                        children: [
                          Container(
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(color: LColors.teal, width: 2),
                            ),
                            child: ClipOval(
                              child: CustomRoundedImage(
                                imageUrl:
                                    homeProvider
                                        .userlocalData
                                        .userLogin
                                        ?.profilePic ??
                                    '',
                                radius: 18,
                                userName:
                                    homeProvider
                                        .userlocalData
                                        .userLogin
                                        ?.name ??
                                    '',
                              ),
                            ),
                          ),
                          if (homeProvider
                                  .userlocalData
                                  .userLogin
                                  ?.onlineStatus ==
                              1)
                            Positioned(
                              right: 0,
                              bottom: 0,
                              child: Container(
                                width: 10,
                                height: 10,
                                decoration: BoxDecoration(
                                  color: Colors.green,
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: Colors.white,
                                    width: 1.5,
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Column(
        children: [
          // const OfflineBanner(),
          if (_showReferralBanner) _buildReferralBanner(),
          // Filter bar - only visible when home complete state is loaded
          BlocBuilder<HomePageCubit, HomePageStates>(
            builder: (context, state) {
              if (state is HomeCompleteState) {
                return _buildFilterBar(context);
              }
              return const SizedBox.shrink();
            },
          ),
          Expanded(
            child: BlocBuilder<HomePageCubit, HomePageStates>(
              builder: (context, state) {
                if (state is HomeLoadingState) {
                  return const HomeCardSkeleton();
                }

                if (state is HomeCompleteState) {
                  final homeData = state.homeData;

                  if (homeData.profilelist == null ||
                      homeData.profilelist!.isEmpty) {
                    print('Home Screen: Empty profile list detected');
                    // Only show popup if user is on Home tab (index 0)
                    final homeProvider = context.read<HomeProvider>();
                    if (homeProvider.selectPageIndex == 0) {
                      // Use cubit's new state management to determine if popup should show
                      final cubit = context.read<HomePageCubit>();
                      print(
                        'Home Screen: Calling shouldShowNoMoreProfilesPopup',
                      );
                      if (cubit.shouldShowNoMoreProfilesPopup(homeData)) {
                        print(
                          'Home Screen: Popup should show, scheduling callback',
                        );
                        WidgetsBinding.instance.addPostFrameCallback((_) {
                          print('Home Screen: Executing popup callback');
                          // _showNoMoreProfilesPopup(context);
                        });
                      } else {
                        print(
                          'Home Screen: Popup should NOT show according to cubit',
                        );
                      }
                    } else {
                      print('Home Screen: Not on Home tab, skipping popup');
                    }
                    return _buildEmptyState(context);
                  }

                  return _buildHomeContent(homeData);
                }

                if (state is HomeErrorState) {
                  return _buildErrorState(context, state.error);
                }

                return const IgnorePointer(child: SizedBox.shrink());
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReferralBanner() {
    final spaceName = _referralSpaceName ?? 'a NexSpace Space';
    return Dismissible(
      key: const Key('referral_banner'),
      direction: DismissDirection.up,
      onDismissed: (_) async {
        await ReferralService().dismissBanner();
        if (mounted) setState(() => _showReferralBanner = false);
      },
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [LColors.teal, Color(0xFF264682)],
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
          ),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          children: [
            const Icon(
              Icons.qr_code_scanner_rounded,
              color: Colors.white,
              size: 22,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                "You joined via $spaceName 🎉",
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                ),
              ),
            ),
            GestureDetector(
              onTap: () async {
                await ReferralService().dismissBanner();
                if (mounted) setState(() => _showReferralBanner = false);
              },
              child: const Icon(
                Icons.close_rounded,
                color: Colors.white70,
                size: 18,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    final cubit = context.read<HomePageCubit>();
    final hasFilters =
        cubit.industry.isNotEmpty ||
        cubit.seniority.isNotEmpty ||
        cubit.skills.isNotEmpty ||
        cubit.languages.isNotEmpty ||
        cubit.distanceKm != null ||
        cubit.ageMin != null ||
        cubit.ageMax != null ||
        (cubit.gender != null && cubit.gender != 'Any');

    return RefreshIndicator(
      onRefresh: () async {
        await cubit.initforHome(context, forceRefresh: true);
      },
      color: LColors.teal,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: Container(
          height: MediaQuery.of(context).size.height - 220,
          padding: const EdgeInsets.all(20.0),
          child: Column(
            children: [
              const Spacer(),
              Icon(
                hasFilters
                    ? Icons.filter_alt_off_outlined
                    : Icons.search_off_outlined,
                size: 64,
                color: LColors.teal.withOpacity(0.5),
              ),
              const SizedBox(height: 20),
              Text(
                AppLocalizations.of(context)?.translate("No New Profiles") ??
                    "No New Profiles",
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 8),
              Text(
                hasFilters
                    ? (AppLocalizations.of(context)?.translate(
                            "Try adjusting or clearing your filters to see more profiles.",
                          ) ??
                          "Try adjusting or clearing your filters to see more profiles.")
                    : (AppLocalizations.of(context)?.translate(
                            "Change your preferences to expand your search and see new profiles.",
                          ) ??
                          "Change your preferences to expand your search and see new profiles."),
                style: Theme.of(context).textTheme.bodyMedium,
                textAlign: TextAlign.center,
              ),
              const Spacer(),
              if (hasFilters) ...[
                MainButton(
                  title:
                      AppLocalizations.of(
                        context,
                      )?.translate("Clear Filters") ??
                      "Clear Filters",
                  bgColor: LColors.teal,
                  titleColor: Colors.white,
                  onTap: () {
                    // Use cubit's proper filter clearing method
                    cubit.clearAllFilters();

                    // Reload without filters
                    cubit.initforHome(context, forceRefresh: true);

                    // Reset flag after 5 seconds to allow future popups
                    Future.delayed(const Duration(seconds: 5), () {
                      cubit.resetClearingFiltersFlag();
                    });
                  },
                ),
                const SizedBox(height: 12),
              ],
              MainButton(
                title:
                    AppLocalizations.of(context)?.translate("Refresh") ??
                    "Refresh",
                bgColor: hasFilters ? LColors.tealBorder : LColors.teal,
                titleColor: hasFilters ? LColors.tealDark : Colors.white,
                onTap: () {
                  cubit.initforHome(context, forceRefresh: true);
                },
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildErrorState(BuildContext context, String error) {
    final cubit = context.read<HomePageCubit>();
    return RefreshIndicator(
      onRefresh: () async {
        await cubit.initforHome(context, forceRefresh: true);
      },
      color: LColors.teal,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: Container(
          height: MediaQuery.of(context).size.height - 220,
          padding: const EdgeInsets.all(20.0),
          child: Column(
            children: [
              const Spacer(),
              Icon(
                Icons.error_outline_rounded,
                size: 64,
                color: LColors.teal.withOpacity(0.5),
              ),
              const SizedBox(height: 20),
              Text(
                AppLocalizations.of(context)?.translate("Connection Error") ??
                    "Connection Error",
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 8),
              Text(
                error.contains("Unable to get location")
                    ? (AppLocalizations.of(context)?.translate(
                            "Please check your location services and permissions, then try again.",
                          ) ??
                          "Please check your location services and permissions, then try again.")
                    : error,
                style: Theme.of(context).textTheme.bodyMedium,
                textAlign: TextAlign.center,
              ),
              const Spacer(),
              MainButton(
                title:
                    AppLocalizations.of(context)?.translate("Try Again") ??
                    "Try Again",
                bgColor: LColors.teal,
                titleColor: Colors.white,
                onTap: () {
                  cubit.initforHome(context, forceRefresh: true);
                },
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  static bool _isPopupShowing = false;

  void _showNoMoreProfilesPopup(BuildContext context) {
    if (_isPopupShowing) return; // Prevent multiple popups
    _isPopupShowing = true;

    final cubit = context.read<HomePageCubit>();
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => NoMoreProfilesPopup(
        onRefresh: () {
          print('Popup refresh callback called');
          cubit.initforHome(context, forceRefresh: true);
        },
      ),
    ).then((_) {
      _isPopupShowing = false; // Reset when dialog closes
    });
  }

  Widget _buildCardNavigator(HomeModel homeData) {
    final cubit = context.read<HomeSwipeCubit>();
    final profiles = homeData.profilelist!;

    return BlocBuilder<HomeSwipeCubit, int>(
      builder: (context, currentIndex) {
        if (currentIndex >= profiles.length) {
          final homeCubit = BlocProvider.of<HomePageCubit>(context);
          if (!homeCubit.hasMore) {
            return NoMoreProfilesPopup(
              isInline: true,
              onRefresh: () {
                homeCubit.initforHome(context, forceRefresh: true);
              },
            );
          }
          // All profiles viewed — try to load next page
          WidgetsBinding.instance.addPostFrameCallback((_) {
            final homeProvider = context.read<HomeProvider>();
            // Only show popup if user is on Home tab (index 0)
            if (homeProvider.selectPageIndex == 0) {
              if (homeCubit.hasMore) {
                // Load next page
                cubit.resetIndex();
                homeCubit.loadNextPage(context);
              }
            } else {
              // Not on Home tab, just reset index
              if (homeCubit.hasMore) {
                cubit.resetIndex();
                homeCubit.loadNextPage(context);
              } else {
                cubit.resetIndex();
              }
            }
          });
          return const Center(child: CircularProgressIndicator());
        }

        final profile = profiles[currentIndex];

        return AnimatedSwitcher(
          duration: const Duration(milliseconds: 320),
          transitionBuilder: (child, animation) {
            final slideIn =
                Tween<Offset>(
                  begin: const Offset(0.18, 0),
                  end: Offset.zero,
                ).animate(
                  CurvedAnimation(
                    parent: animation,
                    curve: Curves.easeOutCubic,
                  ),
                );
            return FadeTransition(
              opacity: animation,
              child: SlideTransition(position: slideIn, child: child),
            );
          },
          child: Padding(
            key: ValueKey(profile.profileId ?? currentIndex),
            padding: EdgeInsets.only(
              bottom: MediaQuery.of(context).padding.bottom + 16,
            ),
            child: UserProfileCard(
              profile: profile,
              index: currentIndex,
              homeData: homeData,
              homeProvider: homeProvider,
              onNext: () {
                cubit.swipeLeft(homeData, context);
              },
              onConnect: () {
                cubit.swipeRight(homeData, context);
              },
              onLike: () {
                context.read<WishlistProvider>().toggleWishlist(
                  profile.profileId!,
                );
              },
              isLiked: context.watch<WishlistProvider>().isInWishlist(
                profile.profileId!,
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildFilterBar(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: BlocBuilder<HomePageCubit, HomePageStates>(
              builder: (context, state) {
                if (state is! HomeCompleteState) return const SizedBox.shrink();
                final firstName =
                    (homeProvider.userlocalData.userLogin?.name ?? '')
                        .split(' ')
                        .first;
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (firstName.isNotEmpty)
                      Text(
                        'Hey, $firstName 👋',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: LColors.textSecondary,
                          fontSize: 16,
                        ),
                      ),
                    const SizedBox(height: 2),
                    Text(
                      AppLocalizations.of(
                            context,
                          )?.translate('Recommend profiles') ??
                          'Recommend profiles',
                      style: Theme.of(context).textTheme.headlineSmall
                          ?.copyWith(fontSize: 18, fontWeight: FontWeight.w700),
                    ),
                  ],
                );
              },
            ),
          ),
          BlocBuilder<HomePageCubit, HomePageStates>(
            builder: (context, _) {
              final cubit = context.read<HomePageCubit>();
              final hasFilters =
                  cubit.industry.isNotEmpty ||
                  cubit.seniority.isNotEmpty ||
                  cubit.skills.isNotEmpty ||
                  cubit.languages.isNotEmpty ||
                  cubit.distanceKm != null ||
                  cubit.ageMin != null ||
                  (cubit.gender != null && cubit.gender != 'Any');
              return GestureDetector(
                onTap: () => showDiscoveryHubFiltersSheet(context),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    color: hasFilters
                        ? LColors.teal.withOpacity(0.12)
                        : (Theme.of(context).brightness == Brightness.dark
                              ? Colors.white.withOpacity(0.08)
                              : const Color(0xFFF2F5F8)),
                    borderRadius: BorderRadius.circular(50),
                    border: Border.all(
                      color: hasFilters
                          ? LColors.teal.withOpacity(0.4)
                          : Colors.transparent,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.tune_rounded,
                        size: 15,
                        color: hasFilters
                            ? LColors.teal
                            : Theme.of(context).indicatorColor,
                      ),
                      const SizedBox(width: 5),
                      Text(
                        hasFilters ? 'Filtered' : 'Filter',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: hasFilters
                              ? LColors.teal
                              : Theme.of(context).indicatorColor,
                        ),
                      ),
                      if (hasFilters) ...[
                        const SizedBox(width: 4),
                        Container(
                          width: 6,
                          height: 6,
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            color: LColors.teal,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildHomeContent(HomeModel homeData) {
    return _buildCardNavigator(homeData);
  }
}

class Indicator extends StatelessWidget {
  final bool isActive;
  const Indicator({super.key, required this.isActive});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(2),
      child: Container(
        height: isActive ? 6 : 6,
        width: isActive ? 15 : 6,
        decoration: BoxDecoration(
          color: isActive ? LColors.tealDark : LColors.tealBorder,
          borderRadius: BorderRadius.circular(8),
        ),
      ),
    );
  }
}

class MarqueeWidget extends StatefulWidget {
  final String text;
  final double velocity;

  const MarqueeWidget({super.key, required this.text, this.velocity = 100.0});

  @override
  _MarqueeWidgetState createState() => _MarqueeWidgetState();
}

class _MarqueeWidgetState extends State<MarqueeWidget> {
  late ScrollController _scrollController;
  late double _screenWidth;
  late double _textWidth;
  late final GlobalKey _textKey;

  @override
  void initState() {
    super.initState();
    _textKey = GlobalKey();
    _scrollController = ScrollController();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _calculateDimensions();
    });
  }

  void _calculateDimensions() {
    final RenderBox renderBoxText =
        _textKey.currentContext!.findRenderObject() as RenderBox;
    _textWidth = renderBoxText.size.width;
    _screenWidth = MediaQuery.of(context).size.width;
    _startScrolling();
  }

  void _startScrolling() {
    final double scrollLength = _textWidth + _screenWidth;
    _scrollController
        .animateTo(
          scrollLength,
          duration: Duration(seconds: (scrollLength / widget.velocity).round()),
          curve: Curves.linear,
        )
        .then((_) {
          if (mounted) {
            _scrollController.jumpTo(0.0);
            _startScrolling();
          }
        });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      controller: _scrollController,
      child: Row(
        children: [Text(widget.text, key: _textKey, style: const TextStyle())],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Actively Interactive / Open to Events status pill toggle
// ─────────────────────────────────────────────────────────────────────────────
class _ActiveStatusToggle extends StatefulWidget {
  const _ActiveStatusToggle();

  @override
  State<_ActiveStatusToggle> createState() => _ActiveStatusToggleState();
}

class _ActiveStatusToggleState extends State<_ActiveStatusToggle> {
  static const _options = [
    _StatusOption(
      label: "Inactive",
      icon: Icons.do_not_disturb_on_outlined,
      color: Colors.grey,
    ),
    _StatusOption(
      label: "Actively Interactive",
      icon: Icons.bolt_rounded,
      color: Color(0xFF1D9E75),
    ),
    _StatusOption(
      label: "Open to Events",
      icon: Icons.event_available_rounded,
      color: Color(0xFF1A5FA8),
    ),
  ];

  Future<void> _toggle(BuildContext ctx, int newStatus) async {
    ctx.read<HomeProvider>().updateStatus(newStatus);
    try {
      await dioClient.post(
        "${Config.baseUrlApi}${Config.toggleVisibility}",
        data: {
          "uid": preferences.uid,
          "visibility": newStatus == 0 ? 0 : 1,
          "status_type": newStatus == 2 ? "events" : "interactive",
        },
      );
    } catch (_) {}
  }

  void _showPicker(BuildContext ctx) {
    final currentStatus = ctx.read<HomeProvider>().currentStatus;
    showModalBottomSheet(
      context: ctx,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetCtx) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Set your status",
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 6),
            const Text(
              "Let others know if you're open to connecting",
              style: TextStyle(fontSize: 13, color: Colors.grey),
            ),
            const SizedBox(height: 20),
            ..._options.asMap().entries.map((e) {
              final i = e.key;
              final opt = e.value;
              final isActive = currentStatus == i;
              return ListTile(
                leading: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: isActive
                        ? opt.color.withOpacity(0.15)
                        : Colors.grey.shade100,
                  ),
                  child: Icon(
                    opt.icon,
                    color: isActive ? opt.color : Colors.grey,
                    size: 20,
                  ),
                ),
                title: Text(
                  opt.label,
                  style: TextStyle(
                    fontWeight: isActive ? FontWeight.w700 : FontWeight.w400,
                    color: isActive ? opt.color : null,
                  ),
                ),
                trailing: isActive
                    ? Icon(
                        Icons.check_circle_rounded,
                        color: opt.color,
                        size: 20,
                      )
                    : null,
                onTap: () {
                  _toggle(ctx, i);
                  Navigator.pop(sheetCtx);
                },
              );
            }),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final status = context.watch<HomeProvider>().currentStatus;
    final opt = _options[status.clamp(0, 2)];
    return GestureDetector(
      onTap: () => _showPicker(context),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: opt.color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(50),
          border: Border.all(color: opt.color.withOpacity(0.3)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: opt.color,
              ),
            ),
            const SizedBox(width: 7),
            Text(
              opt.label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: opt.color,
              ),
            ),
            const SizedBox(width: 5),
            Icon(Icons.keyboard_arrow_down_rounded, size: 16, color: opt.color),
          ],
        ),
      ),
    );
  }
}

class _StatusOption {
  final String label;
  final IconData icon;
  final Color color;
  const _StatusOption({
    required this.label,
    required this.icon,
    required this.color,
  });
}
