import 'package:dio/dio.dart';
import 'package:nexspace/core/config.dart';
import 'package:nexspace/core/network/dio_client.dart';

class SettingsRepository {
  final DioClient _api = DioClient();

  Future<Map<String, dynamic>> fetchFaq({required String uid}) async {
    final Response response = await _api.post(
      "${Config.baseUrlApi}${Config.faq}",
      data: {"uid": uid},
    );
    return Map<String, dynamic>.from(response.data);
  }

  Future<Map<String, dynamic>> fetchPageContent({required String slug}) async {
    final Response response = await _api.post(
      "${Config.baseUrlApi}${Config.pageList}",
      data: {"slug": slug},
    );
    return Map<String, dynamic>.from(response.data);
  }

  Future<Map<String, dynamic>> deleteAccount({required String uid}) async {
    final Response response = await _api.post(
      "${Config.baseUrlApi}${Config.accDelete}",
      data: {"uid": uid},
    );
    return Map<String, dynamic>.from(response.data);
  }

  Future<List<String>> fetchBlockList({required String uid}) async {
    final Response response = await _api.post(
      "${Config.baseUrlApi}${Config.getblockapi}",
      data: {"uid": uid},
    );
    if (response.statusCode == 200 && response.data["Result"] == true) {
      return List<String>.from(
          (response.data["BlockList"] as List).map((e) => e.toString()));
    }
    return [];
  }

  Future<Map<String, dynamic>> unblockProfile({
    required String uid,
    required String profileId,
  }) async {
    final Response response = await _api.post(
      "${Config.baseUrlApi}${Config.unblockapikey}",
      data: {"uid": uid, "profile_id": profileId},
    );
    return Map<String, dynamic>.from(response.data);
  }
}
