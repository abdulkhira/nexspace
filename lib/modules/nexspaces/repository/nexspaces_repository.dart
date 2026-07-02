import 'package:dio/dio.dart';
import 'package:nexspace/core/config.dart';
import 'package:nexspace/core/network/dio_client.dart';
import 'package:nexspace/data/models/browse_users_model.dart';

class NexSpacesRepository {
  final DioClient _api = DioClient();

  Future<BrowseUsersModel> getConnectedUsers({required String uid}) async {
    final Response response = await _api.post(
      "${Config.baseUrlApi}${Config.getConnectedUsers}",
      data: {"uid": uid},
    );
    return BrowseUsersModel.fromJson(response.data);
  }

  Future<Map<String, dynamic>> toggleWishlist({
    required String uid,
    required String profileId,
  }) async {
    final Response response = await _api.post(
      "${Config.baseUrlApi}${Config.wishlistToggle}",
      data: {"uid": uid, "profile_id": profileId},
    );
    return Map<String, dynamic>.from(response.data);
  }

  Future<BrowseUsersModel> fetchWishlist({required String uid}) async {
    final Response response = await _api.post(
      "${Config.baseUrlApi}${Config.wishlistList}",
      data: {"uid": uid},
    );
    return BrowseUsersModel.fromJson(response.data);
  }

  Future<Map<String, dynamic>> searchUsers({
    required String uid,
    required String query,
  }) async {
    final Response response = await _api.post(
      "${Config.baseUrlApi}${Config.searchUsers}",
      data: {"uid": uid, "search": query},
    );
    return Map<String, dynamic>.from(response.data);
  }
}
