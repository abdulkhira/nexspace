import 'dart:convert';
import 'package:google_maps_cluster_manager_2/google_maps_cluster_manager_2.dart';
import 'package:google_maps_flutter_platform_interface/src/types/location.dart';
import 'package:nexspace/data/models/homemodel.dart';

class BrowseUsersModel {
  int? responseCode;
  bool? result;
  String? responseMsg;
  List<BrowseUser>? userList;

  BrowseUsersModel({
    this.responseCode,
    this.result,
    this.responseMsg,
    this.userList,
  });

  factory BrowseUsersModel.fromJson(Map<String, dynamic> json) =>
      BrowseUsersModel(
        responseCode: json["ResponseCode"],
        result: json["Result"] == true || json["Result"] == true,
        responseMsg: json["ResponseMsg"],
        userList: json["UserList"] == null
            ? []
            : List<BrowseUser>.from(
                json["UserList"].map((x) => BrowseUser.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
        "ResponseCode": responseCode,
        "Result": result,
        "ResponseMsg": responseMsg,
        "UserList": userList == null
            ? []
            : List<dynamic>.from(userList!.map((x) => x.toJson())),
      };
}

class BrowseUser implements ClusterItem {
  int? profileId;
  String? name;
  String? profilePic;
  List<String>? industry;
  String? currentRole;
  String? experienceYears;
  double? distanceKm;
  int? nexspaces;
  int? profileViews;
  int? responseRate;
  int? isPremium;
  double? latitude;
  double? longitude;
  String? profileBio;
  String? personalBio;
  String? note;
  String? connectionStatus;
  String? companyName;
  int? mutualConnections;
  String? phone;
  String? contactName;
  int? canChat;
  int? onlineStatus;

  BrowseUser({
    this.profileId,
    this.name,
    this.profilePic,
    this.industry,
    this.currentRole,
    this.experienceYears,
    this.distanceKm,
    this.nexspaces,
    this.profileViews,
    this.responseRate,
    this.isPremium,
    this.latitude,
    this.longitude,
    this.profileBio,
    this.personalBio,
    this.note,
    this.connectionStatus,
    this.companyName,
    this.mutualConnections,
    this.phone,
    this.contactName,
    this.canChat,
    this.onlineStatus,
  });

  factory BrowseUser.fromJson(Map<String, dynamic> json) => BrowseUser(
        profileId: json["profile_id"] != null
            ? int.tryParse(json["profile_id"].toString())
            : json["user_id"] != null
                ? int.tryParse(json["user_id"].toString())
                : null,
        name: json["name"]?.toString(),
        profilePic: json["profile_pic"]?.toString(),
        industry: _parseJsonList(json["industry"]),
        currentRole: json["current_role"]?.toString(),
        experienceYears: json["experience_years"]?.toString(),
        distanceKm: json["distance_km"] != null
            ? double.tryParse(json["distance_km"].toString())
            : 0,
        nexspaces: json["nexspaces"] != null
            ? int.tryParse(json["nexspaces"].toString())
            : null,
        profileViews: json["profile_views"] != null
            ? int.tryParse(json["profile_views"].toString())
            : null,
        responseRate: json["response_rate"] != null
            ? int.tryParse(json["response_rate"].toString())
            : null,
        isPremium: json["is_premium"] != null
            ? int.tryParse(json["is_premium"].toString())
            : null,
        latitude: json["latitude"] != null
            ? double.tryParse(json["latitude"].toString())
            : null,
        longitude: json["longitude"] != null
            ? double.tryParse(json["longitude"].toString())
            : null,
        profileBio: json["profile_bio"]?.toString(),
        personalBio: json["personal_bio"]?.toString(),
        note: json["note"]?.toString(),
        connectionStatus: json["connection_status"]?.toString(),
        companyName: json["company_name"]?.toString(),
        mutualConnections: json["mutual_connections"] != null
            ? int.tryParse(json["mutual_connections"].toString())
            : 0,
        phone: json["phone"]?.toString(),
        contactName: json["contact_name"]?.toString(),
        canChat: json["can_chat"] != null
            ? int.tryParse(json["can_chat"].toString())
            : null,
        onlineStatus: json["online_status"] != null
            ? int.tryParse(json["online_status"].toString())
            : null,
      );

  Map<String, dynamic> toJson() => {
        "profile_id": profileId,
        "name": name,
        "profile_pic": profilePic,
        "industry": industry,
        "current_role": currentRole,
        "experience_years": experienceYears,
        "distance_km": distanceKm,
        "nexspaces": nexspaces,
        "profile_views": profileViews,
        "response_rate": responseRate,
        "is_premium": isPremium,
        "latitude": latitude,
        "longitude": longitude,
        "profile_bio": profileBio,
        "personal_bio": personalBio,
        "note": note,
        "connection_status": connectionStatus,
        "company_name": companyName,
        "mutual_connections": mutualConnections,
        "phone": phone,
        "contact_name": contactName,
        "can_chat": canChat,
        "online_status": onlineStatus,
      };

  UserProfileData toUserProfileData() => UserProfileData(
        profileId: profileId,
        profileName: name,
        profileBio: profileBio,
        personalBio: personalBio,
        profileDistance: distanceKm?.toString(),
        profileOccupation: currentRole,
        profileConnections: profileViews,
        matchRatio: responseRate,
        profileImages: profilePic != null ? [profilePic!] : null,
        profileIndustry: industry,
      );

  @override
  String get geohash => "";

  @override
  LatLng get location => LatLng(latitude ?? 0, longitude ?? 0);

  static List<String>? _parseJsonList(dynamic value) {
    if (value == null) return null;
    try {
      if (value is List) {
        return List<String>.from(value);
      }
      if (value is String) {
        try {
          final decoded = jsonDecode(value);
          if (decoded is List) {
            return List<String>.from(decoded);
          }
        } catch (_) {
          if (value.contains(",")) {
            return value.split(',').map((e) => e.trim()).toList();
          }
          return [value];
        }
      }
    } catch (_) {}
    return null;
  }
}
