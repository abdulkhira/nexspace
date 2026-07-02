import 'package:flutter/material.dart';
import 'package:flutter_glide/flutter_glide.dart';
import 'package:nexspace/core/app_design_system.dart';
import 'package:nexspace/data/models/homemodel.dart';
import 'package:nexspace/presentation/screens/BottomNavBar/homeProvider/homeprovier.dart';
import 'package:nexspace/modules/profile/screens/user_profile_page.dart';
import 'package:nexspace/presentation/screens/other/wishlist/wishlist_provider.dart';
import 'package:provider/provider.dart';
import 'package:nexspace/presentation/widgets/connect_bottom_sheet.dart';

class UserProfileCard extends StatefulWidget {
  final UserProfileData profile;
  final int index;
  final HomeModel homeData;
  final HomeProvider homeProvider;
  final VoidCallback onNext;
  final VoidCallback onConnect;
  final VoidCallback? onLike;
  final bool isLiked;

  const UserProfileCard({
    super.key,
    required this.profile,
    required this.index,
    required this.homeData,
    required this.homeProvider,
    required this.onNext,
    required this.onConnect,
    this.onLike,
    this.isLiked = false,
  });

  @override
  State<UserProfileCard> createState() => _UserProfileCardState();
}

class _UserProfileCardState extends State<UserProfileCard> {
  static const Color _teal = Color(0xFF05678D);

  bool _showingPersonalSide = false;

  @override
  void initState() {
    super.initState();
  }

  bool _hasRealBio(String? bio) {
    if (bio == null || bio.trim().isEmpty) return false;
    final cleanBio = bio
        .trim()
        .replaceAll('\n', ' ')
        .replaceAll('\r', '')
        .replaceAll('  ', ' ');
    final template =
        'Business professional based in Dar es Salaam, Tanzania. Passionate about networking and growth.';
    if (cleanBio.toLowerCase() == template.toLowerCase()) return false;
    return true;
  }

  void _toggleView() {
    setState(() {
      _showingPersonalSide = !_showingPersonalSide;
    });
  }

  UserProfileData get profile => widget.profile;
  HomeProvider get homeProvider => widget.homeProvider;
  VoidCallback get onNext => widget.onNext;
  VoidCallback get onConnect => widget.onConnect;
  VoidCallback? get onLike => widget.onLike;
  bool get isLiked => widget.isLiked;

  String _initials(String? name) {
    if (name == null || name.trim().isEmpty) return '?';
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.length == 1) return parts[0][0].toUpperCase();
    return (parts[0][0] + parts[1][0]).toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final hasPhoto =
        profile.profileImages != null && profile.profileImages!.isNotEmpty;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Padding(
      padding: const EdgeInsets.only(left: 16, right: 16, top: 6, bottom: 12),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF1A2733) : Colors.white,
              borderRadius: BorderRadius.circular(28),
              boxShadow: [
                BoxShadow(
                  color: _teal.withValues(alpha: 0.10),
                  blurRadius: 28,
                  offset: const Offset(0, 8),
                ),
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              children: [
                // ── Fixed Header ─────────────────────────────────────────────
                GestureDetector(
                  onTap: _viewProfile,
                  child: _buildHeader(hasPhoto, isDark),
                ),

                // ── Fixed Insight Bar ────────────────────────────────────────
                _buildInsightBar(isDark),

                // ── Interactive Content Section ──────────────────────────────
                Expanded(
                  child: GestureDetector(
                    onTap: _toggleView,
                    behavior: HitTestBehavior.opaque,
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 250),
                      transitionBuilder: (child, animation) {
                        return FadeTransition(opacity: animation, child: child);
                      },
                      child: _showingPersonalSide
                          ? _buildPersonalSide(context, isDark)
                          : _buildProfessionalSide(context, isDark),
                    ),
                  ),
                ),

                // ── Pinned action buttons ─────────────────────────────────
                _buildPinnedButtons(context, isDark),
              ],
            ),
          ),
          Positioned(
            right: -12,
            top: 0,
            bottom: 0,
            child: Center(
              child: GestureDetector(
                onTap: onNext,
                child: Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: isDark ? const Color(0xFF1E2F3D) : Colors.white,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.12),
                        blurRadius: 8,
                        offset: const Offset(0, 3),
                      ),
                    ],
                    border: Border.all(
                      color: isDark ? Colors.white10 : const Color(0xFFE2E8F0),
                      width: 1.2,
                    ),
                  ),
                  child: const Icon(
                    Icons.chevron_right_rounded,
                    size: 24,
                    color: LColors.teal,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _viewProfile() async {
    final result = await Navigator.pushNamed(
      context,
      UserProfilePage.profilePageRoute,
      arguments: {"profileId": profile.profileId},
    );
    if (result == true) {
      onConnect();
    }
  }

  Widget _buildHeader(bool hasPhoto, bool isDark) {
    final occupation = profile.profileOccupation ?? profile.currentRole ?? '';
    final company = profile.profileCompany ?? '';
    final roleCompanyText = [
      if (occupation.isNotEmpty) occupation,
      if (company.isNotEmpty) company,
    ].join(' @ ');

    final industryText =
        (profile.profileIndustry != null && profile.profileIndustry!.isNotEmpty)
        ? profile.profileIndustry!.join(', ')
        : '';

    return Container(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: isDark
              ? [const Color(0xFF162534), const Color(0xFF0F1E2A)]
              : [const Color(0xFFE6F3F5), Colors.white],
        ),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        border: Border(
          bottom: BorderSide(
            color: isDark
                ? Colors.white.withOpacity(0.08)
                : const Color(0xFFD3ECEF),
            width: 1,
          ),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // ── Circle avatar with Online indicator ────────────────────────
          Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: LColors.teal.withOpacity(0.4),
                    width: 2.5,
                  ),
                ),
                child: ClipOval(
                  child: hasPhoto
                      ? GlideImage(
                          profile.profileImages!.first,
                          fit: BoxFit.cover,
                          placeholder: const SizedBox.shrink(),
                          shimmerBaseColor: const Color(0xFFB0CDE8),
                          shimmerHighlightColor: const Color(0xFFD6E9F5),
                          errorWidget: _initialsCircle(),
                        )
                      : _initialsCircle(),
                ),
              ),
              if (profile.onlineStatus == 1)
                Positioned(
                  bottom: 2,
                  right: 2,
                  child: Container(
                    width: 14,
                    height: 14,
                    decoration: BoxDecoration(
                      color: Colors.green,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: isDark ? const Color(0xFF1A2733) : Colors.white,
                        width: 2,
                      ),
                    ),
                  ),
                ),
            ],
          ),

          const SizedBox(width: 14),

          // ── Details block ────────────────────────────────────────────
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        profile.profileName ?? '',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: isDark ? Colors.white : LColors.textPrimary,
                          fontFamily: 'Satoshi-Bold',
                          letterSpacing: 0.1,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (profile.isVerify == 1) ...[
                      const SizedBox(width: 4),
                      const Icon(
                        Icons.verified_rounded,
                        size: 16,
                        color: LColors.teal,
                      ),
                    ],
                    const SizedBox(width: 8),
                    // Favorite button
                    Consumer<WishlistProvider>(
                      builder: (context, wishlistProvider, _) {
                        final isWishlisted = wishlistProvider.isInWishlist(
                          profile.profileId ?? 0,
                        );
                        return GestureDetector(
                          onTap: () => wishlistProvider.toggleWishlist(
                            profile.profileId ?? 0,
                          ),
                          child: Icon(
                            isWishlisted
                                ? Icons.favorite_rounded
                                : Icons.favorite_border_rounded,
                            size: 20,
                            color: isWishlisted
                                ? Colors.red
                                : (isDark ? Colors.white70 : Colors.black54),
                          ),
                        );
                      },
                    ),
                  ],
                ),
                if (roleCompanyText.isNotEmpty) ...[
                  const SizedBox(height: 3),
                  Text(
                    roleCompanyText,
                    style: const TextStyle(
                      fontSize: 12,
                      color: LColors.teal,
                      fontWeight: FontWeight.w600,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
                if (industryText.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    industryText,
                    style: TextStyle(
                      fontSize: 11,
                      color: isDark ? Colors.white70 : LColors.textSecondary,
                      fontWeight: FontWeight.w500,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInsightBar(bool isDark) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF243040) : const Color(0xFFF3F7F9),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark
              ? Colors.white.withOpacity(0.08)
              : const Color(0xFFE2E8F0),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: _insightItem(
              Icons.location_on_rounded,
              profile.profileDistance ?? 'Nearby',
              isDark,
            ),
          ),
          Container(
            width: 1,
            height: 20,
            color: isDark ? Colors.white12 : const Color(0xFFCBD5E1),
          ),
          Expanded(
            child: _insightItem(
              Icons.people_alt_rounded,
              profile.profileConnections != null
                  ? '${profile.profileConnections} Connections'
                  : '0 Connections',
              isDark,
            ),
          ),
          Container(
            width: 1,
            height: 20,
            color: isDark ? Colors.white12 : const Color(0xFFCBD5E1),
          ),
          Expanded(
            child: _insightItem(
              Icons.work_history_rounded,
              (profile.profileExperience != null &&
                      profile.profileExperience!.isNotEmpty)
                  ? profile.profileExperience!
                  : '0 Yrs Exp',
              isDark,
            ),
          ),
        ],
      ),
    );
  }

  Widget _insightItem(IconData icon, String text, bool isDark) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 16, color: LColors.teal),
        const SizedBox(height: 4),
        Text(
          text,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: isDark ? Colors.white70 : LColors.textPrimary,
          ),
          textAlign: TextAlign.center,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }

  Widget _initialsCircle() {
    return Container(
      color: const Color(0xFFB0CDE8),
      child: Center(
        child: Text(
          _initials(profile.profileName),
          style: const TextStyle(
            fontSize: 26,
            fontWeight: FontWeight.w800,
            color: _teal,
            fontFamily: 'Satoshi-Bold',
          ),
        ),
      ),
    );
  }

  // ── Flip Hint Widget ───────────────────────────────────────────────────────
  Widget _buildFlipHint(bool isDark, String text, IconData icon) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 12, color: LColors.teal.withValues(alpha: 0.6)),
          const SizedBox(width: 6),
          Text(
            text,
            style: TextStyle(
              fontSize: 11,
              color: LColors.teal.withValues(alpha: 0.7),
              fontWeight: FontWeight.w500,
              letterSpacing: 0.3,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyPlaceholder(
    bool isDark,
    String title,
    String description,
    IconData icon,
  ) {
    final titleColor = isDark ? Colors.white : LColors.textPrimary;
    final textSecondary = isDark
        ? LColors.textSecondaryDk
        : LColors.textSecondary;
    final cardBg = isDark ? const Color(0xFF243040) : const Color(0xFFF8FAFC);
    final borderColor = isDark
        ? Colors.white.withValues(alpha: 0.06)
        : const Color(0xFFE2E8F0);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      margin: const EdgeInsets.symmetric(horizontal: 20),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: borderColor, width: 1.2),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: LColors.teal.withValues(alpha: 0.1),
            ),
            child: Icon(icon, size: 28, color: LColors.teal),
          ),
          const SizedBox(height: 14),
          Text(
            title,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w800,
              color: titleColor,
              fontFamily: 'Satoshi-Bold',
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 6),
          Text(
            description,
            style: TextStyle(
              fontSize: 11.5,
              color: textSecondary,
              height: 1.4,
              fontFamily: 'Satoshi-Regular',
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  // ── Professional Side (Front) ────────────────────────────────────────────────
  Widget _buildProfessionalSide(BuildContext context, bool isDark) {
    final textSecondary = isDark
        ? LColors.textSecondaryDk
        : LColors.textSecondary;

    final hasBio = _hasRealBio(profile.profileBio);
    final hasLookingFor =
        profile.lookingFor != null &&
        profile.lookingFor!
            .where((t) => t.isNotEmpty && t.toLowerCase() != 'null')
            .isNotEmpty;
    final hasSkills =
        profile.profileSkills != null &&
        profile.profileSkills!
            .where((t) => t.isNotEmpty && t.toLowerCase() != 'null')
            .isNotEmpty;

    final hasContent = hasBio || hasLookingFor || hasSkills;

    return Container(
      key: const ValueKey('professional'),
      color: isDark ? const Color(0xFF1A2733) : Colors.white,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildFlipHint(
            isDark,
            'Tap to view personal details',
            Icons.touch_app_rounded,
          ),
          if (hasContent)
            Expanded(
              child: SingleChildScrollView(
                physics: const ClampingScrollPhysics(),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (hasBio) ...[
                        Text(
                          'Professional Bio',
                          style: TextStyle(
                            fontSize: 11,
                            color: textSecondary,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.4,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          profile.profileBio!,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 13,
                            color: isDark
                                ? Colors.white
                                : const Color(0xFF1A3040),
                            height: 1.5,
                            fontFamily: 'Satoshi-Regular',
                          ),
                        ),
                        const SizedBox(height: 14),
                      ],
                      if (hasLookingFor) ...[
                        Text(
                          'Looking For',
                          style: TextStyle(
                            fontSize: 11,
                            color: textSecondary,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.4,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: profile.lookingFor!
                              .where(
                                (t) =>
                                    t.isNotEmpty && t.toLowerCase() != 'null',
                              )
                              .map(
                                (tag) => LTagChip(
                                  tag,
                                  outlined: true,
                                  isDark: isDark,
                                ),
                              )
                              .toList(),
                        ),
                        const SizedBox(height: 14),
                      ],
                      if (hasSkills) ...[
                        Text(
                          'Top Skills',
                          style: TextStyle(
                            fontSize: 11,
                            color: textSecondary,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.4,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: profile.profileSkills!
                              .where(
                                (t) =>
                                    t.isNotEmpty && t.toLowerCase() != 'null',
                              )
                              .take(3)
                              .map(
                                (skill) => LTagChip(
                                  skill,
                                  outlined: false,
                                  isDark: isDark,
                                ),
                              )
                              .toList(),
                        ),
                        const SizedBox(height: 14),
                      ],
                    ],
                  ),
                ),
              ),
            )
          else
            Expanded(
              child: Center(
                child: _buildEmptyPlaceholder(
                  isDark,
                  'No Additional Details',
                  '${profile.profileName ?? "This user"} hasn\'t added a professional bio, skills, or looking-for preferences to their profile yet.',
                  Icons.business_center_rounded,
                ),
              ),
            ),
        ],
      ),
    );
  }

  // ── Personal Side (Back) ────────────────────────────────────────────────────
  Widget _buildPersonalSide(BuildContext context, bool isDark) {
    final textSecondary = isDark
        ? LColors.textSecondaryDk
        : LColors.textSecondary;

    final hasBio = _hasRealBio(profile.personalBio);
    final hasInterests =
        profile.profileInterests != null &&
        profile.profileInterests!
            .where((t) => t.isNotEmpty && t.toLowerCase() != 'null')
            .isNotEmpty;
    final hasLanguages =
        profile.profileLanguages != null &&
        profile.profileLanguages!
            .where((t) => t.isNotEmpty && t.toLowerCase() != 'null')
            .isNotEmpty;

    final hasContent = hasBio || hasInterests || hasLanguages;

    return Container(
      key: const ValueKey('personal'),
      color: isDark ? const Color(0xFF1A2733) : Colors.white,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildFlipHint(
            isDark,
            'Tap to view professional details',
            Icons.business_center_rounded,
          ),
          if (hasContent)
            Expanded(
              child: SingleChildScrollView(
                physics: const ClampingScrollPhysics(),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (hasBio) ...[
                        Text(
                          'Personal Highlights',
                          style: TextStyle(
                            fontSize: 11,
                            color: textSecondary,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.4,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          profile.personalBio!,
                          maxLines: 4,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 13,
                            color: isDark
                                ? Colors.white
                                : const Color(0xFF1A3040),
                            height: 1.5,
                            fontFamily: 'Satoshi-Regular',
                          ),
                        ),
                        const SizedBox(height: 14),
                      ],
                      if (hasInterests) ...[
                        Text(
                          'Interests',
                          style: TextStyle(
                            fontSize: 11,
                            color: textSecondary,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.4,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: profile.profileInterests!
                              .where(
                                (t) =>
                                    t.isNotEmpty && t.toLowerCase() != 'null',
                              )
                              .map(
                                (tag) => LTagChip(
                                  tag,
                                  outlined: false,
                                  isDark: isDark,
                                ),
                              )
                              .toList(),
                        ),
                        const SizedBox(height: 14),
                      ],
                      if (hasLanguages) ...[
                        Text(
                          'Languages',
                          style: TextStyle(
                            fontSize: 11,
                            color: textSecondary,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.4,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: profile.profileLanguages!
                              .where(
                                (t) =>
                                    t.isNotEmpty && t.toLowerCase() != 'null',
                              )
                              .map(
                                (lang) => Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: isDark
                                        ? LColors.chipBgDark
                                        : LColors.chipBg,
                                    borderRadius: BorderRadius.circular(50),
                                    border: Border.all(
                                      color: isDark
                                          ? Colors.white.withOpacity(0.10)
                                          : LColors.chipBorder,
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        Icons.translate_rounded,
                                        size: 10,
                                        color: isDark
                                            ? Colors.white60
                                            : Colors.black54,
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        lang,
                                        style: TextStyle(
                                          fontSize: 11,
                                          color: isDark
                                              ? Colors.white70
                                              : LColors.textSecondary,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              )
                              .toList(),
                        ),
                        const SizedBox(height: 14),
                      ],
                    ],
                  ),
                ),
              ),
            )
          else
            Expanded(
              child: Center(
                child: _buildEmptyPlaceholder(
                  isDark,
                  'No Additional Details',
                  '${profile.profileName ?? "This user"} hasn\'t added a personal bio, interests, or languages to their profile yet.',
                  Icons.explore_outlined,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildPinnedButtons(BuildContext context, bool isDark) {
    final dividerColor = isDark
        ? Colors.white.withValues(alpha: 0.08)
        : const Color(0xFFE8F0F5);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Divider(height: 1, color: dividerColor),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
          child: _buildButtons(context, isDark),
        ),
      ],
    );
  }

  Widget _buildButtons(BuildContext context, bool isDark) {
    return Row(
      children: [
        // View Profile button (Secondary)
        Expanded(
          child: GestureDetector(
            onTap: _viewProfile,
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 13),
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF243040) : Colors.white,
                borderRadius: BorderRadius.circular(50),
                border: Border.all(
                  color: LColors.teal.withOpacity(0.35),
                  width: 1.2,
                ),
              ),
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.person_search_rounded,
                    size: 16,
                    color: LColors.teal,
                  ),
                  SizedBox(width: 6),
                  Text(
                    'View Profile',
                    style: TextStyle(
                      fontSize: 14,
                      color: LColors.teal,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(width: 8),
        // Connect button (Primary)
        Expanded(
          child: GestureDetector(
            onTap: () => showConnectBottomSheet(context, profile, onConnect),
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 13),
              decoration: BoxDecoration(
                color: LColors.teal,
                borderRadius: BorderRadius.circular(50),
                boxShadow: [
                  BoxShadow(
                    color: LColors.teal.withOpacity(0.40),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.handshake_outlined, size: 16, color: Colors.white),
                  SizedBox(width: 6),
                  Text(
                    'Connect',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  // ── Connect bottom sheet ───────────────────────────────────────────────────
  void showConnectBottomSheet(
    BuildContext context,
    UserProfileData user,
    VoidCallback onConnect,
  ) {
    showConnectionRequestBottomSheet(
      context: context,
      userId: user.profileId.toString(),
      userName: user.profileName ?? '',
      userProfilePic: user.profileImages?.isNotEmpty == true
          ? user.profileImages!.first
          : null,
      userRole: user.currentRole,
      onResult: (success) {
        if (success) {
          onConnect();
        }
      },
    );
  }
}
