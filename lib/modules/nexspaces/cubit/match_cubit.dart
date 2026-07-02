import 'package:nexspace/modules/nexspaces/cubit/match_states_old.dart';
import 'package:nexspace/modules/home/cubit/home_cubit.dart';
import 'package:nexspace/core/config.dart';
import 'package:nexspace/core/network/dio_client.dart';
import 'package:nexspace/data/models/browse_users_model.dart';
import 'package:nexspace/data/models/favoritelistmodel.dart';
import 'package:nexspace/data/models/likememodel.dart';
import 'package:nexspace/data/models/newmatchmodel.dart';
import 'package:nexspace/data/models/passedmodel.dart';
import 'package:nexspace/main.dart';
import 'package:nexspace/presentation/screens/BottomNavBar/homeProvider/homeprovier.dart';
import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nexspace/presentation/widgets/snackbar_helper.dart';
import 'package:provider/provider.dart';

class MatchCubit extends Cubit<MatchStates> {
  MatchCubit() : super(MatchInitState());

  final DioClient _api = DioClient();

  double? distanceKm;
  LocationScope? locationScope;
  final Set<String> industry = {};
  final Set<String> seniority = {};
  final Set<String> skills = {};
  double? ageMin;
  double? ageMax;
  String? gender;
  final Set<String> languages = {};

  Map<String, dynamic> getActiveFilters() {
    return {
      if (locationScope != null) "location_scope": locationScope!.name,
      if (distanceKm != null) "distance_km": distanceKm?.round(),
      if (industry.isNotEmpty) "industry": industry.toList(),
      if (seniority.isNotEmpty) "seniority": seniority.toList(),
      if (skills.isNotEmpty) "skills": skills.toList(),
      if (ageMin != null) "age_min": ageMin?.round(),
      if (ageMax != null) "age_max": ageMax?.round(),
      if (gender != null && gender != 'Any') "gender": gender,
      if (languages.isNotEmpty) "languages": languages.toList(),
    };
  }

  // Cached last results — preserved across individual refreshes
  BrowseUsersModel _lastUsers = BrowseUsersModel.fromJson({});

  Future<BrowseUsersModel> getConnectedUsers(context, {required Map<String, dynamic> filters, bool forceRefresh = false}) async {
    try {
      // Get location from HomeProvider for filtered browsing
      final homeProvider = Provider.of<HomeProvider>(context, listen: false);
      final lat = homeProvider.lat;
      final long = homeProvider.lng;
      
      // Map filters for backend legacy key compatibility
      final Map<String, dynamic> mappedFilters = Map<String, dynamic>.from(filters);
      
      if (filters.isNotEmpty) {
        if (filters.containsKey("distance_km") && filters["distance_km"] != null) {
          mappedFilters["radius_search"] = (filters["distance_km"] as num).round().toString();
        } else {
          mappedFilters["radius_search"] = "";
        }
        
        if (filters.containsKey("gender")) {
          final genderVal = filters["gender"];
          if (genderVal == 'Male') {
            mappedFilters["search_preference"] = 'MALE';
          } else if (genderVal == 'Female') {
            mappedFilters["search_preference"] = 'FEMALE';
          } else if (genderVal == 'Other') {
            mappedFilters["search_preference"] = 'OTHER';
          } else {
            mappedFilters["search_preference"] = 'BOTH';
          }
        } else {
          mappedFilters["search_preference"] = 'BOTH';
        }
        
        if (filters.containsKey("age_min") && filters["age_min"] != null) {
          mappedFilters["minage"] = filters["age_min"].toString();
        } else {
          mappedFilters["minage"] = "18";
        }
        
        if (filters.containsKey("age_max") && filters["age_max"] != null) {
          mappedFilters["maxage"] = filters["age_max"].toString();
        } else {
          mappedFilters["maxage"] = "100";
        }
        
        if (filters.containsKey("languages") && filters["languages"] is List) {
          final langList = filters["languages"] as List;
          mappedFilters["language"] = langList.join(",");
        } else {
          mappedFilters["language"] = "";
        }
        
        // Defaults for required filter fields
        mappedFilters["religion"] = "-1";
        mappedFilters["relation_goal"] = "-1";
        mappedFilters["is_verify"] = "-1";
        mappedFilters["interest"] = "";
      }
      
      final body = <String, dynamic>{
        "uid": preferences.uid,
        if (lat != 0.0) "lats": lat,
        if (long != 0.0) "longs": long,
        "page": 1,
        ...mappedFilters,
      };
      
      // Always use get_connected_users endpoint (supports both filtered and unfiltered)
      final endpoint = Config.getConnectedUsers;
      
      final response = await _api.post("${Config.baseUrlApi}$endpoint", data: body);
      BrowseUsersModel? result;
      if (response.statusCode == 200 && response.data["Result"] == true) {
        result = BrowseUsersModel.fromJson(Map<String, dynamic>.from(response.data as Map));
      }
      _lastUsers = result ?? _lastUsers;
      return _lastUsers;
    } catch (e) {
      emit(MatchErrorState(e.toString()));
      rethrow;
    }
  }

  Future<LikeMeModel> likeMeApi(context, {bool forceRefresh = false}) async {
    try {
      final body = <String, dynamic>{
        "uid": Provider.of<HomeProvider>(context, listen: false).uid,
        "lats": Provider.of<HomeProvider>(context, listen: false).lat,
        "longs": Provider.of<HomeProvider>(context, listen: false).lng,
      };
      LikeMeModel? result;
      await for (final data in _api.swrPost("${Config.baseUrlApi}${Config.likeMe}", data: body, forceRefresh: forceRefresh)) {
        result = LikeMeModel.fromJson(data);
      }
      return result ?? LikeMeModel.fromJson({});
    } catch (e) {
      emit(MatchErrorState(e.toString()));
      rethrow;
    }
  }

  Future<FavlistModel> favouriteApi(context, {bool forceRefresh = false}) async {
    try {
      final body = <String, dynamic>{
        "uid": Provider.of<HomeProvider>(context, listen: false).uid,
        "lats": Provider.of<HomeProvider>(context, listen: false).lat,
        "longs": Provider.of<HomeProvider>(context, listen: false).lng,
      };
      FavlistModel? result;
      await for (final data in _api.swrPost("${Config.baseUrlApi}${Config.favourite}", data: body, forceRefresh: forceRefresh)) {
        result = FavlistModel.fromJson(data);
      }
      return result ?? FavlistModel.fromJson({});
    } catch (e) {
      emit(MatchErrorState(e.toString()));
      rethrow;
    }
  }

  Future<PassedModel> passedApi(context, {bool forceRefresh = false}) async {
    try {
      final body = <String, dynamic>{
        "uid": Provider.of<HomeProvider>(context, listen: false).uid,
        "lats": Provider.of<HomeProvider>(context, listen: false).lat,
        "longs": Provider.of<HomeProvider>(context, listen: false).lng,
      };
      PassedModel? result;
      await for (final data in _api.swrPost("${Config.baseUrlApi}${Config.passed}", data: body, forceRefresh: forceRefresh)) {
        result = PassedModel.fromJson(data);
      }
      return result ?? PassedModel.fromJson({});
    } catch (e) {
      emit(MatchErrorState(e.toString()));
      rethrow;
    }
  }

  Future<NewMatchModel> newMatchApi(context, {bool forceRefresh = false}) async {
    try {
      final body = <String, dynamic>{
        "uid": Provider.of<HomeProvider>(context, listen: false).uid,
        "lats": Provider.of<HomeProvider>(context, listen: false).lat,
        "longs": Provider.of<HomeProvider>(context, listen: false).lng,
      };
      NewMatchModel? result;
      await for (final data in _api.swrPost("${Config.baseUrlApi}${Config.newMatch}", data: body, forceRefresh: forceRefresh)) {
        result = NewMatchModel.fromJson(data);
      }
      return result ?? NewMatchModel.fromJson({});
    } catch (e) {
      emit(MatchErrorState(e.toString()));
      rethrow;
    }
  }

  Future profileLikeDislikeApi(context, {required String uid, required String proId, required String action}) async {
    try {
      Map data = {"uid": uid, "profile_id": proId, "action": action};
      Response response = await _api.post("${Config.baseUrlApi}${Config.likeDislike}", data: data);
      if (response.statusCode == 200) {
        if (response.data["Result"] == true) {
          return response.data["Result"];
        } else {
          SnackbarHelper.showError(context, response.data["ResponseMsg"]);
        }
      }
    } catch (e) {
      emit(MatchErrorState(e.toString()));
      rethrow;
    }
  }

  loadingState() => emit(MatchLoadingState());
  completeState(browseUsersModel) {
    _lastUsers = browseUsersModel;
    emit(MatchCompleteState(browseUsersModel));
  }
}
