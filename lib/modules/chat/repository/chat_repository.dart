import 'package:dio/dio.dart';
import 'package:nexspace/core/config.dart';
import 'package:nexspace/core/network/dio_client.dart';
import 'package:nexspace/data/models/chat_model.dart';

class ChatRepository {
  final DioClient _api = DioClient();

  Future<List<ChatModel>> fetchChatList({required String uid}) async {
    final Response response = await _api.post(
      "${Config.baseUrlApi}${Config.chatList}",
      data: {"uid": uid},
    );
    if (response.statusCode == 200 && response.data["status"] == true) {
      final list = response.data["data"] as List;
      return list.map((e) => ChatModel.fromJson(e)).toList();
    }
    return [];
  }

  Future<Map<String, dynamic>> muteChat({
    required String uid,
    required String chatId,
  }) async {
    final Response response = await _api.post(
      "${Config.baseUrlApi}${Config.chatMute}",
      data: {"uid": uid, "chat_id": chatId},
    );
    return Map<String, dynamic>.from(response.data);
  }

  Future<Map<String, dynamic>> unmuteChat({
    required String uid,
    required String chatId,
  }) async {
    final Response response = await _api.post(
      "${Config.baseUrlApi}${Config.chatUnmute}",
      data: {"uid": uid, "chat_id": chatId},
    );
    return Map<String, dynamic>.from(response.data);
  }

  Future<Map<String, dynamic>> clearChat({
    required String uid,
    required String chatId,
  }) async {
    final Response response = await _api.post(
      "${Config.baseUrlApi}${Config.chatClear}",
      data: {"uid": uid, "chat_id": chatId},
    );
    return Map<String, dynamic>.from(response.data);
  }
}
