class UpdateProfileModel {
  String? name;
  String? email;
  String? mobile;
  String? ccode;
  String? birthDate;
  String? searchPreference;
  String? radiusSearch;
  String? relationGoal;
  String? profileBio;
  String? personalBio;
  String? interest;
  String? language;
  String? gender;
  String? latitude;
  String? longitude;
  String? religion;
  String? height;

  // Professional profile
  String? currentRole;
  String? industry;
  String? experienceYears;
  String? companyType;
  String? companyName;

  // Social
  String? instagramUrl;
  String? facebookUrl;
  String? linkedinUrl;

  String? skills;
  String? helpTopics;
  String? lookingFor;
  String? city;

  // Images
  List<dynamic>? images;

  UpdateProfileModel({
    this.name,
    this.email,
    this.mobile,
    this.ccode,
    this.birthDate,
    this.searchPreference,
    this.radiusSearch,
    this.relationGoal,
    this.profileBio,
    this.personalBio,
    this.interest,
    this.language,
    this.gender,
    this.latitude,
    this.longitude,
    this.religion,
    this.height,
    this.currentRole,
    this.industry,
    this.experienceYears,
    this.companyType,
    this.companyName,
    this.instagramUrl,
    this.facebookUrl,
    this.linkedinUrl,
    this.skills,
    this.helpTopics,
    this.lookingFor,
    this.city,
    this.images,
  });

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = {};

    void add(String key, dynamic value) {
      if (value != null && value.toString().isNotEmpty) {
        data[key] = value;
      }
    }

    add('name', name);
    add('email', email);
    add('mobile', mobile);
    add('ccode', ccode);
    add('birth_date', birthDate);
    add('search_preference', searchPreference);
    add('radius_search', radiusSearch);
    add('relation_goal', relationGoal);
    add('profile_bio', profileBio);
    add('personal_bio', personalBio);
    add('interest', interest);
    add('language', language);
    add('gender', gender);
    add('lats', latitude);
    add('longs', longitude);
    add('religion', religion);
    add('height', height);

    add('current_role', currentRole);
    add('industry', industry);
    add('experience_years', experienceYears);
    add('company_type', companyType);
    add('company_name', companyName);

    add('skills', skills);
    add('help_topics', helpTopics);
    add('looking_for', lookingFor);
    add('city', city);

    add('instagram_url', instagramUrl);
    add('facebook_url', facebookUrl);
    add('linkedin_url', linkedinUrl);

    return data;
  }
}
