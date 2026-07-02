import 'dart:convert';

class HomeModel {
  int? responseCode;
  bool? result;
  String? responseMsg;
  List<UserProfileData>? profilelist;
  String? currency;
  List<UserProfileData>? totalliked;
  String? directChat;
  String? likeMenu;
  String? audioVideo;
  String? filterInclude;
  String? chat;
  String? planName;
  int? planId;
  String? planDescription;
  int? isSubscribe;
  List<Plandata>? plandata;
  int? isVerify;
  int? coin;
  int? currentPage;
  bool? hasMore;

  HomeModel(
      {this.responseCode,
      this.result,
      this.responseMsg,
      this.profilelist,
      this.currency,
      this.totalliked,
      this.directChat,
      this.likeMenu,
      this.audioVideo,
      this.filterInclude,
      this.chat,
      this.planName,
      this.planId,
      this.planDescription,
      this.isSubscribe,
      this.plandata,
      this.isVerify,
      this.coin,
      this.currentPage,
      this.hasMore});

  HomeModel.fromJson(Map<String, dynamic> json) {
    // Use safe parsing everywhere to prevent "type 'String' is not subtype of 'int'" crashes
    responseCode = json['ResponseCode'] != null ? int.tryParse(json['ResponseCode'].toString()) : null;
    result = json['Result'];
    responseMsg = json['ResponseMsg'];
    if (json['profilelist'] != null) {
      profilelist = <UserProfileData>[];
      json['profilelist'].forEach((v) {
        profilelist!.add(UserProfileData.fromJson(v));
      });
    }
    currency = json['currency']?.toString();
    if (json['totalliked'] != null) {
      totalliked = <UserProfileData>[];
      json['totalliked'].forEach((v) {
        totalliked!.add(UserProfileData.fromJson(v));
      });
    }
    directChat = json['direct_chat']?.toString();
    likeMenu = json['Like_menu']?.toString();
    audioVideo = json['audio_video']?.toString();
    filterInclude = json['filter_include']?.toString();
    chat = json['chat']?.toString();
    planName = json['plan_name']?.toString();
    planId = json['plan_id'] != null ? int.tryParse(json['plan_id'].toString()) : null;
    planDescription = json['plan_description']?.toString();
    isSubscribe = json['is_subscribe'] != null ? int.tryParse(json['is_subscribe'].toString()) : null;
    if (json['plandata'] != null) {
      plandata = <Plandata>[];
      if (json['plandata'] is List) {
        json['plandata'].forEach((v) {
          plandata!.add(Plandata.fromJson(v));
        });
      } else if (json['plandata'] is Map) {
        plandata!.add(Plandata.fromJson(Map<String, dynamic>.from(json['plandata'])));
      }
    }
    isVerify = json['is_verify'] != null ? int.tryParse(json['is_verify'].toString()) : null;
    coin = json['coin'] != null ? int.tryParse(json['coin'].toString()) : null;
    currentPage = json['current_page'] != null ? int.tryParse(json['current_page'].toString()) : 1;
    hasMore = json['has_more'] ?? false;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['ResponseCode'] = responseCode;
    data['Result'] = result;
    data['ResponseMsg'] = responseMsg;
    if (profilelist != null) {
      data['profilelist'] = profilelist!.map((v) => v.toJson()).toList();
    }
    data['currency'] = currency;
    if (totalliked != null) {
      data['totalliked'] = totalliked!.map((v) => v.toJson()).toList();
    }
    data['direct_chat'] = directChat;
    data['Like_menu'] = likeMenu;
    data['audio_video'] = audioVideo;
    data['filter_include'] = filterInclude;
    data['chat'] = chat;
    data['plan_name'] = planName;
    data['plan_id'] = planId;
    data['plan_description'] = planDescription;
    data['is_subscribe'] = isSubscribe;
    if (plandata != null) {
      data['plandata'] = plandata!.map((v) => v.toJson()).toList();
    }
    data['is_verify'] = isVerify;
    data['coin'] = coin;
    data['current_page'] = currentPage;
    data['has_more'] = hasMore;
    return data;
  }
}

class UserProfileData {
  int? profileId;
  String? profileName;
  int? isSubscribe;
  String? currentRole;
  String? profileBio;
  String? personalBio;
  int? isVerify;
  String? profileAge;
  String? profileDistance;
  List<String>? profileImages;
  List<String>? profileInterests;
  List<String>? lookingFor;
  String? profileOccupation;
  String? profileCompany;
  int? profileConnections;
  int? matchRatio;
  List<String>? profileIndustry;
  List<String>? profileSkills;
  List<String>? profileLanguages;
  String? profileExperience;
  String? instagramUrl;
  String? linkedinUrl;
  int? onlineStatus;

  UserProfileData(
      {this.profileId,
      this.profileName,
      this.isSubscribe,
      this.currentRole,
      this.profileBio,
      this.personalBio,
      this.isVerify,
      this.profileAge,
      this.profileDistance,
      this.profileImages,
      this.profileInterests,
      this.lookingFor,
      this.profileOccupation,
      this.profileCompany,
      this.profileConnections,
      this.matchRatio,
      this.profileIndustry,
      this.profileSkills,
      this.profileLanguages,
      this.profileExperience,
      this.instagramUrl,
      this.linkedinUrl,
      this.onlineStatus});

  UserProfileData.fromJson(Map<String, dynamic> json) {
    profileId = json['profile_id'] != null ? int.tryParse(json['profile_id'].toString()) : null;
    profileName = json['profile_name']?.toString();
    isSubscribe = json['is_subscribe'] != null ? int.tryParse(json['is_subscribe'].toString()) : null;
    profileBio = json['profile_bio']?.toString();
    personalBio = json['personal_bio']?.toString();
    currentRole = json['current_role']?.toString();
    isVerify = json['is_verify'] != null ? int.tryParse(json['is_verify'].toString()) : null;
    profileAge = json['profile_age']?.toString();
    profileDistance = json['profile_distance']?.toString();
    if (json['profile_images'] != null) {
      profileImages = <String>[];
      json['profile_images'].forEach((v) {
        profileImages!.add(v.toString());
      });
    }
    if (json['profileInterests'] != null) {
      profileInterests = <String>[];
      json['profileInterests'].forEach((v) {
        profileInterests!.add(v.toString());
      });
    }
    lookingFor = _parseJsonList(json["looking_for"]);
    profileOccupation = json['profileOccupation'];
    profileCompany = json['profileCompany'];
    profileConnections =
        json['profileConnections'] != null ? int.tryParse(json['profileConnections'].toString()) : null;
    matchRatio = json['match_ratio'] != null ? int.tryParse(json['match_ratio'].toString()) : null;
    profileIndustry = _parseJsonList(json['profileIndustry']);
    profileSkills = _parseJsonList(json['profileSkills']);
    profileLanguages = _parseJsonList(json['profileLanguages']);
    profileExperience = json['profileExperience']?.toString();
    instagramUrl = json['instagram_url']?.toString();
    linkedinUrl = json['linkedin_url']?.toString();
    onlineStatus = json['online_status'] != null ? int.tryParse(json['online_status'].toString()) : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['profile_id'] = profileId;
    data['profile_name'] = profileName;
    data['is_subscribe'] = isSubscribe;
    data['profile_bio'] = profileBio;
    data['personal_bio'] = personalBio;
    data['is_verify'] = isVerify;
    data['current_role'] = currentRole;
    data['profile_age'] = profileAge;
    data['profile_distance'] = profileDistance;
    if (profileImages != null) {
      data['profile_images'] = profileImages!.map((v) => v).toList();
    }
    if (profileInterests != null) {
      data['profileInterests'] = profileInterests!.map((v) => v).toList();
    }
    data['looking_for'] = lookingFor;
    data['profileOccupation'] = profileOccupation;
    data['profileCompany'] = profileCompany;
    data['profileConnections'] = profileConnections;
    data['match_ratio'] = matchRatio;
    data['profileIndustry'] = profileIndustry;
    data['profileSkills'] = profileSkills;
    data['profileLanguages'] = profileLanguages;
    data['profileExperience'] = profileExperience;
    data['instagram_url'] = instagramUrl;
    data['linkedin_url'] = linkedinUrl;
    data['online_status'] = onlineStatus;
    return data;
  }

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

class Plandata {
  String? planTitle;
  String? planStartDate;
  String? planEndDate;
  String? transId;
  String? pName;
  String? amount;
  String? planDescription;

  Plandata({
    this.planTitle,
    this.planStartDate,
    this.planEndDate,
    this.transId,
    this.pName,
    this.amount,
    this.planDescription,
  });

  factory Plandata.fromJson(Map<String, dynamic> json) => Plandata(
        planTitle: json["plan_title"]?.toString(),
        planStartDate: json["plan_start_date"]?.toString(),
        planEndDate: json["plan_end_date"]?.toString(),
        transId: json["trans_id"]?.toString(),
        pName: json["p_name"]?.toString(),
        amount: json["amount"]?.toString(),
        planDescription: json["plan_description"]?.toString(),
      );

  Map<String, dynamic> toJson() => {
        "plan_title": planTitle,
        "plan_start_date": planStartDate,
        "plan_end_date": planEndDate,
        "trans_id": transId,
        "p_name": pName,
        "amount": amount,
        "plan_description": planDescription,
      };
}
