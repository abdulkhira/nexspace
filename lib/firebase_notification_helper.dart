import 'dart:convert';
import 'dart:io';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:nexspace/main.dart';
import 'package:nexspace/presentation/firebase/chat_page.dart';
import 'package:nexspace/presentation/firebase/chatting_provider.dart';
import 'package:nexspace/presentation/screens/BottomNavBar/notification/notification_provider.dart';
import 'package:provider/provider.dart';
import 'package:nexspace/presentation/screens/other/likeMatch/like_match.dart';
import 'package:nexspace/modules/connections/screens/connection_request_screen.dart';
import 'package:nexspace/modules/notifications/screens/notification_page.dart';
import 'package:nexspace/modules/profile/screens/user_profile_page.dart';
import 'package:nexspace/presentation/screens/BottomNavBar/bottombar.dart';

final AndroidNotificationChannel channel = const AndroidNotificationChannel(
  'high_importance_channel', // id
  'High Importance Notifications', // title
  importance: Importance.high,
  enableVibration: true,
);

final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
    FlutterLocalNotificationsPlugin();

String? _detectAttachmentFromData(Map<String, dynamic> data) {
  try {
    if (data.containsKey('attachments')) {
      final attachmentsRaw = data['attachments'];
      if (attachmentsRaw != null) {
        final List attachments = jsonDecode(attachmentsRaw.toString());
        if (attachments.isNotEmpty) {
          return attachments.first['type']?.toString();
        }
      }
    }
    if (data.containsKey('message')) {
      final messageRaw = data['message'];
      if (messageRaw != null) {
        final Map<String, dynamic> msgMap = jsonDecode(messageRaw.toString());
        if (msgMap.containsKey('attachments')) {
          final List attachments = msgMap['attachments'];
          if (attachments.isNotEmpty) {
            return attachments.first['type']?.toString();
          }
        }
      }
    }
  } catch (_) {}
  return null;
}

Map<String, String> extractNotificationContent(RemoteMessage message) {
  String title = "";
  String body = "";

  if (message.notification != null) {
    title = message.notification!.title ?? "";
    body = message.notification!.body ?? "";
  }

  if (title.isEmpty && message.data.containsKey('title')) {
    title = message.data['title']?.toString() ?? "";
  }
  if (body.isEmpty && message.data.containsKey('body')) {
    body = message.data['body']?.toString() ?? "";
  }
  if (body.isEmpty && message.data.containsKey('text')) {
    body = message.data['text']?.toString() ?? "";
  }
  if (body.isEmpty && message.data.containsKey('message')) {
    final msgVal = message.data['message']?.toString() ?? "";
    if (msgVal.isNotEmpty) {
      if (msgVal.trim().startsWith('{')) {
        try {
          final Map<String, dynamic> msgMap = jsonDecode(msgVal);
          if (msgMap.containsKey('text') && msgMap['text']?.toString().isNotEmpty == true) {
            body = msgMap['text'].toString();
          } else {
            body = msgVal;
          }
        } catch (_) {
          body = msgVal;
        }
      } else {
        body = msgVal;
      }
    }
  }

  if (body.trim().isEmpty || body == "You have received a new notification.") {
    final attachmentType = _detectAttachmentFromData(message.data);
    if (attachmentType != null) {
      if (attachmentType == 'image') {
        body = '📷 Photo';
      } else if (attachmentType == 'video') {
        body = '🎥 Video';
      } else if (attachmentType == 'voiceRecording' || attachmentType == 'audio') {
        body = '🎵 Voice message';
      } else if (attachmentType == 'file') {
        body = '📁 File';
      } else {
        body = '📎 Attachment';
      }
    }
  }

  // Stream Chat specific decoding
  final String senderJson = message.data["sender"]?.toString() ?? "";
  if (senderJson.isNotEmpty) {
    try {
      final Map<String, dynamic> senderMap = jsonDecode(senderJson);
      final String senderName = senderMap["name"]?.toString() ?? "";
      if (title.isEmpty && senderName.isNotEmpty) {
        title = senderName;
      }
    } catch (_) {}
  }

  if (title.isEmpty) {
    title = "New Message";
  }
  if (body.isEmpty) {
    body = "You have received a new notification.";
  }

  return {"title": title, "body": body};
}

@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp();
  debugPrint("Handling a background message: ${message.messageId}");

  if (message.notification == null && message.data.isNotEmpty) {
    final content = extractNotificationContent(message);
    final String title = content["title"]!;
    final String body = content["body"]!;

    final String senderJson = message.data["sender"]?.toString() ?? "";
    String senderId = message.data["id"]?.toString() ?? "";
    String senderName = message.data["name"] ?? "";
    String senderPic = message.data["propic"]?.toString() ?? "";

    if (senderJson.isNotEmpty) {
      try {
        final Map<String, dynamic> senderMap = jsonDecode(senderJson);
        senderId = senderMap["id"]?.toString() ?? "";
        senderName = senderMap["name"]?.toString() ?? "";
        senderPic = senderMap["image"]?.toString() ?? "";
      } catch (_) {}
    }

    // Initialize local notifications in this background isolate
    const AndroidInitializationSettings initializationSettingsAndroid =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    const DarwinInitializationSettings initializationSettingsIOS =
        DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );
    const InitializationSettings initializationSettings = InitializationSettings(
      android: initializationSettingsAndroid,
      iOS: initializationSettingsIOS,
    );

    await flutterLocalNotificationsPlugin.initialize(
      initializationSettings,
    );

    await flutterLocalNotificationsPlugin.show(
      message.hashCode,
      title,
      body,
      NotificationDetails(
        android: AndroidNotificationDetails(
          channel.id,
          channel.name,
          icon: '@mipmap/ic_launcher',
        ),
        iOS: const DarwinNotificationDetails(
          presentAlert: true,
          presentSound: true,
          presentBadge: true,
        ),
      ),
      payload: jsonEncode({
        "title": title,
        "body": body,
        "name": senderName.isNotEmpty ? senderName : title,
        "id": senderId,
        "propic": senderPic,
        ...message.data,
      }),
    );
  }
}

void listenFCM() async {
  FirebaseMessaging.onMessage.listen((RemoteMessage message) {
    if (kIsWeb) return;
    if (message.notification == null && message.data.isEmpty) return;

    // Extract title and body
    final content = extractNotificationContent(message);
    final String title = content["title"]!;
    final String body = content["body"]!;

    // Decode Stream Chat sender details if present
    final String senderJson = message.data["sender"]?.toString() ?? "";
    String senderId = message.data["id"]?.toString() ?? "";
    String senderName = message.data["name"] ?? "";
    String senderPic = message.data["propic"]?.toString() ?? "";

    if (senderJson.isNotEmpty) {
      try {
        final Map<String, dynamic> senderMap = jsonDecode(senderJson);
        senderId = senderMap["id"]?.toString() ?? "";
        senderName = senderMap["name"]?.toString() ?? "";
        senderPic = senderMap["image"]?.toString() ?? "";
      } catch (e) {
        debugPrint("Error decoding sender JSON from Stream notification: $e");
      }
    }

    // Check if the conversation with this sender is currently active/open
    final context = navigatorKey.currentContext;
    if (context != null) {
      try {
        final chattingProvider = Provider.of<ChattingProvider>(context, listen: false);
        if (chattingProvider.activeChatUserId == senderId) {
          // Suppress the heads-up notification since the chat is open
          return;
        }
      } catch (_) {}
    }

    flutterLocalNotificationsPlugin.show(
      message.hashCode,
      title,
      body,
      NotificationDetails(
        android: AndroidNotificationDetails(
          channel.id,
          channel.name,
          icon: '@mipmap/ic_launcher',
        ),
        iOS: const DarwinNotificationDetails(
          presentAlert: true,
          presentSound: true,
          presentBadge: true,
        ),
      ),
      payload: jsonEncode({
        "title": title,
        "body": body,
        "name": senderName.isNotEmpty ? senderName : title,
        "id": senderId,
        "propic": senderPic,
        ...message.data,
      }),
    );

    // Refresh notification badge and chat list in background/foreground
    if (context != null) {
      Provider.of<NotificationProvider>(context, listen: false)
          .getNotification(context, forceRefresh: true);
      // If it's a chat message, refresh chat list too
      if (message.data["id"] != null || message.data["sender"] != null) {
        Provider.of<ChattingProvider>(context, listen: false)
            .getChatUserList(context);
      }
    }
  });
}

void requestPermission() async {
  FirebaseMessaging messaging = FirebaseMessaging.instance;

  NotificationSettings settings = await messaging.requestPermission(
    alert: true,
    announcement: false,
    badge: true,
    carPlay: false,
    criticalAlert: false,
    provisional: false,
    sound: true,
  );

  if (settings.authorizationStatus == AuthorizationStatus.authorized) {
  } else if (settings.authorizationStatus == AuthorizationStatus.provisional) {
  } else {}

  if (Platform.isAndroid) {
    await Permission.notification.request();
  }
}

//     initializationSettings,
//     onSelectNotification: (String? payload) async {
//       print(" 0 0 0 11 0 0 0 11 0 0 0 11 0 0 0 11 0 0 0 $payload");
//
//       if (payload != null) {
//         Map data = jsonDecode(payload);
//
//         if (data["vcId"] == "null" && data["Audio"] == "null") {
//           navigatorKey.currentState?.push(MaterialPageRoute(
//             builder: (context) => ChattingPage(
//                 resiverUserId: data["id"],
//                 resiverUseremail: data["name"],
//                 proPic: data["propic"]),
//           ));
//         } else if (data["vcId"] != null && data["Audio"] == "null") {
//           navigatorKey.currentState?.push(MaterialPageRoute(
//             builder: (context) => PickUpCall(userData: data, isAudio: false),
//           ));
//         } else if (data["Audio"] != null) {
//           navigatorKey.currentState?.push(MaterialPageRoute(
//             builder: (context) => PickUpCall(userData: data, isAudio: true),
//           ));
//         }
//       }
//     },
//   );
// }

Map<String, dynamic>? pendingNotificationData;

void routeNotification(Map<String, dynamic> data) {
  debugPrint("Routing notification with data: $data");

  if (navigatorKey.currentState == null) {
    debugPrint("Navigator state not ready, saving notification as pending");
    pendingNotificationData = data;
    return;
  }

  // Extract title and body content for keyword checks
  final String title = (data["title"] ?? "").toString().toLowerCase();
  final String body = (data["body"] ?? "").toString().toLowerCase();
  final String type = (data["type"] ?? "").toString().toLowerCase();

  // Decode Stream Chat sender details if present
  final String senderJson = data["sender"]?.toString() ?? "";
  String senderId = data["id"]?.toString() ?? "";
  String senderName = data["name"]?.toString() ?? "";
  String senderPic = data["propic"]?.toString() ?? "";

  if (senderJson.isNotEmpty) {
    try {
      final Map<String, dynamic> senderMap = jsonDecode(senderJson);
      senderId = senderMap["id"]?.toString() ?? "";
      senderName = senderMap["name"]?.toString() ?? "";
      senderPic = senderMap["image"]?.toString() ?? "";
    } catch (e) {
      debugPrint("Error decoding sender JSON from notification routing: $e");
    }
  }

  // 1. Direct Chat Message
  final bool isChat = senderId.isNotEmpty ||
      type.contains("chat") ||
      type.contains("message") ||
      title.contains("message") ||
      title.contains("chat") ||
      body.contains("message") ||
      body.contains("chat");

  if (isChat) {
    if (senderId.isNotEmpty) {
      navigatorKey.currentState?.push(MaterialPageRoute(
        builder: (context) => ChattingPage(
          otherUserId: senderId,
          resiverUseremail: "",
          proPic: senderPic,
          receiverName: senderName.isNotEmpty ? senderName : "User",
        ),
      ));
    } else {
      // Route to Chat screen tab
      navigatorKey.currentState?.pushAndRemoveUntil(
        MaterialPageRoute(builder: (context) => const BottomBar(initialIndex: 3)),
        (route) => false,
      );
    }
    return;
  }

  // 2. Connection Request
  final bool isConnection = type.contains("connection") ||
      type.contains("connect") ||
      title.contains("connect") ||
      title.contains("request") ||
      body.contains("connect") ||
      body.contains("request");

  if (isConnection) {
    navigatorKey.currentState?.pushNamed(ConnectionRequestScreen.route);
    return;
  }

  // 3. Match, Like, or Profile Viewed
  final bool isMatchLikeOrView = type.contains("match") ||
      type.contains("like") ||
      type.contains("view") ||
      title.contains("match") ||
      title.contains("like") ||
      title.contains("view") ||
      body.contains("match") ||
      body.contains("like") ||
      body.contains("view");

  if (isMatchLikeOrView) {
    final String refId = (data["reference_id"] ?? data["profile_id"] ?? data["profileId"] ?? data["uid"] ?? "").toString();
    if (refId.isNotEmpty) {
      navigatorKey.currentState?.pushNamed(
        UserProfilePage.profilePageRoute,
        arguments: {"profileId": refId},
      );
    } else {
      navigatorKey.currentState?.pushNamed(LikeMatchScreen.likeMatchScreenRoute);
    }
    return;
  }

  // 4. Default Fallback -> Notification Page
  navigatorKey.currentState?.pushNamed(NotificationPage.notificationRoute);
}

Future<void> initializeNotifications() async {
  // Request permissions first
  requestPermission();
  // Setup tap handlers for background/terminated deep linking
  setupNotificationTapHandlers();

  const AndroidInitializationSettings initializationSettingsAndroid =
      AndroidInitializationSettings('@mipmap/ic_launcher');

  const DarwinInitializationSettings initializationSettingsIOS =
      DarwinInitializationSettings(
    requestAlertPermission: true,
    requestBadgePermission: true,
    requestSoundPermission: true,
  );

  const InitializationSettings initializationSettings = InitializationSettings(
    android: initializationSettingsAndroid,
    iOS: initializationSettingsIOS,
  );

  // Initialization
  await flutterLocalNotificationsPlugin.initialize(
    initializationSettings,
    onDidReceiveNotificationResponse: (NotificationResponse response) {
      final String? payload = response.payload;

      if (payload != null) {
        try {
          final Map<String, dynamic> data = jsonDecode(payload);
          routeNotification(data);
        } catch (e) {
          debugPrint("Error handling local notification click: $e");
        }
      }
    },
  );
}

void setupNotificationTapHandlers() {
  // Handle notification when app is in background but not terminated
  FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
    _handleMessageTap(message);
  });

  // Handle notification when app is launched from terminated state
  FirebaseMessaging.instance.getInitialMessage().then((RemoteMessage? message) {
    if (message != null) {
      _handleMessageTap(message);
    }
  });
}

void _handleMessageTap(RemoteMessage message) {
  final Map<String, dynamic> data = Map<String, dynamic>.from(message.data);
  if (message.notification != null) {
    data["title"] = message.notification!.title;
    data["body"] = message.notification!.body;
  }
  routeNotification(data);
}

void showLocalStreamNotification({
  required String senderName,
  required String senderId,
  required String senderPic,
  required String text,
}) {
  if (kIsWeb) return;
  flutterLocalNotificationsPlugin.show(
    senderId.hashCode,
    senderName,
    text,
    NotificationDetails(
      android: AndroidNotificationDetails(
        channel.id,
        channel.name,
        icon: '@mipmap/ic_launcher',
      ),
      iOS: const DarwinNotificationDetails(
        presentAlert: true,
        presentSound: true,
        presentBadge: true,
      ),
    ),
    payload: jsonEncode({
      "title": senderName,
      "body": text,
      "name": senderName,
      "id": senderId,
      "propic": senderPic,
    }),
  );
}

void loadFCM() async {
  if (!kIsWeb) {
    /// Create an Android Notification Channel.
    ///
    /// We use this channel in the `AndroidManifest.xml` file to override the
    /// default FCM channel to enable heads up notifications.

    await flutterLocalNotificationsPlugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(channel);

    /// Update the iOS foreground notification presentation options to allow
    /// heads up notifications.

    await FirebaseMessaging.instance
        .setForegroundNotificationPresentationOptions(
      alert: true,
      badge: true,
      sound: true,
    );
  }
}
