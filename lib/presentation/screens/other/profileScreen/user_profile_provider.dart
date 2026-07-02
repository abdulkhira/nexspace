import 'package:dio/dio.dart';
import 'package:flutter/cupertino.dart';
import 'package:nexspace/core/config.dart';
import 'package:nexspace/data/models/usermodel.dart';
import 'package:nexspace/main.dart';

/// Represents the relationship between the current user and the profile being viewed.
enum ConnectionState2 { none, pending, accepted }

class UserProfileProvider extends ChangeNotifier {
  bool isLoading = true;
  UserDataModel userLogin = UserDataModel();
  dynamic _loadedProfileId;

  /// Connection status: 'none', 'pending', 'accepted'
  String connectionStatus = 'none';
  bool isSendingRequest = false;

  Future<UserModel> getUserProfile(context, dynamic userProfileId, {bool forceRefresh = false}) async {
    // Skip full reload if the same profile is already loaded and no force refresh
    if (!forceRefresh && _loadedProfileId != null && _loadedProfileId.toString() == userProfileId.toString() && !isLoading) {
      return UserModel(userLogin: userLogin);
    }

    if (isLoading == false) {
      isLoading = true;
      notifyListeners();
    }

    try {
      final body = <String, dynamic>{"uid": preferences.uid, "profile_id": userProfileId};

      await for (final data in dioClient.swrPost(
        "${Config.baseUrlApi}${Config.userInfo}",
        data: body,
        forceRefresh: forceRefresh,
      )) {
        if (data["Result"] == true) {
          userLogin = UserDataModel.fromJson(data["UserProfile"]);
        } else {
          userLogin = UserDataModel.fromJson(data);
        }
        _loadedProfileId = userProfileId;
        isLoading = false;
        notifyListeners();
      }

      // Fetch connection status in parallel (don't block profile load)
      fetchConnectionStatus(userProfileId.toString());

      return UserModel(userLogin: userLogin);
    } catch (e) {
      isLoading = false;
      notifyListeners();
      rethrow;
    }
  }

  void resetProfile() {
    _loadedProfileId = null;
    userLogin = UserDataModel();
    connectionStatus = 'none';
    isLoading = true;
  }

  Future<void> fetchConnectionStatus(String profileId) async {
    try {
      final response = await dioClient.post(
        "${Config.baseUrlApi}${Config.connectionStatus}",
        data: {"uid": preferences.uid, "profile_id": profileId},
      );
      if (response.statusCode == 200 && response.data["Result"] == true) {
        final status = response.data["status"] ?? 'none';
        final senderId = response.data["sender_id"]?.toString();
        if (status == 'pending') {
          if (senderId != null) {
            if (senderId == preferences.uid.toString()) {
              connectionStatus = 'pending_sent';
            } else {
              connectionStatus = 'pending_received';
            }
          } else {
            // Fallback for live production server
            final sentListResponse = await dioClient.post(
              "${Config.baseUrlApi}/connection/list",
              data: {"uid": preferences.uid, "type": "sent"},
            );
            bool isSender = false;
            if (sentListResponse.statusCode == 200 && sentListResponse.data["Result"] == true) {
              final list = sentListResponse.data["UserList"] as List?;
              if (list != null) {
                isSender = list.any((item) => item["profile_id"]?.toString() == profileId.toString());
              }
            }
            if (isSender) {
              connectionStatus = 'pending_sent';
            } else {
              connectionStatus = 'pending_received';
            }
          }
        } else {
          connectionStatus = status;
        }
        notifyListeners();
      }
    } catch (_) {}
  }

  void markRequestSent() {
    connectionStatus = 'pending_sent';
    isSendingRequest = false;
    notifyListeners();
  }

  Future<bool> handleConnectionAction(BuildContext context, String action) async {
    try {
      final body = {
        "uid": preferences.uid,
        "profile_id": _loadedProfileId.toString(),
        "action": action
      };
      final response = await dioClient.post(
        "${Config.baseUrlApi}/connection/action",
        data: body,
      );
      if (response.statusCode == 200 && response.data["Result"] == true) {
        if (action == 'accept') {
          connectionStatus = 'accepted';
        } else {
          connectionStatus = 'none';
        }
        notifyListeners();
        return true;
      }
    } catch (_) {}
    return false;
  }

  Future<bool> removeConnection() async {
    try {
      final body = {"uid": preferences.uid, "profile_id": _loadedProfileId.toString()};
      final response = await dioClient.post("${Config.baseUrlApi}/connection/remove", data: body);
      if (response.statusCode == 200 && response.data["Result"] == true) {
        connectionStatus = 'none';
        notifyListeners();
        return true;
      }
    } catch (_) {}
    return false;
  }

  UserDataModel convertData(Response response) {
    if (response.statusCode == 200) {
      if (response.data["Result"] == true) {
        var value = response.data["UserProfile"];
        return UserDataModel.fromJson(value);
      } else {
        return UserDataModel.fromJson(response.data);
      }
    } else {
      return UserDataModel.fromJson(response.data);
    }
  }
}
