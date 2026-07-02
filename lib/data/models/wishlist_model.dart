import 'package:nexspace/data/models/homemodel.dart';

class WishlistUser {
  final int profileId;
  final String name;
  final String profilePic;
  final String distance;
  final String companyName;
  final String currentRole;
  final String connectionStatus;
  final int? onlineStatus;

  WishlistUser({
    required this.profileId,
    required this.name,
    required this.profilePic,
    this.companyName = "",
    this.distance = "",
    this.currentRole = "",
    this.connectionStatus = "none",
    this.onlineStatus,
  });

  factory WishlistUser.fromJson(Map<String, dynamic> json) {
    return WishlistUser(
      profileId: json["profile_id"] ?? 0,
      name: json["profile_name"] ?? "",
      profilePic: json["profile_pic"] ?? "",
      companyName: json["company_name"] ?? "",
      currentRole: json["current_role"] ?? "",
      distance: json["distance"] ?? "",
      connectionStatus: json["connection_status"] ?? "none",
      onlineStatus: json["online_status"] != null
          ? int.tryParse(json["online_status"].toString())
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "profile_id": profileId,
      "profile_name": name,
      "profile_pic": profilePic,
      "company_name": companyName,
      "current_role": currentRole,
      "distance": distance,
      "connection_status": connectionStatus,
      "online_status": onlineStatus,
    };
  }

  UserProfileData toUserProfileData() {
    return UserProfileData(
      profileId: profileId,
      profileName: name,
      profileDistance: distance,
      profileCompany: companyName,
      profileOccupation: currentRole,
      profileImages: profilePic.isNotEmpty ? [profilePic] : null,
    );
  }
}
