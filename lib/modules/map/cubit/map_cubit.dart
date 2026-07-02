import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nexspace/core/config.dart';
import 'package:nexspace/core/network/dio_client.dart';
import 'package:nexspace/data/models/browse_users_model.dart';
import 'package:nexspace/modules/map/cubit/map_states_old.dart';
import 'package:nexspace/presentation/screens/BottomNavBar/homeProvider/homeprovier.dart';
import 'package:provider/provider.dart';

class MapCubit extends Cubit<MapStates> {
  MapCubit() : super(MapInitState());

  final DioClient _api = DioClient();
  List<BrowseUser> _allCachedUsers = [];

  Future loadNearbyUsers(context) async {
    try {
      emit(MapLoadingState());
      final home = Provider.of<HomeProvider>(context, listen: false);
      final double latVal = (home.lat != null && home.lat != 0)
          ? double.tryParse(home.lat.toString()) ?? 19.0760
          : (home.userlocalData.userLogin?.latitude != null && home.userlocalData.userLogin?.latitude != 0)
              ? home.userlocalData.userLogin!.latitude!
              : 19.0760;
      final double lngVal = (home.lng != null && home.lng != 0)
          ? double.tryParse(home.lng.toString()) ?? 72.8777
          : (home.userlocalData.userLogin?.longitude != null && home.userlocalData.userLogin?.longitude != 0)
              ? home.userlocalData.userLogin!.longitude!
              : 72.8777;
      Map data = {"uid": home.uid, "latitude": latVal, "longitude": lngVal, "radius": 10};
      Response response = await _api.post("${Config.baseUrlApi}${Config.nearbyUsers}", data: data);
      if (response.statusCode == 200) {
        if (response.data["Result"] == true) {
          List<BrowseUser> list =
              (response.data["UserList"] as List).map((e) => BrowseUser.fromJson(e)).toList();
          updateUsers(list);
        } else {
          emit(MapErrorState(response.data["ResponseMsg"]));
        }
      } else {
        emit(MapErrorState("Failed to load users"));
      }
    } catch (e) {
      emit(MapErrorState(e.toString()));
    }
  }

  Future loadUsersInArea({
    required double lat,
    required double lng,
    required double radius,
    required String uid,
    bool forceRefresh = false,
  }) async {
    try {
      if (forceRefresh) {
        _allCachedUsers.clear();
      }
      Map data = {"uid": uid, "latitude": lat, "longitude": lng, "radius": radius};
      Response response = await _api.post("${Config.baseUrlApi}${Config.nearbyUsers}", data: data);
      if (response.statusCode == 200 && response.data["Result"] == true) {
        List<BrowseUser> list =
            (response.data["UserList"] as List).map((e) => BrowseUser.fromJson(e)).toList();
        updateUsers(list);
      }
    } catch (e) {
      debugPrint("Map Load Error: $e");
    }
  }

  void updateUsers(List<BrowseUser> newUsers) {
    final Map<String, BrowseUser> uniqueUsers = {
      for (var u in _allCachedUsers) u.profileId.toString(): u,
      for (var u in newUsers) u.profileId.toString(): u,
    };
    _allCachedUsers = uniqueUsers.values.toList();
    emit(MapCompleteState(_allCachedUsers));
  }

  Future toggleVisibility(context, bool status) async {
    try {
      final home = Provider.of<HomeProvider>(context, listen: false);
      Map data = {"uid": home.uid, "visibility": status ? 1 : 0};
      await _api.post("${Config.baseUrlApi}${Config.toggleVisibility}", data: data);
    } catch (e) {
      emit(MapErrorState(e.toString()));
    }
  }
}
