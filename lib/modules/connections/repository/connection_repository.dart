import 'package:dio/dio.dart';
import 'package:nexspace/core/config.dart';
import 'package:nexspace/core/network/dio_client.dart';
import 'package:nexspace/data/models/browse_users_model.dart';

class ConnectionRepository {
  final DioClient _api = DioClient();

  Future<List<BrowseUser>> fetchConnectionList({
    required String uid,
    required double latitude,
    required double longitude,
    required String type, // "received" | "sent"
  }) async {
    final data = {
      "uid": uid,
      "latitude": latitude,
      "longitude": longitude,
      "type": type,
    };
    final Response response =
        await _api.post("${Config.baseUrlApi}/connection/list", data: data);
    if (response.statusCode == 200 && response.data["Result"] == true) {
      return (response.data["UserList"] as List)
          .map((e) => BrowseUser.fromJson(e))
          .toList();
    }
    return [];
  }

  Future<Map<String, dynamic>> handleRequest({
    required String uid,
    required String profileId,
    required String action, // "accept" | "reject"
  }) async {
    final data = {"uid": uid, "profile_id": profileId, "action": action};
    final Response response =
        await _api.post("${Config.baseUrlApi}/connection/action", data: data);
    return Map<String, dynamic>.from(response.data);
  }

  Future<Map<String, dynamic>> sendRequest({
    required String uid,
    required String receiverId,
    String note = '',
  }) async {
    final data = {"uid": uid, "receiver_id": receiverId, "note": note};
    final Response response =
        await _api.post("${Config.baseUrlApi}/connection/send", data: data);
    return Map<String, dynamic>.from(response.data);
  }

  Future<Map<String, dynamic>> matchContacts({
    required String uid,
    required List<Map<String, String>> contacts,
  }) async {
    final data = {
      "uid": uid,
      "contacts": contacts,
    };
    final Response response =
        await _api.post("${Config.baseUrlApi}/connection/match_contacts", data: data);
    return Map<String, dynamic>.from(response.data);
  }
}
