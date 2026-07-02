import 'package:dio/dio.dart';
import 'package:nexspace/core/config.dart';
import 'package:nexspace/core/network/dio_client.dart';
import 'package:nexspace/data/models/notificationmodel.dart';

class NotificationsRepository {
  final DioClient _api = DioClient();

  Future<NotificationModel> fetchNotifications({required String uid}) async {
    final Response response = await _api.post(
      "${Config.baseUrlApi}${Config.notificationList}",
      data: {"uid": uid},
    );
    return NotificationModel.fromJson(response.data);
  }
}
