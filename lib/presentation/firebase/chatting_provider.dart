// ignore_for_file: avoid_print, prefer_typing_uninitialized_variables

import 'dart:convert';
import 'package:nexspace/core/network/dio_client.dart';
import 'package:nexspace/data/models/chat_model.dart';
import 'package:nexspace/main.dart';
import 'package:nexspace/presentation/screens/BottomNavBar/homeProvider/homeprovier.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:nexspace/presentation/widgets/snackbar_helper.dart';
import 'package:provider/provider.dart';
import '../../core/config.dart';
import 'package:stream_chat_flutter/stream_chat_flutter.dart';
import '../../data/models/getblocklistapimodel.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:nexspace/firebase_notification_helper.dart';

class ChattingProvider extends ChangeNotifier {
  ChattingProvider() {
    // Listen to global unread counts in Stream Chat state to notify the bottom bar and other widgets
    streamChatClient.state.totalUnreadCountStream.listen((count) {
      notifyListeners();
    });

    // Listen to token refresh events
    FirebaseMessaging.instance.onTokenRefresh.listen((token) async {
      final currentUserId = preferences.uid;
      if (currentUserId.isNotEmpty && currentUserId != '0') {
        try {
          await _api.post(
            "${Config.baseUrlApi}${Config.updateDeviceToken}",
            data: {"uid": currentUserId, "device_token": token},
          );
          debugPrint(
            "Successfully synchronized refreshed device token with Laravel backend: $token",
          );
        } catch (e) {
          debugPrint(
            "Error updating refreshed device token on Laravel backend: $e",
          );
        }
      }

      if (streamChatClient.state.currentUser != null) {
        try {
          await streamChatClient.addDevice(
            token,
            PushProvider.firebase,
            pushProviderName: 'FCM',
          );
          debugPrint(
            "Successfully refreshed device token with Stream Chat: $token",
          );
        } catch (e) {
          debugPrint("Error registering refreshed device token: $e");
        }
      }
    });

    // Listen to real-time message events for foreground/in-app notifications and real-time updates
    streamChatClient.on('message.new').listen((Event event) {
      final message = event.message;
      final sender = message?.user;

      if (message == null || sender == null) return;
      final currentUserId =
          streamChatClient.state.currentUser?.id ?? preferences.uid;
      if (sender.id == currentUserId) {
        final cid = event.cid ?? '';
        if (cid.contains(':')) {
          final channelId = cid.split(':').last;
          final parts = channelId.split('_');
          if (parts.length == 2) {
            final receiverId = parts.firstWhere(
              (id) => id != currentUserId,
              orElse: () => '',
            );
            if (receiverId.isNotEmpty) {
              String text = message.text ?? '';
              String type = 'text';
              if (text.trim().isEmpty && message.attachments.isNotEmpty) {
                type = message.attachments.first.type ?? 'file';
                text = 'Sent an attachment';
              }
              sendPushNotificationForMessage(
                receiverId: receiverId,
                messageText: text,
                type: type,
              );
            }
          }
        }
        return; // Skip own messages
      }

      // If user is not currently looking at this chat, show a local in-app notification
      if (activeChatUserId != sender.id) {
        final senderName = sender.name;
        final senderPic = sender.image ?? '';

        String text = message.text ?? '';
        if (text.trim().isEmpty) {
          if (message.attachments.isNotEmpty) {
            final type = message.attachments.first.type;
            if (type == 'image') {
              text = '📷 Photo';
            } else if (type == 'video') {
              text = '🎥 Video';
            } else if (type == 'voiceRecording' || type == 'audio') {
              text = '🎵 Voice message';
            } else if (type == 'file') {
              text = '📁 File';
            } else {
              text = '📎 Attachment';
            }
          } else {
            text = 'Sent a message';
          }
        }

        showLocalStreamNotification(
          senderName: senderName,
          senderId: sender.id,
          senderPic: senderPic,
          text: text,
        );
      }

      // Notify listeners to update any bottom bar badges or chat lists
      notifyListeners();
    });
  }

  Future<void> sendPushNotificationForMessage({
    required String receiverId,
    required String messageText,
    required String type,
  }) async {
    try {
      final currentUserId = preferences.uid;
      if (currentUserId.isEmpty || currentUserId == '0') return;

      await _api.post(
        "${Config.baseUrlApi}${Config.sendMessageMeta}",
        data: {
          "sender_id": currentUserId,
          "receiver_id": receiverId,
          "message": messageText,
          "type": type,
        },
      );
      debugPrint(
        "Successfully triggered chat push notification via Laravel backend",
      );
    } catch (e) {
      debugPrint("Error triggering chat push notification: $e");
    }
  }

  Future<void> registerDeviceToken() async {
    try {
      final fcmToken = await FirebaseMessaging.instance.getToken();
      if (fcmToken != null) {
        // 1. Register with Stream Chat
        await streamChatClient.addDevice(
          fcmToken,
          PushProvider.firebase,
          pushProviderName: 'FCM',
        );
        debugPrint(
          "Successfully registered device token with Stream Chat: $fcmToken",
        );

        // 2. Sync to Laravel Backend if logged in
        final currentUserId = preferences.uid;
        if (currentUserId.isNotEmpty && currentUserId != '0') {
          await _api.post(
            "${Config.baseUrlApi}${Config.updateDeviceToken}",
            data: {"uid": currentUserId, "device_token": fcmToken},
          );
          debugPrint(
            "Successfully synchronized device token with Laravel backend: $fcmToken",
          );
        }
      }
    } catch (e) {
      debugPrint("Error registering device token: $e");
    }
  }

  Future<void> connectStreamUser(BuildContext context) async {
    final currentUserId = Provider.of<HomeProvider>(context, listen: false).uid;
    if (currentUserId.isEmpty || currentUserId == '0') return;

    if (streamChatClient.state.currentUser?.id == currentUserId) {
      debugPrint(
        "Stream Chat: User $currentUserId is already connected. Skipping reconnection.",
      );
      await registerDeviceToken();
      return;
    }

    try {
      final response = await DioClient().post(
        "${Config.baseUrlApi}${Config.streamToken}",
        data: {"uid": currentUserId},
      );

      if (response.statusCode == 200 && response.data['status'] == true) {
        final token = response.data['token'];

        final homeProvider = Provider.of<HomeProvider>(context, listen: false);
        final name =
            homeProvider.userlocalData.userLogin?.name ?? 'User $currentUserId';
        final rawPic = homeProvider.userlocalData.userLogin?.profilePic ?? '';
        final picUrl = rawPic.isNotEmpty && !rawPic.contains('assets/')
            ? rawPic
            : '';

        if (streamChatClient.state.currentUser?.id != currentUserId) {
          if (streamChatClient.state.currentUser != null) {
            await streamChatClient.disconnectUser();
          }
          await streamChatClient.connectUser(
            User(id: currentUserId, extraData: {'name': name, 'image': picUrl}),
            token,
          );
          await registerDeviceToken();
        } else {
          // Ensure token is registered if already connected
          await registerDeviceToken();
        }
      }
    } catch (e) {
      debugPrint("Error connecting to Stream Chat: $e");
    }
  }

  Future<void> disconnectStreamUser() async {
    try {
      if (streamChatClient.state.currentUser != null) {
        await streamChatClient.disconnectUser();
      }
    } catch (e) {
      debugPrint("Error disconnecting from Stream Chat: $e");
    }
  }

  TextEditingController searchController = TextEditingController();

  bool isSearch = false;

  bool isLoading = false;

  String? activeChatUserId;

  // ── Rich States & Pin / Archive ────────────────────────────────────────────
  List<String> pinnedChatIds = [];
  List<String> archivedChatIds = [];

  Future<void> loadPinArchive() async {
    final prefs = await SharedPreferences.getInstance();
    pinnedChatIds = prefs.getStringList('pinned_chats') ?? [];
    archivedChatIds = prefs.getStringList('archived_chats') ?? [];
    notifyListeners();
  }

  Future<void> togglePinChat(String chatId, BuildContext context) async {
    final prefs = await SharedPreferences.getInstance();
    if (pinnedChatIds.contains(chatId)) {
      pinnedChatIds.remove(chatId);
    } else {
      if (pinnedChatIds.length >= 3) {
        SnackbarHelper.showError(context, 'You can only pin up to 3 chats');
        return;
      }
      pinnedChatIds.add(chatId);
    }
    await prefs.setStringList('pinned_chats', pinnedChatIds);
    notifyListeners();
  }

  Future<void> toggleArchiveChat(String chatId) async {
    final prefs = await SharedPreferences.getInstance();
    if (archivedChatIds.contains(chatId)) {
      archivedChatIds.remove(chatId);
    } else {
      archivedChatIds.add(chatId);
    }
    await prefs.setStringList('archived_chats', archivedChatIds);
    notifyListeners();
  }

  updateIsLoading(bool value) {
    isLoading = value;
    notifyListeners();
  }

  updateIsSearch() {
    searchController.clear();
    isSearch = !isSearch;
    notifyListeners();
  }

  String? uid;
  updateUid(String value) {
    uid = value;
  }

  TextEditingController controller = TextEditingController();
  String fmctoken = "";

  Future<dynamic> isMeassageAvalable(String uid) async {
    fmctoken = preferences.fcmToken;
    notifyListeners();
  }

  List<ChatModel> searchIndexList = [];

  searchIteam(String keyword) {
    searchIndexList = [];

    searchIndexList = chatUsers
        .where(
          (element) =>
              element.name.toLowerCase().contains(keyword.toLowerCase()),
        )
        .toList();

    notifyListeners();
  }

  List<ChatModel> chatUsers = [];
  bool isLoadingchat = true;

  /// Total number of unread messages across all chats (used by bottom bar badge)
  int get totalUnreadCount {
    if (streamChatClient.state.currentUser == null) return 0;
    return streamChatClient.state.totalUnreadCount;
  }

  /// Called when user opens a chat — resets local badge and marks messages read on server
  Future<void> resetUnreadCount(
    String otherUserId,
    BuildContext context,
  ) async {
    final currentUserId = Provider.of<HomeProvider>(context, listen: false).uid;
    final chatRoomId = getChatRoomId(currentUserId, otherUserId);

    // Reset locally immediately so badge disappears without waiting for server
    final idx = chatUsers.indexWhere((c) => c.chatId == chatRoomId);
    if (idx != -1 && chatUsers[idx].unreadCount > 0) {
      chatUsers[idx].unreadCount = 0;
      notifyListeners();
    }

    // Tell backend to reset unread counters (fire & forget)
    try {
      await DioClient().post(
        '${Config.baseUrlApi}${Config.chatMarkRead}',
        data: {'uid': currentUserId, 'chat_id': chatRoomId},
      );
    } catch (_) {}
  }

  void updateLastMessage(
    String receiverId,
    String lastMessage,
    String currentUserId,
  ) {
    final chatRoomId = getChatRoomId(currentUserId, receiverId);
    final idx = chatUsers.indexWhere((chat) => chat.chatId == chatRoomId);
    if (idx != -1) {
      chatUsers[idx].lastMessage = lastMessage;
      notifyListeners();
    }
  }

  Future getChatUserList(BuildContext context) async {
    Map data = {"uid": Provider.of<HomeProvider>(context, listen: false).uid};

    try {
      var response = await DioClient().post(
        "${Config.baseUrlApi}${Config.chatList}",
        data: data,
      );
      print("+ + + + + +:----- ${response.data}");
      if (response.statusCode == 200) {
        var chatResponse = ChatModelResponse.fromJson(response.data);
        chatUsers = chatResponse.chats;
        notifyListeners();
      } else {
        notifyListeners();
      }
    } catch (e) {
      SnackbarHelper.showError(context, e.toString());
    }
  }

  ScrollController scrollController = ScrollController();
  late ScrollController controllerscrollere;
  List chatofdate = [];

  void scrollDown() {
    scrollController.animateTo(
      scrollController.position.maxScrollExtent,
      duration: const Duration(milliseconds: 200),
      curve: Curves.easeInOut,
    );
  }

  final DioClient _api = DioClient();

  void sendPushMessage(
    String body,
    String title,
    String token,
    BuildContext context,
  ) async {
    final dio = Dio();

    print("++++send meshj++++:--  ${Config.firebaseKey}");
    try {
      final response = await dio.post(
        'https://fcm.googleapis.com/v1/projects/${Config.projectID}/messages:send',
        options: Options(
          headers: {
            'Content-Type': 'application/json',
            'Authorization': 'Bearer ${Config.firebaseKey}',
          },
        ),
        data: jsonEncode({
          'message': {
            'token': token,
            'notification': {'title': title, 'body': body},
            'data': {
              'click_action': 'FLUTTER_NOTIFICATION_CLICK',
              'id': Provider.of<HomeProvider>(context, listen: false).uid,
              'name': Provider.of<HomeProvider>(
                context,
                listen: false,
              ).userlocalData.userLogin!.name,
              'propic': Provider.of<HomeProvider>(context, listen: false)
                  .userlocalData
                  .userLogin!
                  .profilePic
                  .toString()
                  .split("\$;")
                  .first,
              'status': 'done',
            },
          },
        }),
      );

      if (response.statusCode == 200) {
        print('done');
      } else {
        print('Failed to send push notification: ${response.data}');
      }
    } catch (e) {
      print("Error push notificatioDDn: $e");
    }
  }

  Future<void> vcNotificationMessage(
    String body,
    String title,
    String token,
    BuildContext context,
    String vcId,
  ) async {
    final dio = Dio();
    print("++++send message++++:--  ${Config.firebaseKey}");

    try {
      final response = await dio.post(
        'https://fcm.googleapis.com/v1/projects/${Config.projectID}/messages:send',
        options: Options(
          headers: {
            'Content-Type': 'application/json',
            'Authorization': 'Bearer ${Config.firebaseKey}',
          },
        ),
        data: jsonEncode({
          'message': {
            'token': token,
            'notification': {'title': title, 'body': body},
            'data': {
              'click_action': 'FLUTTER_NOTIFICATION_CLICK',
              'id': Provider.of<HomeProvider>(context, listen: false).uid,
              'name': Provider.of<HomeProvider>(
                context,
                listen: false,
              ).userlocalData.userLogin!.name,
              'propic': Provider.of<HomeProvider>(context, listen: false)
                  .userlocalData
                  .userLogin!
                  .profilePic
                  .toString()
                  .split("\$;")
                  .first,
              'vcId': vcId,
              'status': 'done',
            },
          },
        }),
      );

      if (response.statusCode == 200) {
        print('Push notification sent successfully');
      } else {
        print('Failed to send push notification: ${response.data}');
      }
    } catch (e) {
      if (e is DioException) {
        print("Dio error: ${e.response?.statusCode} - ${e.response?.data}");
      } else {
        print("Unexpected error: $e");
      }
    }
  }

  Future<void> audioNotificationMessage(
    String body,
    String title,
    String token,
    BuildContext context,
    String vcId,
  ) async {
    final dio = Dio();
    print("++++send message++++:--  ${Config.firebaseKey}");

    try {
      final response = await dio.post(
        'https://fcm.googleapis.com/v1/projects/${Config.projectID}/messages:send',
        options: Options(
          headers: {
            'Content-Type': 'application/json',
            'Authorization': 'Bearer ${Config.firebaseKey}',
          },
        ),
        data: jsonEncode({
          'message': {
            'token': token,
            'notification': {'title': title, 'body': body},
            'data': {
              'click_action': 'FLUTTER_NOTIFICATION_CLICK',
              'id': Provider.of<HomeProvider>(context, listen: false).uid,
              'name': Provider.of<HomeProvider>(
                context,
                listen: false,
              ).userlocalData.userLogin!.name,
              'propic': Provider.of<HomeProvider>(context, listen: false)
                  .userlocalData
                  .userLogin!
                  .profilePic
                  .toString()
                  .split("\$;")
                  .first,
              'Audio': vcId,
              'status': 'done',
            },
          },
        }),
      );

      if (response.statusCode == 200) {
        print('Push notification sent successfully');
      } else {
        print('Failed to send push notification: ${response.data}');
      }
    } catch (e) {
      if (e is DioException) {
        print("Dio error: ${e.response?.statusCode} - ${e.response?.data}");
      } else {
        print("Unexpected error: $e");
      }
    }
  }

  Future<dynamic> isUserOnlie(String uid, bool isonline) async {
    // Online presence now handled separately (Supabase Realtime presence if needed)
  }

  late GetblockListApi getblockListApi;

  Future getblockklisttApi(context) async {
    Map data = {"uid": Provider.of<HomeProvider>(context, listen: false).uid};

    try {
      var response = await _api.post(
        "${Config.baseUrlApi}${Config.getblockapi}",
        data: data,
      );
      print("+ + + + + +:----- ${response.data}");
      if (response.statusCode == 200) {
        getblockListApi = GetblockListApi.fromJson(response.data);
        notifyListeners();
      } else {
        notifyListeners();
      }
    } catch (e) {
      SnackbarHelper.showError(context, e.toString());
    }
  }
}

String getChatRoomId(String user1Id, String user2Id) {
  final int1 = int.tryParse(user1Id);
  final int2 = int.tryParse(user2Id);
  if (int1 != null && int2 != null) {
    return int1 < int2 ? "${int1}_${int2}" : "${int2}_${int1}";
  }
  final ids = [user1Id, user2Id]..sort();
  return ids.join('_');
}
