import 'dart:convert';

UserModel userModelFromJson(String str) => UserModel.fromJson(json.decode(str));

String userModelToJson(UserModel data) => json.encode(data.toJson());

class UserModel {
  int? responseCode;
  bool? result;
  String? responseMsg;
  String? currency;
  UserDataModel? userLogin;

  UserModel({
    this.responseCode,
    this.result,
    this.responseMsg,
    this.currency,
    this.userLogin,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) => UserModel(
        responseCode: json["ResponseCode"],
        result: json["Result"],
        responseMsg: json["ResponseMsg"],
        currency: json["currency"],
        userLogin: json["UserLogin"] == null
            ? json["UserProfile"] == null
                ? null
                : UserDataModel.fromJson(json["UserProfile"])
            : UserDataModel.fromJson(json["UserLogin"]),
      );

  Map<String, dynamic> toJson() => {
        "ResponseCode": responseCode,
        "Result": result,
        "ResponseMsg": responseMsg,
        "currency": currency,
        "UserLogin": userLogin?.toJson(),
      };
}

class UserDataModel {
  int? id;
  String? name;
  String? email;
  String? mobile;
  String? profilePic;
  String? gender;
  DateTime? dob;
  String? bio;
  String? personalBio;

  double? latitude;
  double? longitude;
  String? country;
  String? city;

  int? status;
  int? isVerify;
  int? isSubscribe;
  int? isFake;

  int? planId;
  DateTime? planStartDate;
  DateTime? planEndDate;

  String? currentRole;
  List<String>? industry;
  String? experienceYears;
  String? companyType;
  String? companyName;

  List<String>? skills;
  List<String>? lookingFor;

  List<String>? interest;
  List<String>? language;
  String? religion;
  String? relationGoal;
  String? searchPreference;
  String? radius;
  List<String>? otherPic;
  String? identityPicture;
  String? referBy;
  String? socialId;
  String? loginType;

  String? helpTopics;
  String? ccode;
  String? password;

  String? instagramUrl;
  String? facebookUrl;
  String? linkedinUrl;

  int? nexspaces;
  int? profileViews;
  double? responseRate;

  int? mutualConnections;
  String? bothCheckedInSpaceName;
  String? checkedInSpaceName;

  double? wallet;
  int? coin;

  int? showAge;
  int? showDistance;

  int? onlineStatus;
  int? canChat;
  DateTime? lastSeen;

  DateTime? createdAt;
  DateTime? updatedAt;

  UserDataModel();

  factory UserDataModel.fromJson(Map<String, dynamic> json) {
    return UserDataModel()
      ..id = json["id"]
      ..name = json["name"]
      ..email = json["email"]
      ..mobile = json["mobile"]
      ..profilePic = json["profile_pic"]
      ..gender = json["gender"]
      ..dob = json["dob"] == null ? null : DateTime.parse(json["dob"])
      ..bio = json["bio"]
      ..personalBio = json["personal_bio"]
      ..latitude = (json["latitude"] as num?)?.toDouble()
      ..longitude = (json["longitude"] as num?)?.toDouble()
      ..country = json["country"]
      ..city = json["city"]
      ..status = json["status"]
      ..isVerify = json["is_verify"]
      ..isSubscribe = json["is_subscribe"]
      ..isFake = json["is_fake"]
      ..planId = json["plan_id"]
      ..planStartDate = json["plan_start_date"] == null
          ? null
          : DateTime.parse(json["plan_start_date"])
      ..planEndDate = json["plan_end_date"] == null
          ? null
          : DateTime.parse(json["plan_end_date"])
      ..currentRole = json["current_role"]
      ..industry = _parseJsonList(json["industry"])
      ..experienceYears = json["experience_years"]
      ..companyType = json["company_type"]
      ..companyName = json["company_name"]
      ..skills = _parseJsonList(json["skills"])
      ..lookingFor = _parseJsonList(json["looking_for"])

      // 🔥 Restored fields
      ..interest = _parseJsonList(json["interest"])
      ..language = _parseJsonList(json["language"])
      ..religion = json["religion"]
      ..relationGoal = json["relation_goal"]
      ..searchPreference = json["search_preference"]
      ..radius = json["radius"].toString()
      ..otherPic = _parseJsonList(json["other_pic"])
      ..identityPicture = json["identity_picture"]
      ..referBy = json["refer_by"]
      ..socialId = json["social_id"]
      ..loginType = json["login_type"]
      ..helpTopics = json["help_topics"]
      ..ccode = json["ccode"]
      ..password = json["password"]
      ..instagramUrl = json["instagram_url"]
      ..facebookUrl = json["facebook_url"]
      ..linkedinUrl = json["linkedin_url"]
      ..nexspaces = json["nexspaces"]
      ..profileViews = json["profile_views"]
      ..responseRate = (json["response_rate"] as num?)?.toDouble()
      ..mutualConnections = json["mutual_connections"] != null
          ? int.tryParse(json["mutual_connections"].toString())
          : null
      ..bothCheckedInSpaceName = json["both_checked_in_space_name"]?.toString()
      ..checkedInSpaceName = json["checked_in_space_name"]?.toString()
      ..wallet = (json["wallet"] as num?)?.toDouble()
      ..coin = json["coin"]
      ..showAge = json["show_age"]
      ..showDistance = json["show_distance"]
      ..onlineStatus = json["online_status"]
      ..canChat = json["can_chat"]
      ..lastSeen =
          json["last_seen"] == null ? null : DateTime.parse(json["last_seen"])
      ..createdAt =
          json["created_at"] == null ? null : DateTime.parse(json["created_at"])
      ..updatedAt = json["updated_at"] == null
          ? null
          : DateTime.parse(json["updated_at"]);
  }

  Map<String, dynamic> toJson() => {
        "id": id,
        "name": name,
        "email": email,
        "mobile": mobile,
        "profile_pic": profilePic,
        "gender": gender,
        "dob": dob?.toIso8601String(),
        "bio": bio,
        "personal_bio": personalBio,
        "latitude": latitude,
        "longitude": longitude,
        "country": country,
        "city": city,
        "status": status,
        "is_verify": isVerify,
        "is_subscribe": isSubscribe,
        "is_fake": isFake,
        "plan_id": planId,
        "plan_start_date": planStartDate?.toIso8601String(),
        "plan_end_date": planEndDate?.toIso8601String(),
        "current_role": currentRole,
        "industry": industry,
        "experience_years": experienceYears,
        "company_type": companyType,
        "company_name": companyName,
        "skills": skills,
        "looking_for": lookingFor,
        "interest": interest,
        "language": language,
        "religion": religion,
        "relation_goal": relationGoal,
        "search_preference": searchPreference,
        "radius": radius,
        "other_pic": otherPic,
        "identity_picture": identityPicture,
        "refer_by": referBy,
        "social_id": socialId,
        "login_type": loginType,
        "help_topics": helpTopics,
        "instagram_url": instagramUrl,
        "facebook_url": facebookUrl,
        "linkedin_url": linkedinUrl,
        "nexspaces": nexspaces,
        "profile_views": profileViews,
        "response_rate": responseRate,
        "mutual_connections": mutualConnections,
        "both_checked_in_space_name": bothCheckedInSpaceName,
        "checked_in_space_name": checkedInSpaceName,
        "wallet": wallet,
        "coin": coin,
        "show_age": showAge,
        "show_distance": showDistance,
        "online_status": onlineStatus,
        "can_chat": canChat,
        "last_seen": lastSeen?.toIso8601String(),
        "created_at": createdAt?.toIso8601String(),
        "updated_at": updatedAt?.toIso8601String(),
      };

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
          // Not valid JSON - treat as comma-separated or single value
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
