import 'package:flutter/material.dart';
import 'package:nexspace/core/app_design_system.dart';
import 'package:nexspace/data/models/usermodel.dart';
import 'package:nexspace/presentation/widgets/custom_image.dart';

class UserProfileInfo extends StatelessWidget {
  final UserDataModel userLogin;
  final bool isOwnProfile;
  const UserProfileInfo({super.key, required this.userLogin, this.isOwnProfile = false});

  @override
  Widget build(BuildContext context) {
    final double completion = _calculateCompletion(userLogin);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final headerBg = isDark ? const Color(0xFF0F2030) : LColors.teal;
    final hasPhoto = (userLogin.profilePic ?? '').isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // ── Teal hero header ─────────────────────────────────────────
        Container(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
          decoration: BoxDecoration(
            color: headerBg,
            borderRadius: BorderRadius.circular(LRadius.lg),
            boxShadow: LShadows.card,
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Avatar with completion ring
              Stack(
                clipBehavior: Clip.none,
                children: [
                  if (isOwnProfile) ...[
                    SizedBox(
                      width: 72, height: 72,
                      child: CircularProgressIndicator(
                        strokeCap: StrokeCap.round,
                        strokeWidth: 3,
                        valueColor: AlwaysStoppedAnimation(Colors.white.withOpacity(0.70)),
                        backgroundColor: Colors.white.withOpacity(0.20),
                        value: completion,
                      ),
                    ),
                    Positioned(
                      top: 5, left: 5,
                      child: _buildAvatar(hasPhoto, size: 62),
                    ),
                    // Completion % badge
                    Positioned(
                      bottom: -4, left: 0, right: 0,
                      child: Center(
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: LColors.teal,
                            borderRadius: BorderRadius.circular(LRadius.pill),
                            border: Border.all(color: Colors.white, width: 1.5),
                          ),
                          child: Text(
                            '${(completion * 100).toStringAsFixed(0)}%',
                            style: const TextStyle(
                              color: Colors.white, fontSize: 8, fontWeight: FontWeight.w800),
                          ),
                        ),
                      ),
                    ),
                  ] else ...[
                    _buildAvatar(hasPhoto, size: 72),
                  ],
                ],
              ),
              const SizedBox(width: 14),
              // Name + role · industry + badges
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      userLogin.name ?? '',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                        fontFamily: 'Satoshi-Bold',
                      ),
                    ),
                    if ((userLogin.currentRole ?? '').isNotEmpty ||
                        (userLogin.industry != null && userLogin.industry!.isNotEmpty)) ...[
                      const SizedBox(height: 3),
                      Text(
                        [
                          userLogin.currentRole,
                          (userLogin.industry != null && userLogin.industry!.isNotEmpty) ? userLogin.industry!.join(', ') : null
                        ].where((s) => s != null && s!.isNotEmpty).cast<String>().join(' · '),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.white.withOpacity(0.85),
                        ),
                      ),
                    ],
                    if ((userLogin.city ?? '').isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Row(children: [
                        Icon(Icons.location_on_rounded, size: 11,
                            color: Colors.white.withOpacity(0.65)),
                        const SizedBox(width: 3),
                        Text(userLogin.city!,
                            style: TextStyle(
                                fontSize: 11,
                                color: Colors.white.withOpacity(0.70))),
                      ]),
                    ],
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 7, runSpacing: 5,
                      children: [
                        if (userLogin.isSubscribe == 1) const LPremiumBadge(),
                        if (userLogin.isVerify == 1)
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.20),
                              borderRadius:
                                  BorderRadius.circular(LRadius.pill),
                              border: Border.all(
                                  color: Colors.white.withOpacity(0.40)),
                            ),
                            child: const Row(mainAxisSize: MainAxisSize.min, children: [
                              Icon(Icons.verified_rounded,
                                  size: 10, color: Colors.white),
                              SizedBox(width: 4),
                              Text('Verified',
                                  style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 10,
                                      fontWeight: FontWeight.w700)),
                            ]),
                          ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.15),
                            borderRadius:
                                BorderRadius.circular(LRadius.pill),
                            border: Border.all(
                                color: Colors.white.withOpacity(0.30)),
                          ),
                          child: Text(
                            '${userLogin.coin ?? 0} Connections',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        // ── Stats row ─────────────────────────────────────────────────
        Container(
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(
            color: isDark ? LColors.surfaceDark : LColors.surface,
            borderRadius: BorderRadius.circular(LRadius.lg),
            boxShadow: LShadows.subtle,
            border: Border.all(
              color: isDark
                  ? Colors.white.withOpacity(0.06)
                  : LColors.chipBorder,
            ),
          ),
          child: Row(
            children: [
              _statCell(context, isDark,
                  userLogin.dob != null
                      ? '${DateTime.now().year - userLogin.dob!.year} yrs'
                      : '—',
                  'Age'),
              _vDivider(isDark),
              _statCell(context, isDark, userLogin.city ?? '—', 'Location'),
              _vDivider(isDark),
              _statCell(
                  context,
                  isDark,
                  (userLogin.experienceYears != null && userLogin.experienceYears!.trim().isNotEmpty)
                      ? userLogin.experienceYears!
                      : '0',
                  'Experience'),
            ],
          ),
        ),
      ],
    );
  }

  Widget _statCell(
      BuildContext context, bool isDark, String value, String label) {
    return Expanded(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            value,
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w800,
              color: isDark ? Colors.white : LColors.textPrimary,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              color: isDark ? LColors.textSecondaryDk : LColors.textSecondary,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _vDivider(bool isDark) => Container(
        width: 1,
        height: 32,
        color: isDark ? Colors.white.withOpacity(0.08) : LColors.divider,
      );

  double _calculateCompletion(UserDataModel user) {
    int filled = 0;
    const int total = 8;
    if (user.profilePic != null) filled++;
    if (user.bio != null) filled++;
    if (user.currentRole != null) filled++;
    if (user.industry != null) filled++;
    if (user.skills != null && user.skills!.isNotEmpty) filled++;
    if (user.lookingFor != null && user.lookingFor!.isNotEmpty) filled++;
    if (user.city != null) filled++;
    if (user.linkedinUrl != null) filled++;
    return filled / total;
  }

  Widget _buildAvatar(bool hasPhoto, {required double size}) {
    return Container(
      width: size, height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white.withOpacity(0.4), width: 2),
        color: const Color(0xFFB0CDE8),
      ),
      child: ClipOval(
        child: hasPhoto
            ? CustomRoundedImage(
                imageUrl: userLogin.profilePic!,
                radius: size / 2,
                userName: userLogin.name ?? '')
            : Center(
                child: Text(
                  (userLogin.name?.isNotEmpty == true)
                      ? userLogin.name![0].toUpperCase()
                      : 'U',
                  style: TextStyle(
                    fontSize: size * 0.35,
                    fontWeight: FontWeight.w800,
                    color: LColors.teal,
                  ),
                ),
              ),
      ),
    );
  }
}
