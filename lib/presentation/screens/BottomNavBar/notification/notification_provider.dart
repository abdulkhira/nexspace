import 'package:flutter/material.dart';
import 'package:nexspace/core/config.dart';
import 'package:nexspace/core/network/api_cache.dart';
import 'package:nexspace/data/models/notificationmodel.dart';
import 'package:nexspace/main.dart';
import 'package:nexspace/presentation/widgets/snackbar_helper.dart';

class NotificationProvider extends ChangeNotifier {
  late NotificationModel notificationModel;

  bool isNotificationLoading = true;

  var uid = preferences.uid;

  List<NotificationDatum> notificationList = [];

  /// Count of unread notifications shown as badge
  int get unreadCount => notificationList.where((n) => n.isRead == false).length;

  updateNotification(bool value) {
    isNotificationLoading = value;
    notifyListeners();
  }

  Future<void> getNotification(context, {bool forceRefresh = false}) async {
    if (notificationList.isEmpty) {
      isNotificationLoading = true;
      notifyListeners();
    }

    try {
      await for (final data in dioClient.swrPost(
        "${Config.baseUrlApi}${Config.notificationList}",
        data: {"uid": preferences.uid},
        forceRefresh: forceRefresh,
      )) {
        notificationModel = NotificationModel.fromJson(data);
        notificationList = notificationModel.notificationData ?? [];
        isNotificationLoading = false;
        notifyListeners();
      }
    } catch (e) {
      debugPrint("Notification error: $e");
    }

    isNotificationLoading = false;
    notifyListeners();
  }

  /// Mark all notifications as read.
  /// Calls the batch endpoint, then force-refreshes from server so the
  /// SWR cache reflects the real is_read state on next visit.
  Future<void> markAllRead(context) async {
    // Optimistic local update first
    for (final n in notificationList) {
      n.isRead = true;
    }
    notifyListeners();

    try {
      await dioClient.post(
        "${Config.baseUrlApi}/notification_mark_all_read",
        data: {"uid": preferences.uid},
      );
    } catch (_) {}

    // Force-refresh so the cache is written with server's is_read=1 state
    await ApiCache.invalidate(Config.notificationList);
    await getNotification(context, forceRefresh: true);
  }

  /// Delete all notifications
  Future<void> clearAll(context) async {
    try {
      await dioClient.post(
        "${Config.baseUrlApi}/notification_clear",
        data: {"uid": preferences.uid},
      );
      notificationList.clear();
      await ApiCache.invalidate(Config.notificationList);
      notifyListeners();
    } catch (e) {
      SnackbarHelper.showError(context, "Failed to clear notifications");
    }
  }
}
