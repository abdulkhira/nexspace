import 'dart:developer';

import 'package:geolocator/geolocator.dart';
import 'package:nexspace/core/analytics/analytics_service.dart';
import 'package:nexspace/modules/home/cubit/home_states_old.dart';
import 'package:nexspace/core/config.dart';
import 'package:nexspace/core/network/dio_client.dart';
import 'package:nexspace/data/localdatabase.dart';
import 'package:nexspace/data/models/homemodel.dart';
import 'package:nexspace/main.dart';
import 'package:nexspace/presentation/screens/BottomNavBar/homeProvider/homeprovier.dart';
import 'package:nexspace/presentation/screens/splash_bording/onBordingProvider/onbording_provider.dart';
import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nexspace/presentation/widgets/snackbar_helper.dart';
import 'package:provider/provider.dart';
import 'package:flutter/material.dart';
import 'package:nexspace/presentation/screens/other/premium/premium_provider.dart';
import 'package:nexspace/core/app_design_system.dart';

enum LocationScope {
  nearby,
  city,
  country,
}

class HomePageCubit extends Cubit<HomePageStates> {
  HomePageCubit() : super(HomeInitState());

  final DioClient _api = DioClient();

  double? lat;
  double? long;
  int _currentPage = 1;
  bool _hasMore = true;
  bool _isLoadingMore = false;
  bool _isClearingFilters = false;
  bool _isApplyingFilters = false;

  bool get hasMore => _hasMore;
  bool get isClearingFilters => _isClearingFilters;
  bool get isApplyingFilters => _isApplyingFilters;

  // Filter state (mirrors MatchCubit)
  double? distanceKm;
  final Set<String> industry = {};
  final Set<String> seniority = {};
  final Set<String> skills = {};
  double? ageMin;
  double? ageMax;
  String? gender;
  final Set<String> languages = {};

  LocationScope? locationScope;

  Map<String, dynamic> get _activeFilters {
    final filters = <String, dynamic>{};
    final hasFilters = locationScope != null ||
        distanceKm != null ||
        industry.isNotEmpty ||
        seniority.isNotEmpty ||
        skills.isNotEmpty ||
        ageMin != null ||
        ageMax != null ||
        (gender != null && gender != 'Any') ||
        languages.isNotEmpty;

    if (!hasFilters) return filters;

    // Modern keys
    if (locationScope != null) filters['location_scope'] = locationScope!.name;
    if (distanceKm != null) filters['distance_km'] = distanceKm;
    if (industry.isNotEmpty) filters['industry'] = industry.toList();
    if (seniority.isNotEmpty) filters['seniority'] = seniority.toList();
    if (skills.isNotEmpty) filters['skills'] = skills.toList();
    if (ageMin != null) filters['age_min'] = ageMin?.round();
    if (ageMax != null) filters['age_max'] = ageMax?.round();
    if (gender != null && gender != 'Any') filters['gender'] = gender;
    if (languages.isNotEmpty) filters['languages'] = languages.toList();

    // Legacy keys mapping for compatibility
    filters['radius_search'] = distanceKm != null ? distanceKm!.round().toString() : "";
    
    String searchPreference = 'BOTH';
    if (gender == 'Male') {
      searchPreference = 'MALE';
    } else if (gender == 'Female') {
      searchPreference = 'FEMALE';
    } else if (gender == 'Other') {
      searchPreference = 'OTHER';
    }
    filters['search_preference'] = searchPreference;

    filters['minage'] = ageMin != null ? ageMin!.round().toString() : "18";
    filters['maxage'] = ageMax != null ? ageMax!.round().toString() : "100";
    filters['language'] = languages.isNotEmpty ? languages.join(",") : "";
    
    // Default placeholders for required filter fields
    filters['religion'] = "-1";
    filters['relation_goal'] = "-1";
    filters['is_verify'] = "-1";
    filters['interest'] = "";

    return filters;
  }

  Future<void> getCurrentLatAndLong(context) async {
    try {
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      
      if (permission == LocationPermission.always || permission == LocationPermission.whileInUse) {
        Position position = await locateUser();
        lat = position.latitude;
        long = position.longitude;
        Provider.of<OnBordingProvider>(context, listen: false).lat = lat;
        Provider.of<OnBordingProvider>(context, listen: false).long = long;
      } else {
        print("Location permission not granted: $permission");
      }
    } catch (e) {
      print("Error getting location: ${e.toString()}");
    }
  }

  Future<Position> locateUser() async {
    return Geolocator.getCurrentPosition(desiredAccuracy: LocationAccuracy.high);
  }

  initforHome(context, {bool forceRefresh = false}) async {
    _currentPage = 1;
    _hasMore = true;
    if (state is! HomeCompleteState) emit(HomeLoadingState());
    try {
      double? lat = Provider.of<OnBordingProvider>(context, listen: false).lat;
      double? long = Provider.of<OnBordingProvider>(context, listen: false).long;
      
      if (lat == null || long == null || lat == 0.0 || long == 0.0) {
        final homeProv = Provider.of<HomeProvider>(context, listen: false);
        final parsedLat = double.tryParse(homeProv.lat.toString());
        final parsedLng = double.tryParse(homeProv.lng.toString());
        if (parsedLat != null && parsedLng != null && parsedLat != 0.0 && parsedLng != 0.0) {
          lat = parsedLat;
          long = parsedLng;
          Provider.of<OnBordingProvider>(context, listen: false).lat = lat;
          Provider.of<OnBordingProvider>(context, listen: false).long = long;
        }
      }

      if (lat == null || long == null || lat == 0.0 || long == 0.0) {
        try {
          await getCurrentLatAndLong(context);
          lat = Provider.of<OnBordingProvider>(context, listen: false).lat;
          long = Provider.of<OnBordingProvider>(context, listen: false).long;
        } catch (e) {
          print("Silently ignored location fetch error in initforHome: $e");
        }
      }

      // If location is still null/0.0, use dummy coords so filters and browsing still work
      final finalLat = (lat ?? 0.0).toString();
      final finalLng = (long ?? 0.0).toString();

      getHomeData(uid: preferences.uid, lat: finalLat, long: finalLng, context: context, forceRefresh: forceRefresh);
    } catch (e) {
      emit(HomeErrorState(e.toString()));
    }
  }

  Future<void> loadNextPage(context) async {
    if (!_hasMore || _isLoadingMore) return;
    _isLoadingMore = true;
    _currentPage++;
    try {
      double? lat = Provider.of<OnBordingProvider>(context, listen: false).lat;
      double? long = Provider.of<OnBordingProvider>(context, listen: false).long;
      final finalLat = (lat ?? 0.0).toString();
      final finalLng = (long ?? 0.0).toString();
      await getHomeData(
        uid: preferences.uid,
        lat: finalLat,
        long: finalLng,
        context: context,
        page: _currentPage,
      );
    } catch (_) {}
    _isLoadingMore = false;
  }

  Future<HomeModel> getHomeData(
      {required String uid, required String lat, required String long, required context, int page = 1, bool forceRefresh = false}) async {
    try {
      final filters = _activeFilters;
      final hasFilters = filters.isNotEmpty;
      final endpoint = Config.homeData;

      // Use correct endpoint and request body parameters
      final body = <String, dynamic>{
        "uid": uid, 
        "lats": lat, 
        "longs": long, 
        "page": page,
        if (hasFilters) ...filters,
      };

      HomeModel? result;
      bool streamYieldedData = false;

      log('=== Starting API Call ===');
      log('URL: ${Config.baseUrlApi}$endpoint');
      log('Request body: $body');
      log('forceRefresh: $forceRefresh');
      
      try {
        await for (var data in _api.swrPost("${Config.baseUrlApi}$endpoint", data: body, forceRefresh: forceRefresh)) {
          streamYieldedData = true;
          log('=== API Response Processing ===');
          log('Raw data: $data');
          final homeData = HomeModel.fromJson(data);
          log('Parsed homeData profilelist: ${homeData.profilelist}');
          log('Parsed homeData profilelist.isEmpty: ${homeData.profilelist?.isEmpty}');
          log('Parsed homeData profilelist.length: ${homeData.profilelist?.length}');
          
          _currentPage = homeData.currentPage ?? page;
          _hasMore = homeData.hasMore ?? false;

          Preferences.setDatawithKeyFromLocal(key: "currency", data: data["currency"]);
          if (data["deep_link_base_url"] != null) {
            preferences.deepLinkBaseUrl = data["deep_link_base_url"].toString();
          }
          log('Emitting HomeCompleteState with empty profile list');
          emit(HomeCompleteState(homeData));
          log('=== End API Response Processing ===');
          
          // Check if context is still mounted before accessing providers
          if (context.mounted) {
            try {
              Provider.of<PremiumProvider>(context, listen: false).selectedPlan = int.parse(homeData.planId.toString());
              Provider.of<HomeProvider>(context, listen: false).currency = homeData.currency;
            } catch (e) {
              log("***:- Error accessing providers: ${e.toString()}");
            }
          } else {
            log('Context is not mounted, skipping provider updates');
          }
          result = homeData;
        }
      } catch (e) {
        log('Error in API stream: $e');
        rethrow;
      }

      log('=== Stream Completed ===');
      log('Stream yielded data: $streamYieldedData');
      log('Final result: $result');
      
      // If stream didn't yield any data but we know the API call was successful,
      // we need to handle this case. Let's try a direct API call as fallback.
      if (!streamYieldedData && result == null) {
        log('Stream did not yield data, trying direct API call as fallback');
        try {
          final response = await _api.post("${Config.baseUrlApi}$endpoint", data: body);
          if (response.statusCode == 200 && response.data["Result"] == true) {
            final homeData = HomeModel.fromJson(response.data);
            log('Fallback API Response Processing ===');
            log('Raw data: ${response.data}');
            log('Parsed homeData profilelist: ${homeData.profilelist}');
            log('Parsed homeData profilelist.isEmpty: ${homeData.profilelist?.isEmpty}');
            log('Parsed homeData profilelist.length: ${homeData.profilelist?.length}');
            
            _currentPage = homeData.currentPage ?? page;
            _hasMore = homeData.hasMore ?? false;

            Preferences.setDatawithKeyFromLocal(key: "currency", data: response.data["currency"]);
            if (response.data["deep_link_base_url"] != null) {
              preferences.deepLinkBaseUrl = response.data["deep_link_base_url"].toString();
            }
            log('Emitting HomeCompleteState with empty profile list (fallback)');
            emit(HomeCompleteState(homeData));
            log('=== End Fallback API Response Processing ===');
            
            // Reset the clearing filters flag after fallback API call completes
            resetClearingFiltersFlag();
            log('_isClearingFilters flag reset after fallback API call');
            
            // Check if context is still mounted before accessing providers
            if (context.mounted) {
              try {
                Provider.of<PremiumProvider>(context, listen: false).selectedPlan = int.parse(homeData.planId.toString());
                Provider.of<HomeProvider>(context, listen: false).currency = homeData.currency;
              } catch (e) {
                log("***:- Error accessing providers: ${e.toString()}");
              }
            } else {
              log('Context is not mounted, skipping provider updates');
            }
            result = homeData;
          }
        } catch (e) {
          log('Fallback API call failed: $e');
        }
      }
      
      return result ?? HomeModel.fromJson({});
    } catch (e) {
      emit(HomeErrorState(e.toString()));
      rethrow;
    }
  }

  Future delUnlikeApi(context) async {
    try {
      Map data = {
        "uid": Provider.of<HomeProvider>(context, listen: false).uid,
      };
      Response response = await _api.post("${Config.baseUrlApi}${Config.delUnlike}", data: data);
      if (response.statusCode == 200) {
        initforHome(context);
        Navigator.pop(context);
      }
    } catch (e) {
      emit(HomeErrorState(e.toString()));
      rethrow;
    }
  }

  Future<bool> profileLikeDislikeApi(
    context, {
    required String uid,
    required String proId,
    required String action,
    lat,
    long,
  }) async {
    try {
      Map data = {"uid": uid, "profile_id": proId, "action": action};

      Response response = await _api.post("${Config.baseUrlApi}${Config.likeDislike}", data: data);

      if (response.statusCode == 200) {
        if (response.data["Result"] == true) {
          final isMatch = response.data["is_match"] == 1;
          // Track the swipe action
          if (action == 'LIKE') {
            AnalyticsService.logProfileCardLiked(proId);
            if (isMatch) AnalyticsService.logMatchCreated(proId);
          } else {
            AnalyticsService.logProfileCardSkipped(proId);
          }
          return isMatch;
        } else {
          SnackbarHelper.showError(context, response.data["ResponseMsg"]);
        }
      }
    } catch (e) {
      print(e);
    }
    return false;
  }

  Future<bool> sendConnectRequestApi(
    context, {
    required String uid,
    required String receiverId,
    String? note,
  }) async {
    try {
      Map data = {"uid": uid, "receiver_id": receiverId, "note": note ?? ""};

      Response response = await _api.post(
        "${Config.baseUrlApi}/connection/send",
        data: data,
      );

      if (response.statusCode == 200) {
        if (response.data["Result"] == true) {
          AnalyticsService.logConnectRequestSent(
            receiverId,
            hasNote: note != null && note.isNotEmpty,
          );
          SnackbarHelper.showSuccess(context, response.data["ResponseMsg"] ?? "Request sent");
          return true;
        } else {
          final msg = response.data["ResponseMsg"]?.toString() ?? "Failed";
          if (msg.toLowerCase().contains("limit") || msg.toLowerCase().contains("subscribe") || msg.toLowerCase().contains("premium")) {
            if (context.mounted) {
              _showConnectionLimitModal(context, msg);
            }
          } else {
            SnackbarHelper.showError(context, msg);
          }
        }
      }
    } catch (e) {
      print("Send Connect Error: $e");
      String errorMessage = "Something went wrong";
      final errStr = e.toString();
      if (errStr.startsWith("Exception: ")) {
        errorMessage = errStr.replaceFirst("Exception: ", "");
      } else if (errStr.isNotEmpty) {
        if (errStr.toLowerCase().contains("limit") || errStr.toLowerCase().contains("subscribe") || errStr.toLowerCase().contains("premium")) {
          if (context.mounted) {
            _showConnectionLimitModal(context, errStr);
            return false;
          }
        }
        errorMessage = errStr;
      }
      SnackbarHelper.showError(context, errorMessage);
    }

    return false;
  }

  void _showConnectionLimitModal(BuildContext context, String message) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) {
        final isDark = Theme.of(context).brightness == Brightness.dark;
        return Container(
          decoration: BoxDecoration(
            color: Theme.of(context).scaffoldBackgroundColor,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          ),
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 40),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: LColors.tealBg,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 24),
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  color: LColors.teal.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.person_add_disabled_rounded,
                  size: 40,
                  color: LColors.teal,
                ),
              ),
              const SizedBox(height: 20),
              Text(
                "Connection Limit Reached",
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 20,
                  color: isDark ? Colors.white : Colors.black87,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                message,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 14,
                  color: LColors.textSecondary,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 28),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context);
                    Navigator.pushNamed(context, '/premiumPlansScreen');
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: LColors.teal,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(50),
                    ),
                  ),
                  child: const Text(
                    "Upgrade Plan",
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text(
                  "Maybe Later",
                  style: TextStyle(color: LColors.textSecondary, fontSize: 14),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Future filterHome(
    context, {
    required String uid,
    required String lat,
    required String long,
    required String radiusSearch,
    required String searchPreference,
    required String minage,
    required String maxage,
    required String relationGoal,
    required String interest,
    required String religion,
    required String language,
    required String isverify,
  }) async {
    try {
      Map data = {
        "uid": uid,
        "radius_search": radiusSearch,
        "search_preference": searchPreference,
        "lats": lat,
        "longs": long,
        "minage": minage,
        "maxage": maxage,
        "relation_goal": relationGoal,
        "interest": interest,
        "religion": religion,
        "language": language,
        "is_verify": isverify
      };

      Response response = await _api.post("${Config.baseUrlApi}${Config.filter}", data: data);

      if (response.statusCode == 200) {
        if (response.data["Result"] == true) {
          HomeModel homeData = HomeModel.fromJson(response.data);
          emit(HomeCompleteState(homeData));
        } else {
          SnackbarHelper.showError(context, response.data["ResponseMsg"]);
        }
      }
    } catch (e) {
      emit(HomeErrorState(e.toString()));
      rethrow;
    }
  }

  Future planDataApi(context, uid) async {
    Map data = {"uid": uid};
    try {
      Response response = await _api.post("${Config.baseUrlApi}${Config.userInfo}", data: data);
      if (response.statusCode == 200) {
        if (response.data["Result"] == true) {
          return response.data["direct_chat"];
        }
      }
    } catch (e) {
      print(e);
    }
  }

  // Clear all filters with proper state management
  void clearAllFilters() {
    _isClearingFilters = true;
    distanceKm = null;
    industry.clear();
    seniority.clear();
    skills.clear();
    ageMin = null;
    ageMax = null;
    gender = null;
    languages.clear();
    locationScope = null;
    AnalyticsService.logFilterReset();
    
    // Auto-reset the flag after a delay to prevent it from getting stuck
    Future.delayed(const Duration(seconds: 5), () {
      resetClearingFiltersFlag();
    });
  }

  // Reset clearing filters flag
  void resetClearingFiltersFlag() {
    _isClearingFilters = false;
  }

  // Set applying filters flag
  void setApplyingFiltersFlag(bool value) {
    _isApplyingFilters = value;
  }

  // Check if should show popup based on state
  bool shouldShowNoMoreProfilesPopup(HomeModel homeData) {
    print('=== shouldShowNoMoreProfilesPopup Debug ===');
    print('_isClearingFilters: $_isClearingFilters');
    print('_isApplyingFilters: $_isApplyingFilters');
    print('profilelist: ${homeData.profilelist}');
    print('profilelist.isEmpty: ${homeData.profilelist?.isEmpty}');
    print('profilelist == null: ${homeData.profilelist == null}');
    
    // Don't show popup if currently clearing filters
    if (_isClearingFilters) {
      print('Returning false: Currently clearing filters');
      return false;
    }
    
    // Don't show popup if currently applying filters
    if (_isApplyingFilters) {
      print('Returning false: Currently applying filters');
      return false;
    }
    
    // Show popup if profile list is empty or null
    final shouldShow = homeData.profilelist == null || homeData.profilelist!.isEmpty;
    print('Final result: $shouldShow');
    print('=== End Debug ===');
    return shouldShow;
  }
}
