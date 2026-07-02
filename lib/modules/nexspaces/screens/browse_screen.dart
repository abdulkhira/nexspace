import 'dart:async';
import 'dart:ui';

import 'package:nexspace/core/analytics/analytics_service.dart';
import 'package:nexspace/modules/nexspaces/cubit/match_cubit.dart';
import 'package:nexspace/modules/nexspaces/cubit/match_states_old.dart';
import 'package:nexspace/core/config.dart';
import 'package:nexspace/core/app_design_system.dart';
import 'package:nexspace/main.dart';
import 'package:nexspace/presentation/widgets/skeleton_loader.dart';
import 'package:nexspace/presentation/screens/BottomNavBar/match/matchprovider.dart';
import 'package:nexspace/presentation/screens/BottomNavBar/homeProvider/homeprovier.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/svg.dart';
import 'package:nexspace/presentation/widgets/snackbar_helper.dart';
import 'package:nexspace/modules/nexspaces/widgets/connected_user_card.dart';
import 'package:nexspace/modules/spaces/provider/space_provider.dart';
import 'package:nexspace/modules/spaces/screens/space_detail_screen.dart';
import 'package:nexspace/data/models/space/space_model.dart';
import 'package:provider/provider.dart';
import 'package:nexspace/language/localization/app_localization.dart';
import 'package:nexspace/presentation/screens/BottomNavBar/match/browse_filters_sheet.dart';
import 'package:nexspace/presentation/screens/other/qr/qr_scanner_screen.dart';

class BrowesPage extends StatefulWidget {
  const BrowesPage({super.key});
  static const browsPageRoute = "/browsPage";
  @override
  State<BrowesPage> createState() => _BrowesPage();
}

class _BrowesPage extends State<BrowesPage> {
  late MatchProvider matchProvider;

  bool networkModeOn = false;
  bool _isVisible = true;
  String _selectedVisibilityOption = "Always ON";
  Timer? _visibilityTimer;

  // Search Bar Option
  final TextEditingController _searchController = TextEditingController();

  // Last known loaded location coordinates
  double? _lastLoadedLat;
  double? _lastLoadedLng;

  // Space Filter Options
  final Set<String> _selectedSpaceTypes = {};
  bool _requireWiFi = false;
  bool _requirePower = false;
  bool _requireDayPass = false;
  bool _requireMeetingRooms = false;
  String _selectedNoiseLevel = 'Any';
  int _minCapacity = 0;

  @override
  void initState() {
    super.initState();
    print("suryooooo");
    matchProvider = Provider.of<MatchProvider>(context, listen: false);
    matchProvider.matchInit(context);
    _searchController.addListener(_onSearchChanged);

    // Listen to HomeProvider updates for dynamic location resolution
    final homeProvider = Provider.of<HomeProvider>(context, listen: false);
    _isVisible = homeProvider.currentStatus != 0;
    _selectedVisibilityOption = _isVisible ? "Always ON" : "Turn OFF";
    homeProvider.addListener(_onHomeProviderChanged);

    // Defer space loading to avoid setState during build
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final latVal = homeProvider.lat;
      final lngVal = homeProvider.lng;
      if (latVal != null && lngVal != null) {
        final double? parsedLat = double.tryParse(latVal.toString());
        final double? parsedLng = double.tryParse(lngVal.toString());
        if (parsedLat != null && parsedLng != null) {
          _lastLoadedLat = parsedLat;
          _lastLoadedLng = parsedLng;
          _loadSpaces();
        }
      }
    });
    AnalyticsService.logBrowseScreenViewed();
  }

  void _onSearchChanged() {
    setState(() {});
  }

  void _onHomeProviderChanged() {
    final homeProvider = Provider.of<HomeProvider>(context, listen: false);
    final latVal = homeProvider.lat;
    final lngVal = homeProvider.lng;
    if (latVal != null && lngVal != null) {
      final double? parsedLat = double.tryParse(latVal.toString());
      final double? parsedLng = double.tryParse(lngVal.toString());
      if (parsedLat != null && parsedLng != null) {
        if (parsedLat != _lastLoadedLat || parsedLng != _lastLoadedLng) {
          _lastLoadedLat = parsedLat;
          _lastLoadedLng = parsedLng;
          _loadSpaces();
          // Re-trigger user load when location is resolved to get sorted user listings
          matchProvider.callAllApi(context);
        }
      }
    }
  }

  @override
  void dispose() {
    _searchController.removeListener(_onSearchChanged);
    _searchController.dispose();
    _visibilityTimer?.cancel();
    try {
      final homeProvider = Provider.of<HomeProvider>(context, listen: false);
      homeProvider.removeListener(_onHomeProviderChanged);
    } catch (_) {}
    super.dispose();
  }

  Future<void> _loadSpaces() async {
    final homeProvider = Provider.of<HomeProvider>(context, listen: false);
    final spaceProvider = Provider.of<SpaceProvider>(context, listen: false);
    await spaceProvider.fetchSpaces(
      uid: preferences.uid,
      lat: homeProvider.lat,
      lng: homeProvider.lng,
      distanceKm: 50,
      spaceTypes: _selectedSpaceTypes.toList(),
      minCapacity: _minCapacity,
      wifi: _requireWiFi,
      power: _requirePower,
      dayPass: _requireDayPass,
      meetingRooms: _requireMeetingRooms,
      noise: _selectedNoiseLevel,
    );
  }

  bool ontapvarable = false;

  @override
  Widget build(BuildContext context) {
    matchProvider = Provider.of<MatchProvider>(context);
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: PreferredSize(
        preferredSize: Size.fromHeight(MediaQuery.of(context).padding.top + 64),
        child: SafeArea(
          bottom: false,
          child: Container(
            margin: const EdgeInsets.only(top: 8, bottom: 6),
            padding: const EdgeInsets.symmetric(horizontal: 16),
            color: Theme.of(context).scaffoldBackgroundColor,
            child: Row(
              children: [
                // Title
                Text(
                  AppLocalizations.of(context)?.translate("My Connections") ??
                      "My Connections",
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                    fontSize: 20,
                  ),
                ),
                const SizedBox(width: 10),
                Spacer(),
                // Pill search bar
                // Expanded(
                //   child: GestureDetector(
                //     onTap: () => Navigator.pushNamed(context, SearchScreen.searchScreenRoute),
                //     child: Container(
                //       height: 42,
                //       decoration: BoxDecoration(
                //         color: Theme.of(context).brightness == Brightness.dark
                //             ? Colors.white.withOpacity(0.08)
                //             : const Color(0xFFF2F5F8),
                //         borderRadius: BorderRadius.circular(50),
                //       ),
                //       padding: const EdgeInsets.symmetric(horizontal: 14),
                //       child: Row(
                //         children: [
                //           SvgPicture.asset(
                //             "assets/icons/Search.svg",
                //             height: 16, width: 16,
                //             colorFilter: ColorFilter.mode(LColors.textSecondary, BlendMode.srcIn),
                //           ),
                //           const SizedBox(width: 8),
                //           Text(
                //             AppLocalizations.of(context)?.translate("Search") ?? "Search",
                //             style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                //                   color: LColors.textSecondary, fontSize: 14),
                //           ),
                //         ],
                //       ),
                //     ),
                //   ),
                // ),
                // const SizedBox(width: 8),
                _appBarIconBtn(
                  onTap: () {
                    Navigator.pushNamed(
                      context,
                      QrScannerScreen.route,
                      arguments: {'mode': 'join_space'},
                    );
                  },
                  child: const Icon(
                    Icons.qr_code_scanner_rounded,
                    color: LColors.teal,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 8),
                // Filter button
                (() {
                  final matchCubit = context.watch<MatchCubit>();
                  final hasSpaceFilters =
                      _selectedSpaceTypes.isNotEmpty ||
                      _requireWiFi ||
                      _requirePower ||
                      _requireDayPass ||
                      _requireMeetingRooms ||
                      _selectedNoiseLevel != 'Any' ||
                      _minCapacity > 0;
                  final hasNexSpaceFilters =
                      matchCubit.industry.isNotEmpty ||
                      matchCubit.seniority.isNotEmpty ||
                      matchCubit.skills.isNotEmpty ||
                      matchCubit.languages.isNotEmpty ||
                      matchCubit.distanceKm != null ||
                      matchCubit.locationScope != null ||
                      matchCubit.ageMin != null ||
                      matchCubit.ageMax != null ||
                      (matchCubit.gender != null && matchCubit.gender != 'Any');
                  final isFilterActive = matchProvider.selectIndex == 0
                      ? hasNexSpaceFilters
                      : hasSpaceFilters;

                  return _appBarIconBtn(
                    isActive: isFilterActive,
                    onTap: () {
                      if (matchProvider.selectIndex == 0) {
                        showNexSpacesFiltersSheet(context);
                      } else {
                        _showSpacesFilterSheet(context);
                      }
                    },
                    child: SvgPicture.asset(
                      "assets/icons/Filter.svg",
                      height: 20,
                      width: 20,
                      colorFilter: ColorFilter.mode(
                        isFilterActive
                            ? LColors.teal
                            : Theme.of(context).indicatorColor,
                        BlendMode.srcIn,
                      ),
                    ),
                  );
                })(),
                const SizedBox(width: 4),
                // Network switch
                // _appBarIconBtn(
                //   onTap: _showVisibilityOptions,
                //   child: Row(
                //     mainAxisSize: MainAxisSize.min,
                //     children: [
                //       NetworkSwitch(
                //         value: _isVisible,
                //         onChanged: (value) => _showVisibilityOptions(),
                //       ),
                //     ],
                //   ),
                // ),
              ],
            ),
          ),
        ),
      ),
      body: BlocConsumer<MatchCubit, MatchStates>(
        builder: (context, state) {
          final isDark = Theme.of(context).brightness == Brightness.dark;
          if (state is MatchCompleteState) {
            return SafeArea(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Segment buttons for NexSpaces and Spaces
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 12,
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: _segmentButton(
                            context,
                            0,
                            AppLocalizations.of(
                                  context,
                                )?.translate("Connections") ??
                                "Connections",
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _segmentButton(
                            context,
                            1,
                            AppLocalizations.of(context)?.translate("Spaces") ??
                                "Spaces",
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Search Bar
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
                    child: Container(
                      height: 46,
                      decoration: BoxDecoration(
                        color: Theme.of(context).brightness == Brightness.dark
                            ? Colors.white.withOpacity(0.08)
                            : const Color(0xFFF2F5F8),
                        borderRadius: BorderRadius.circular(50),
                        border: Border.all(
                          color: Theme.of(context).brightness == Brightness.dark
                              ? Colors.white.withOpacity(0.05)
                              : const Color(0xFFE2E8F0),
                          width: 1,
                        ),
                      ),
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Row(
                        children: [
                          SvgPicture.asset(
                            "assets/icons/Search.svg",
                            height: 16,
                            width: 16,
                            colorFilter: ColorFilter.mode(
                              _searchController.text.isNotEmpty
                                  ? LColors.teal
                                  : LColors.textSecondary,
                              BlendMode.srcIn,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: TextField(
                              controller: _searchController,
                              style: Theme.of(
                                context,
                              ).textTheme.bodyMedium?.copyWith(fontSize: 14),
                              decoration: InputDecoration(
                                hintText: matchProvider.selectIndex == 0
                                    ? (AppLocalizations.of(
                                            context,
                                          )?.translate("Search Connections...") ??
                                          "Search Connections...")
                                    : (AppLocalizations.of(
                                            context,
                                          )?.translate("Search Spaces...") ??
                                          "Search Spaces..."),
                                hintStyle: TextStyle(
                                  color: LColors.textSecondary.withOpacity(0.7),
                                  fontSize: 14,
                                ),
                                border: InputBorder.none,
                                isDense: true,
                                contentPadding: EdgeInsets.zero,
                              ),
                            ),
                          ),
                          if (_searchController.text.isNotEmpty)
                            GestureDetector(
                              onTap: () {
                                _searchController.clear();
                              },
                              child: Container(
                                padding: const EdgeInsets.all(4),
                                decoration: BoxDecoration(
                                  color: LColors.textSecondary.withOpacity(0.2),
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.close_rounded,
                                  size: 14,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                  // if (matchProvider.selectIndex == 1) _buildActiveFiltersBar(),
                  // Content based on selected tab
                  Builder(
                    builder: (context) {
                      if (matchProvider.selectIndex == 0) {
                        // Show Users
                        return BrowseUserWidget(
                          userList: state.browseUsersModel.userList ?? [],
                          matchProvider: matchProvider,
                          searchQuery: _searchController.text,
                          onClearSearch: () {
                            _searchController.clear();
                          },
                        );
                      } else {
                        // Show Spaces
                        return Consumer<SpaceProvider>(
                          builder: (context, spaceProvider, _) {
                            if (spaceProvider.isLoading &&
                                spaceProvider.spaces.isEmpty) {
                              return const Expanded(
                                child: Center(
                                  child: CircularProgressIndicator(
                                    color: LColors.teal,
                                  ),
                                ),
                              );
                            }
                            final filteredSpaces = _getFilteredSpaces(
                              spaceProvider.spaces,
                            );
                            return Expanded(
                              child: RefreshIndicator(
                                onRefresh: _loadSpaces,
                                color: LColors.teal,
                                child:
                                    spaceProvider.error != null &&
                                        spaceProvider.spaces.isEmpty
                                    ? SingleChildScrollView(
                                        physics:
                                            const AlwaysScrollableScrollPhysics(),
                                        child: Container(
                                          height:
                                              MediaQuery.of(
                                                context,
                                              ).size.height -
                                              240,
                                          alignment: Alignment.center,
                                          child: _buildEmptyState(
                                            icon: Icons.error_outline_rounded,
                                            title: 'Something went wrong',
                                            subtitle: spaceProvider.error!,
                                            showRetry: true,
                                            onRetry: _loadSpaces,
                                          ),
                                        ),
                                      )
                                    : filteredSpaces.isEmpty
                                    ? SingleChildScrollView(
                                        physics:
                                            const AlwaysScrollableScrollPhysics(),
                                        child: Container(
                                          height:
                                              MediaQuery.of(
                                                context,
                                              ).size.height -
                                              240,
                                          alignment: Alignment.center,
                                          child:
                                              _searchController.text.isNotEmpty
                                              ? _buildEmptyState(
                                                  icon:
                                                      Icons.search_off_rounded,
                                                  title:
                                                      AppLocalizations.of(
                                                        context,
                                                      )?.translate(
                                                        'No spaces match search',
                                                      ) ??
                                                      'No spaces match search',
                                                  subtitle:
                                                      AppLocalizations.of(
                                                        context,
                                                      )?.translate(
                                                        'Try checking your spelling or typing a different name',
                                                      ) ??
                                                      'Try checking your spelling or typing a different name',
                                                  showRetry: true,
                                                  retryLabel:
                                                      AppLocalizations.of(
                                                        context,
                                                      )?.translate(
                                                        'Clear Search',
                                                      ) ??
                                                      'Clear Search',
                                                  onRetry: () {
                                                    _searchController.clear();
                                                  },
                                                )
                                              : _buildEmptyState(
                                                  icon: Icons
                                                      .location_off_outlined,
                                                  title:
                                                      AppLocalizations.of(
                                                        context,
                                                      )?.translate(
                                                        'No spaces found matching filters',
                                                      ) ??
                                                      'No spaces found matching filters',
                                                  subtitle:
                                                      AppLocalizations.of(
                                                        context,
                                                      )?.translate(
                                                        'Try adjusting your filter settings',
                                                      ) ??
                                                      'Try adjusting your filter settings',
                                                  showRetry: true,
                                                  onRetry: _loadSpaces,
                                                ),
                                        ),
                                      )
                                    : ListView.builder(
                                        physics:
                                            const AlwaysScrollableScrollPhysics(),
                                        padding: const EdgeInsets.fromLTRB(
                                          16,
                                          4,
                                          16,
                                          16,
                                        ),
                                        itemCount: filteredSpaces.length,
                                        itemBuilder: (context, index) {
                                          final space = filteredSpaces[index];
                                          return _buildSpaceCard(
                                            context,
                                            space,
                                          );
                                        },
                                      ),
                              ),
                            );
                          },
                        );
                      }
                    },
                  ),
                ],
              ),
            );
          } else if (state is MatchErrorState) {
            // Show empty content on error (not spinner) to avoid crash on back
            return SafeArea(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 12,
                    ),
                    child: Text(
                      "Connections",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: isDark ? Colors.white : LColors.textPrimary,
                      ),
                    ),
                  ),
                  Expanded(
                    child: _buildEmptyState(
                      icon: Icons.wifi_off_rounded,
                      title: "Couldn't load profiles",
                      subtitle: "Check your connection and try again",
                      showRetry: true,
                      onRetry: () => matchProvider.callAllApi(context),
                    ),
                  ),
                ],
              ),
            );
          } else {
            // Loading state - use skeleton
            return const BrowseGridSkeleton();
          }
        },
        listener: (context, state) {
          if (state is MatchErrorState) {
            SnackbarHelper.showError(context, state.error);
          }
        },
      ),
    );
  }

  void _showVisibilityOptions() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Visibility on Map",
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
                fontSize: 20,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              "Control how long you appear to others nearby",
              style: TextStyle(fontSize: 14, color: LColors.textSecondary),
            ),
            const SizedBox(height: 16),
            _visibilityOption(
              "Turn OFF",
              Icons.visibility_off_rounded,
              null,
              Colors.red.shade400,
            ),
            _visibilityOption(
              "30 minutes",
              Icons.timer_outlined,
              const Duration(minutes: 30),
              LColors.teal,
            ),
            _visibilityOption(
              "1 hour",
              Icons.timer_outlined,
              const Duration(hours: 1),
              LColors.teal,
            ),
            _visibilityOption(
              "3 hours",
              Icons.timer_outlined,
              const Duration(hours: 3),
              LColors.teal,
            ),
            _visibilityOption(
              "Always ON",
              Icons.visibility_rounded,
              const Duration(days: 365),
              Colors.green,
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  Widget _visibilityOption(
    String label,
    IconData icon,
    Duration? duration,
    Color color,
  ) {
    final bool isSelected = _selectedVisibilityOption == label;
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 4),
      decoration: BoxDecoration(
        color: isSelected ? color.withOpacity(0.08) : Colors.transparent,
        border: Border.all(
          color: isSelected ? color.withOpacity(0.3) : Colors.transparent,
          width: 1.5,
        ),
        borderRadius: BorderRadius.circular(12),
      ),
      child: ListTile(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        leading: Icon(
          icon,
          color: isSelected ? color : color.withOpacity(0.7),
          size: 24,
        ),
        title: Text(
          label,
          style: TextStyle(
            fontSize: 16,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
            color: isSelected ? color : null,
          ),
        ),
        trailing: isSelected
            ? Icon(Icons.check_circle_rounded, color: color, size: 22)
            : null,
        onTap: () async {
          Navigator.pop(context);
          await _setVisibility(duration != null, duration, label);
        },
      ),
    );
  }

  Future<void> _setVisibility(
    bool visible,
    Duration? autoOffAfter, [
    String? optionLabel,
  ]) async {
    _visibilityTimer?.cancel();
    setState(() {
      _isVisible = visible;
      _selectedVisibilityOption =
          optionLabel ?? (visible ? "Always ON" : "Turn OFF");
    });
    AnalyticsService.logVisibilityToggled(
      visible ? 'on' : 'off',
      durationMinutes: autoOffAfter != null && autoOffAfter.inDays < 365
          ? autoOffAfter.inMinutes
          : null,
    );

    try {
      await dioClient.post(
        "${Config.baseUrlApi}${Config.toggleVisibility}",
        data: {"uid": preferences.uid, "visibility": visible ? 1 : 2},
      );
    } catch (_) {}

    // Refresh browse feed so visibility change is reflected immediately
    if (mounted) {
      final matchCubit = context.read<MatchCubit>();
      matchCubit
          .getConnectedUsers(
            context,
            filters: matchCubit.getActiveFilters(),
            forceRefresh: true,
          )
          .then((m) {
            matchCubit.completeState(m);
          });
    }

    if (visible && autoOffAfter != null && autoOffAfter.inDays < 365) {
      _visibilityTimer = Timer(
        autoOffAfter,
        () => _setVisibility(false, null, "Turn OFF"),
      );
    }
  }

  Widget _appBarIconBtn({
    required VoidCallback onTap,
    required Widget child,
    bool isActive = false,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 40,
        padding: const EdgeInsets.symmetric(horizontal: 10),
        constraints: const BoxConstraints(minWidth: 40),
        decoration: BoxDecoration(
          color: isActive
              ? LColors.teal.withOpacity(0.12)
              : (Theme.of(context).brightness == Brightness.dark
                    ? Colors.white.withOpacity(0.08)
                    : const Color(0xFFF2F5F8)),
          borderRadius: BorderRadius.circular(50),
          border: Border.all(
            color: isActive
                ? LColors.teal.withOpacity(0.4)
                : Colors.transparent,
          ),
        ),
        child: Center(child: child),
      ),
    );
  }

  Widget _segmentButton(BuildContext context, int index, String label) {
    final isSelected = matchProvider.selectIndex == index;
    return GestureDetector(
      onTap: () {
        matchProvider.updateIndex(index);
        _searchController.clear();
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        height: 44,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(50),
          color: isSelected ? LColors.teal : const Color(0xFFF2F5F8),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: LColors.teal.withOpacity(0.25),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ]
              : [],
        ),
        child: Text(
          label,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: isSelected ? Colors.white : LColors.textSecondary,
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState({
    required IconData icon,
    required String title,
    required String subtitle,
    bool showRetry = false,
    String? retryLabel,
    VoidCallback? onRetry,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                color: isDark
                    ? const Color(0xFF1A2733)
                    : const Color(0xFFF2F5F8),
                borderRadius: BorderRadius.circular(50),
              ),
              child: Icon(icon, size: 48, color: LColors.teal.withOpacity(0.6)),
            ),
            const SizedBox(height: 24),
            Text(
              title,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: isDark ? Colors.white : const Color(0xFF0D1B26),
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              subtitle,
              style: TextStyle(
                fontSize: 14,
                color: LColors.textSecondary,
                height: 1.5,
              ),
              textAlign: TextAlign.center,
            ),
            if (showRetry && onRetry != null) ...[
              const SizedBox(height: 24),
              GestureDetector(
                onTap: onRetry,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: LColors.teal,
                    borderRadius: BorderRadius.circular(50),
                    boxShadow: [
                      BoxShadow(
                        color: LColors.teal.withOpacity(0.35),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        retryLabel?.contains('Clear') == true
                            ? Icons.clear
                            : Icons.refresh,
                        color: Colors.white,
                        size: 18,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        retryLabel ?? 'Retry',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildSpaceCard(BuildContext context, SpaceModel space) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final hasBanner = space.banner != null && space.banner!.isNotEmpty;
    final distanceText = space.distanceKm != null
        ? '${space.distanceKm!.toStringAsFixed(1)} km'
        : 'Nearby';

    return GestureDetector(
      onTap: () {
        Navigator.pushNamed(
          context,
          SpaceDetailScreen.route,
          arguments: {'spaceId': space.spaceId},
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF1A2733) : Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.06),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Banner Image
            ClipRRect(
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(20),
              ),
              child: hasBanner
                  ? Container(
                      height: 140,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        image: DecorationImage(
                          image: NetworkImage(space.banner!),
                          fit: BoxFit.cover,
                        ),
                      ),
                    )
                  : Container(
                      height: 140,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            const Color(0xFF05678D),
                            const Color(0xFF003A54),
                          ],
                        ),
                      ),
                      child: Center(
                        child: Icon(
                          Icons.location_on,
                          size: 52,
                          color: Colors.white.withOpacity(0.3),
                        ),
                      ),
                    ),
            ),
            // Content
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Space Type Badge
                  if (space.spaceType != null)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: LColors.teal.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(50),
                      ),
                      child: Text(
                        space.spaceType!.name ?? 'Space',
                        style: TextStyle(
                          color: LColors.teal,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  const SizedBox(height: 12),
                  // Title
                  Text(
                    space.title ?? 'Unnamed Space',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                      color: isDark ? Colors.white : const Color(0xFF0D1B26),
                    ),
                  ),
                  if (space.description != null &&
                      space.description!.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      space.description!,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12,
                        color: isDark
                            ? const Color(0xFF9DB8C9)
                            : const Color(0xFF4A6074),
                        height: 1.4,
                      ),
                    ),
                  ],
                  const SizedBox(height: 12),
                  // Info Row
                  Row(
                    children: [
                      Icon(Icons.near_me, size: 14, color: LColors.teal),
                      const SizedBox(width: 4),
                      Text(
                        distanceText,
                        style: TextStyle(
                          fontSize: 12,
                          color: LColors.textSecondary,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Icon(Icons.people, size: 14, color: LColors.teal),
                      const SizedBox(width: 4),
                      Text(
                        '${space.currentUsersCount ?? 0} inside',
                        style: TextStyle(
                          fontSize: 12,
                          color: LColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  // Enter Button
                  GestureDetector(
                    onTap: () {
                      Navigator.pushNamed(
                        context,
                        SpaceDetailScreen.route,
                        arguments: {'spaceId': space.spaceId},
                      );
                    },
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 11),
                      decoration: BoxDecoration(
                        color: LColors.teal,
                        borderRadius: BorderRadius.circular(50),
                        boxShadow: [
                          BoxShadow(
                            color: LColors.teal.withOpacity(0.35),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.login, size: 15, color: Colors.white),
                          const SizedBox(width: 6),
                          Text(
                            space.isUserInside == true
                                ? 'Inside ✓'
                                : 'Enter Space',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<SpaceModel> _getFilteredSpaces(List<SpaceModel> allSpaces) {
    List<SpaceModel> filtered = allSpaces;

    // Search query filter
    final query = _searchController.text.trim().toLowerCase();
    if (query.isNotEmpty) {
      filtered = filtered.where((space) {
        final title = (space.title ?? '').toLowerCase();
        final description = (space.description ?? '').toLowerCase();
        final spaceType = (space.spaceType?.name ?? '').toLowerCase();
        return title.contains(query) ||
            description.contains(query) ||
            spaceType.contains(query);
      }).toList();
    }

    return filtered;
  }

  Widget _buildActiveFiltersBar() {
    final activeFilters = <String>[];
    if (_selectedSpaceTypes.isNotEmpty) {
      activeFilters.addAll(_selectedSpaceTypes);
    }
    if (_minCapacity > 0) {
      activeFilters.add('Min Cap: $_minCapacity+');
    }
    if (_requireWiFi) activeFilters.add('WiFi 📶');
    if (_requirePower) activeFilters.add('Power 🔌');
    if (_requireDayPass) activeFilters.add('Day Pass 🎫');
    if (_requireMeetingRooms) activeFilters.add('Meeting Rooms 👥');
    if (_selectedNoiseLevel != 'Any')
      activeFilters.add('Noise: $_selectedNoiseLevel');

    if (activeFilters.isEmpty) return const SizedBox.shrink();

    return Container(
      height: 44,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          Expanded(
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: activeFilters.length,
              itemBuilder: (context, index) {
                return Container(
                  margin: const EdgeInsets.only(right: 8, top: 4, bottom: 4),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: LColors.teal.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(15),
                    border: Border.all(color: LColors.teal.withOpacity(0.2)),
                  ),
                  child: Center(
                    child: Text(
                      activeFilters[index],
                      style: const TextStyle(
                        color: LColors.teal,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          TextButton(
            onPressed: () {
              setState(() {
                _selectedSpaceTypes.clear();
                _minCapacity = 0;
                _requireWiFi = false;
                _requirePower = false;
                _requireDayPass = false;
                _requireMeetingRooms = false;
                _selectedNoiseLevel = 'Any';
              });
              _loadSpaces();
            },
            child: const Text(
              'Clear All',
              style: TextStyle(
                color: LColors.primary,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showSpacesFilterSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            final isDark = Theme.of(context).brightness == Brightness.dark;
            final provider = Provider.of<SpaceProvider>(context, listen: false);
            final availableTypes = provider.allSpaceTypes;

            return Container(
              height: MediaQuery.of(context).size.height * 0.75,
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF111E28) : Colors.white,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(20),
                ),
              ),
              child: Column(
                children: [
                  // Header
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 16,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.close),
                          onPressed: () => Navigator.pop(context),
                        ),
                        Text(
                          'Filter Spaces',
                          style: Theme.of(context).textTheme.titleLarge
                              ?.copyWith(fontWeight: FontWeight.bold),
                        ),
                        TextButton(
                          onPressed: () {
                            setSheetState(() {
                              _selectedSpaceTypes.clear();
                              _minCapacity = 0;
                              _requireWiFi = false;
                              _requirePower = false;
                              _requireDayPass = false;
                              _requireMeetingRooms = false;
                              _selectedNoiseLevel = 'Any';
                            });
                          },
                          child: const Text(
                            'Reset',
                            style: TextStyle(color: LColors.teal),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Divider(height: 1),

                  // Content
                  Expanded(
                    child: ListView(
                      padding: const EdgeInsets.all(20),
                      children: [
                        // Space Types Selection
                        const Text(
                          'Space Type',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: availableTypes.map((type) {
                            final isSelected = _selectedSpaceTypes.contains(
                              type,
                            );
                            return FilterChip(
                              label: Text(type),
                              selected: isSelected,
                              onSelected: (selected) {
                                setSheetState(() {
                                  if (selected) {
                                    _selectedSpaceTypes.add(type);
                                  } else {
                                    _selectedSpaceTypes.remove(type);
                                  }
                                });
                              },
                              selectedColor: LColors.teal.withOpacity(0.2),
                              checkmarkColor: LColors.teal,
                              labelStyle: TextStyle(
                                color: isSelected
                                    ? LColors.teal
                                    : (isDark
                                          ? Colors.white70
                                          : Colors.black87),
                                fontWeight: isSelected
                                    ? FontWeight.bold
                                    : FontWeight.normal,
                              ),
                            );
                          }).toList(),
                        ),
                        const SizedBox(height: 24),

                        // Capacity Slider
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Minimum Capacity',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              _minCapacity == 0
                                  ? 'Any'
                                  : '$_minCapacity+ seats',
                              style: const TextStyle(
                                color: LColors.teal,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        Slider(
                          value: _minCapacity.toDouble(),
                          min: 0,
                          max: 150,
                          divisions: 15,
                          activeColor: LColors.teal,
                          inactiveColor: LColors.teal.withOpacity(0.2),
                          onChanged: (val) {
                            setSheetState(() {
                              _minCapacity = val.round();
                            });
                          },
                        ),
                        const SizedBox(height: 20),

                        // Amenities Switches
                        const Text(
                          'Amenities & Features',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 12),
                        _buildSwitchTile(
                          icon: Icons.wifi,
                          title: 'High-speed Internet (WiFi)',
                          value: _requireWiFi,
                          onChanged: (val) {
                            setSheetState(() => _requireWiFi = val);
                          },
                        ),
                        _buildSwitchTile(
                          icon: Icons.power,
                          title: 'Power Outlets (Charging)',
                          value: _requirePower,
                          onChanged: (val) {
                            setSheetState(() => _requirePower = val);
                          },
                        ),
                        _buildSwitchTile(
                          icon: Icons.card_membership,
                          title: 'Day Pass Available',
                          value: _requireDayPass,
                          onChanged: (val) {
                            setSheetState(() => _requireDayPass = val);
                          },
                        ),
                        _buildSwitchTile(
                          icon: Icons.meeting_room,
                          title: 'Meeting Rooms',
                          value: _requireMeetingRooms,
                          onChanged: (val) {
                            setSheetState(() => _requireMeetingRooms = val);
                          },
                        ),
                        const SizedBox(height: 24),

                        // Noise Level
                        const Text(
                          'Noise Level Preference',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: ['Any', 'Quiet', 'Moderate', 'Lively'].map((
                            level,
                          ) {
                            final isSelected = _selectedNoiseLevel == level;
                            return Expanded(
                              child: Container(
                                margin: const EdgeInsets.symmetric(
                                  horizontal: 4,
                                ),
                                child: ChoiceChip(
                                  label: Text(
                                    level,
                                    style: const TextStyle(fontSize: 12),
                                  ),
                                  selected: isSelected,
                                  onSelected: (selected) {
                                    if (selected) {
                                      setSheetState(() {
                                        _selectedNoiseLevel = level;
                                      });
                                    }
                                  },
                                  selectedColor: LColors.teal.withOpacity(0.2),
                                  labelStyle: TextStyle(
                                    color: isSelected
                                        ? LColors.teal
                                        : (isDark
                                              ? Colors.white70
                                              : Colors.black87),
                                    fontWeight: isSelected
                                        ? FontWeight.bold
                                        : FontWeight.normal,
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ],
                    ),
                  ),

                  // Apply Button
                  const Divider(height: 1),
                  Padding(
                    padding: const EdgeInsets.all(20),
                    child: SizedBox(
                      width: double.infinity,
                      child: LPrimaryButton(
                        label: 'Apply Filters',
                        icon: Icons.filter_list,
                        onTap: () {
                          setState(() {});
                          _loadSpaces();
                          Navigator.pop(context);
                        },
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildSwitchTile({
    required IconData icon,
    required String title,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return SwitchListTile(
      secondary: Icon(icon, color: LColors.teal, size: 20),
      title: Text(title, style: const TextStyle(fontSize: 14)),
      value: value,
      onChanged: onChanged,
      activeColor: LColors.teal,
      contentPadding: EdgeInsets.zero,
    );
  }
}
