import 'package:dio/dio.dart';
import 'package:nexspace/core/config.dart';
import 'package:nexspace/core/network/dio_client.dart';
import 'package:nexspace/data/models/usermodel.dart';

class ProfileRepository {
  final DioClient _api = DioClient();

  Future<UserModel> fetchUserInfo({required String uid}) async {
    final Response response = await _api.post(
      "${Config.baseUrlApi}${Config.userInfo}",
      data: {"uid": uid},
    );
    return UserModel.fromJson(response.data);
  }

  Future<UserModel> fetchProfileInfo({required String uid, required String profileId}) async {
    final Response response = await _api.post(
      "${Config.baseUrlApi}${Config.profileInfo}",
      data: {"uid": uid, "profile_id": profileId},
    );
    return UserModel.fromJson(response.data);
  }

  Future<Map<String, dynamic>> editProfile({
    required String uid,
    required Map<String, dynamic> fields,
  }) async {
    final data = {"uid": uid, ...fields};
    final Response response = await _api.post(
      "${Config.baseUrlApi}${Config.editProfile}",
      data: data,
    );
    return Map<String, dynamic>.from(response.data);
  }

  Future<Map<String, dynamic>> uploadProfilePicture({
    required String uid,
    required String filePath,
  }) async {
    final formData = FormData.fromMap({
      "uid": uid,
      "profile_pic": await MultipartFile.fromFile(filePath),
    });
    final Response response = await _api.post(
      "${Config.baseUrlApi}${Config.pro_pic}",
      data: formData,
    );
    return Map<String, dynamic>.from(response.data);
  }

  Future<Map<String, dynamic>> blockProfile({
    required String uid,
    required String profileId,
  }) async {
    final Response response = await _api.post(
      "${Config.baseUrlApi}${Config.profileblock}",
      data: {"uid": uid, "profile_id": profileId},
    );
    return Map<String, dynamic>.from(response.data);
  }

  Future<Map<String, dynamic>> reportProfile({
    required String uid,
    required String profileId,
    required String reason,
  }) async {
    final Response response = await _api.post(
      "${Config.baseUrlApi}${Config.reportapi}",
      data: {"uid": uid, "profile_id": profileId, "reason": reason},
    );
    return Map<String, dynamic>.from(response.data);
  }

  Future<Map<String, dynamic>> recordProfileView({
    required String uid,
    required String profileId,
  }) async {
    final Response response = await _api.post(
      "${Config.baseUrlApi}${Config.profileView}",
      data: {"uid": uid, "profile_id": profileId},
    );
    return Map<String, dynamic>.from(response.data);
  }
}
