class SkippedUser {
  final String profileId;
  final String profileName;
  final String profilePic;
  final String city;
  final String currentRole;
  final String bio;

  SkippedUser({
    required this.profileId,
    required this.profileName,
    required this.profilePic,
    required this.city,
    required this.currentRole,
    required this.bio,
  });

  factory SkippedUser.fromJson(Map<String, dynamic> json) {
    return SkippedUser(
      profileId: json['profile_id']?.toString() ?? '',
      profileName: json['profile_name']?.toString() ?? '',
      profilePic: json['profile_pic']?.toString() ?? '',
      city: json['city']?.toString() ?? '',
      currentRole: json['current_role']?.toString() ?? '',
      bio: json['bio']?.toString() ?? '',
    );
  }
}
