import 'package:dio/dio.dart';
import 'package:nexspace/core/config.dart';
import 'package:nexspace/core/network/dio_client.dart';
import 'package:nexspace/data/models/homemodel.dart';

class HomeRepository {
  final DioClient _api = DioClient();

  Future<HomeModel> fetchHomeData({
    required String uid,
    required String lat,
    required String long,
    int page = 1,
  }) async {
    final data = {"uid": uid, "lats": lat, "longs": long, "page": page};
    final Response response =
        await _api.post("${Config.baseUrlApi}${Config.homeData}", data: data);
    return HomeModel.fromJson(response.data);
  }

  Future<HomeModel> filterHomeData({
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
    required String isVerify,
  }) async {
    final data = {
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
      "is_verify": isVerify,
    };
    final Response response =
        await _api.post("${Config.baseUrlApi}${Config.filter}", data: data);
    return HomeModel.fromJson(response.data);
  }

  Future<bool> likeDislike({
    required String uid,
    required String profileId,
    required String action,
  }) async {
    final data = {"uid": uid, "profile_id": profileId, "action": action};
    final Response response =
        await _api.post("${Config.baseUrlApi}${Config.likeDislike}", data: data);
    if (response.statusCode == 200 && response.data["Result"] == true) {
      return response.data["is_match"] == 1;
    }
    return false;
  }

  Future<bool> sendConnectRequest({
    required String uid,
    required String receiverId,
    String note = '',
  }) async {
    final data = {"uid": uid, "receiver_id": receiverId, "note": note};
    final Response response = await _api
        .post("${Config.baseUrlApi}/connection/send", data: data);
    return response.statusCode == 200 && response.data["Result"] == true;
  }

  Future<void> deleteUnlike({required String uid}) async {
    final data = {"uid": uid};
    await _api.post("${Config.baseUrlApi}${Config.delUnlike}", data: data);
  }

  Future<dynamic> fetchPlanData({required String uid}) async {
    final data = {"uid": uid};
    final Response response =
        await _api.post("${Config.baseUrlApi}${Config.userInfo}", data: data);
    if (response.statusCode == 200 && response.data["Result"] == true) {
      return response.data["direct_chat"];
    }
    return null;
  }
}
