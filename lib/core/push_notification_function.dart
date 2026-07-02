// ignore_for_file: avoid_print

import 'package:nexspace/core/config.dart';
import 'package:nexspace/firebase_notification_helper.dart';
import 'package:onesignal_flutter/onesignal_flutter.dart';

// Future<void> initPlatformState({context}) async {
//   OneSignal.shared.setAppId(Config.oneSignel).then((value) {
//     print("accepted123:------  ");
//   });
//   OneSignal.shared.promptUserForPushNotificationPermission().then((accepted) {
//     print("accepted:------   $accepted");
//   });
//   OneSignal.shared.setPermissionObserver((OSPermissionStateChanges changes) {
//     print("Accepted OSPermissionStateChanges : $changes");
//   });
//
// }

Future<void> initPlatformState() async {
  OneSignal.Debug.setLogLevel(OSLogLevel.verbose);
  OneSignal.initialize(Config.oneSignel);

  // Register OneSignal click listener to route admin broadcast / push notifications
  OneSignal.Notifications.addClickListener((event) {
    final Map<String, dynamic> data = {};
    if (event.notification.additionalData != null) {
      data.addAll(event.notification.additionalData!);
    }
    data["title"] = event.notification.title ?? "";
    data["body"] = event.notification.body ?? "";
    routeNotification(data);
  });

  OneSignal.Notifications.requestPermission(true).then((value) {
    print("Signal value:- $value");
  });
}
