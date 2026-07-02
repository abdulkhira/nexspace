import 'package:dio/dio.dart';
import 'package:nexspace/core/config.dart';
import 'package:nexspace/core/network/dio_client.dart';
import 'package:nexspace/data/models/browse_users_model.dart';

class MapRepository {
  final DioClient _api = DioClient();

  Future<List<BrowseUser>> fetchNearbyUsers({
    required String uid,
    required double latitude,
    required double longitude,
    double radius = 10,
  }) async {
    final data = {
      "uid": uid,
      "latitude": latitude,
      "longitude": longitude,
      "radius": radius,
    };
    final Response response = await _api.post(
      "${Config.baseUrlApi}${Config.nearbyUsers}",
      data: data,
    );
    if (response.statusCode == 200 && response.data["Result"] == true) {
      final List users = response.data["UserList"] as List;
      return users.map((e) => BrowseUser.fromJson(e)).toList();
    }
    return [];
  }

  Future<void> toggleVisibility({
    required String uid,
    required bool visible,
  }) async {
    await _api.post(
      "${Config.baseUrlApi}${Config.toggleVisibility}",
      data: {"uid": uid, "visibility": visible ? 1 : 0},
    );
  }
}
