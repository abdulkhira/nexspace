import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nexspace/core/analytics/analytics_service.dart';
import 'package:nexspace/presentation/widgets/snackbar_helper.dart';
import 'package:nexspace/modules/connections/cubit/connection_state_old.dart';
import 'package:nexspace/core/config.dart';
import 'package:nexspace/core/network/dio_client.dart';
import 'package:nexspace/data/models/browse_users_model.dart';
import 'package:nexspace/main.dart';
import 'package:nexspace/presentation/screens/BottomNavBar/homeProvider/homeprovier.dart';
import 'package:provider/provider.dart';
import 'package:stream_chat_flutter/stream_chat_flutter.dart';
import 'package:nexspace/presentation/firebase/chatting_provider.dart';

class ConnectionCubit extends Cubit<ConnectionStates> {
  ConnectionCubit() : super(ConnectionInitState());

  final DioClient _api = DioClient();

  Future<void> fetchRequests(context, {required String type, bool forceRefresh = false}) async {
    if (state is ConnectionCompleteState && !forceRefresh) {
      final currentState = state as ConnectionCompleteState;
      if (type == "received" && currentState.receivedRequests != null && currentState.receivedRequests!.isNotEmpty)
        return;
      if (type == "sent" && currentState.sentRequests != null && currentState.sentRequests!.isNotEmpty) return;
    }

    if (state is! ConnectionCompleteState) {
      emit(ConnectionLoadingState());
    }

    try {
      final home = Provider.of<HomeProvider>(context, listen: false);
      Map<String, dynamic> data = {
        "uid": preferences.uid,
        "latitude": home.lat,
        "longitude": home.lng,
        "type": type,
      };

      Response response = await _api.post("${Config.baseUrlApi}/connection/list", data: data);

      if (response.statusCode == 200 && response.data["Result"] == true) {
        List<BrowseUser> fetchedUsers =
            (response.data["UserList"] as List).map((i) => BrowseUser.fromJson(i)).toList();

        if (state is ConnectionCompleteState) {
          final currentState = state as ConnectionCompleteState;
          emit(type == "received"
              ? currentState.copyWith(receivedRequests: fetchedUsers)
              : currentState.copyWith(sentRequests: fetchedUsers));
        } else {
          emit(ConnectionCompleteState(
            receivedRequests: type == "received" ? fetchedUsers : [],
            sentRequests: type == "sent" ? fetchedUsers : [],
          ));
        }
      }
    } catch (e) {
      emit(ConnectionErrorState(e.toString()));
    }
  }

  Future<void> handleRequest(
    context, {
    required String profileId,
    required String action,
    required String currentType,
    String? note,
  }) async {
    try {
      Map<String, dynamic> data = {"uid": preferences.uid, "profile_id": profileId, "action": action};

      Response response = await _api.post("${Config.baseUrlApi}/connection/action", data: data);

      if (response.statusCode == 200 && response.data["Result"] == true) {
        // Track accept/reject
        if (action == 'accept') {
          AnalyticsService.logConnectRequestAccepted(profileId);
          // If there is a note, programmatically post it to the Stream Chat channel
          if (note != null && note.trim().isNotEmpty) {
            try {
              final currentUserId = preferences.uid;
              final channelId = getChatRoomId(currentUserId, profileId);
              final channel = streamChatClient.channel(
                'messaging',
                id: channelId,
                extraData: {
                  'members': [currentUserId, profileId],
                },
              );
              await channel.watch();
              await channel.sendMessage(
                Message(text: "💬 Request Note: ${note.trim()}"),
              );
            } catch (e) {
              debugPrint("Error sending connection note in chat: $e");
            }
          }
        } else {
          AnalyticsService.logConnectRequestRejected(profileId);
        }
        SnackbarHelper.showSuccess(context, response.data["ResponseMsg"]);
        fetchRequests(context, type: currentType, forceRefresh: true);
      } else {
        SnackbarHelper.showError(context, response.data["ResponseMsg"] ?? "Action failed");
      }
    } catch (e) {
      SnackbarHelper.showError(context, "Error: ${e.toString()}");
    }
  }

  Future<bool> cancelRequest(BuildContext context, {required String profileId}) async {
    try {
      Map<String, dynamic> data = {
        "uid": preferences.uid,
        "profile_id": profileId,
      };
      Response response = await _api.post("${Config.baseUrlApi}/connection/remove", data: data);
      if (response.statusCode == 200 && response.data["Result"] == true) {
        SnackbarHelper.showSuccess(context, response.data["ResponseMsg"] ?? "Request canceled");
        return true;
      } else {
        SnackbarHelper.showError(context, response.data["ResponseMsg"] ?? "Failed to cancel request");
        return false;
      }
    } catch (e) {
      SnackbarHelper.showError(context, "Error: ${e.toString()}");
      return false;
    }
  }
}
