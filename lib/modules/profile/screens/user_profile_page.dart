// ignore_for_file: unused_local_variable, avoid_print, use_build_context_synchronously
import 'package:nexspace/core/analytics/analytics_service.dart';
import 'package:nexspace/core/app_design_system.dart';
import 'package:nexspace/data/models/usermodel.dart';
import 'package:nexspace/main.dart';
import 'package:nexspace/presentation/screens/other/profileScreen/user_profile_provider.dart';
import 'package:nexspace/presentation/screens/other/profileScreen/widget/profile_activity.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:nexspace/modules/profile/widgets/profile_components.dart';
import 'package:nexspace/presentation/screens/other/profileScreen/profile_provider.dart';
import 'package:nexspace/presentation/widgets/connect_bottom_sheet.dart';
import 'package:nexspace/presentation/screens/other/profileAbout/detailprovider.dart';
import 'package:nexspace/presentation/widgets/snackbar_helper.dart';
import 'package:nexspace/presentation/widgets/main_button.dart';
import 'package:nexspace/presentation/widgets/sizeboxx.dart';

class UserProfilePage extends StatefulWidget {
  final dynamic profileId;
  const UserProfilePage({super.key, required this.profileId});
  static const profilePageRoute = "/userProfilePage";

  @override
  State<UserProfilePage> createState() => _UserProfilePageState();
}

class _UserProfilePageState extends State<UserProfilePage> {
  late UserProfileProvider profileProvider;
  int _selectedTab = 0; // 0 = Professional, 1 = Personal
  bool _requestSent = false;

  bool get isOwnProfile =>
      preferences.uid.isNotEmpty &&
      widget.profileId.toString() == preferences.uid.toString();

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

  @override
  void initState() {
    super.initState();
    profileProvider = Provider.of<UserProfileProvider>(context, listen: false);
    AnalyticsService.logProfileDetailViewed(
      widget.profileId?.toString() ?? '',
      source: 'profile_page',
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      profileProvider.getUserProfile(
        context,
        widget.profileId,
        forceRefresh: true,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvoked: (didPop) {
        if (didPop) return;
        Navigator.pop(context, _requestSent);
      },
      child: Scaffold(
        backgroundColor: Theme.of(context).brightness == Brightness.dark
            ? const Color(0xFF111E28)
            : LColors.background,
        appBar: LAppBar(
          title: 'Profile',
          actions: isOwnProfile
              ? null
              : [
                  Consumer<UserProfileProvider>(
                    builder: (context, provider, _) {
                      if (provider.isLoading || provider.userLogin.id == null) {
                        return const SizedBox.shrink();
                      }
                      return IconButton(
                        icon: Icon(
                          Icons.more_vert_rounded,
                          color: Theme.of(context).brightness == Brightness.dark
                              ? Colors.white
                              : LColors.textPrimary,
                        ),
                        onPressed: () {
                          _showBlockReportOptions(context, provider.userLogin);
                        },
                      );
                    },
                  ),
                ],
        ),
        body: Consumer<UserProfileProvider>(
          builder: (context, provider, _) {
            if (provider.isLoading) {
              return const Center(
                child: CircularProgressIndicator(color: LColors.teal),
              );
            }
            final user = provider.userLogin;
            final isConnected =
                provider.connectionStatus == 'accepted' || user.canChat == 1;
            final myUser =
                context.watch<ProfileProvider>().userlocalData.userLogin ??
                UserDataModel();

            return SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 10),
                  PremiumProfileHero(user: user, isOwnProfile: isOwnProfile),
                  const SizedBox(height: 12),
                  PremiumStatChips(user: user),
                  const SizedBox(height: 12),

                  // ── Action buttons (hidden for own profile) ──────────────
                  if (!isOwnProfile) ...[
                    PremiumActionButtons(
                      user: user,
                      provider: provider,
                      onConnectTap: () => _showConnectSheet(context, user),
                    ),
                    const SizedBox(height: 14),
                  ],

                  // ── Mutual Context Overlaps ──────────────────────────────
                  if (!isOwnProfile) ...[
                    MutualContextWidget(user: user, myUser: myUser),
                    const SizedBox(height: 14),
                  ],

                  // ── Animated Tabs Switcher ────────────────────────────────
                  PremiumAnimatedTabs(
                    selectedTab: _selectedTab,
                    onTabChanged: (val) {
                      setState(() {
                        _selectedTab = val;
                      });
                    },
                  ),
                  const SizedBox(height: 16),

                  // ── Tab Content ───────────────────────────────────────────
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 250),
                    child: _selectedTab == 0
                        ? _buildProfessionalTab(context, user, isConnected)
                        : _buildPersonalTab(context, user, isConnected),
                  ),

                  const SizedBox(height: 80),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildProfessionalTab(
    BuildContext context,
    UserDataModel user,
    bool isConnected,
  ) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Column(
      key: const ValueKey(0),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Professional Bio Quote card
        if (_hasRealBio(user.bio)) ...[
          Container(
            padding: const EdgeInsets.all(16),
            width: double.infinity,
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF1E2F3D) : LColors.tealBg,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: isDark ? Colors.white10 : LColors.tealBorder,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Professional Bio",
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: isDark ? Colors.white : LColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  user.bio!,
                  style: TextStyle(
                    color: isDark ? Colors.white70 : Colors.black87,
                    fontSize: 14,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
        ],

        // Modern Info Card
        Container(
          padding: const EdgeInsets.all(16),
          width: double.infinity,
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF1A2733) : Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isDark ? Colors.white10 : LColors.chipBorder,
            ),
            boxShadow: LShadows.subtle,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Professional details",
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  color: isDark ? Colors.white : LColors.textPrimary,
                ),
              ),
              const SizedBox(height: 12),
              ...[
                if ((user.currentRole ?? '').isNotEmpty)
                  _infoRow(
                    context,
                    isDark,
                    Icons.work_outline_rounded,
                    "Current Role",
                    user.currentRole!,
                  ),
                if (user.industry != null && user.industry!.isNotEmpty)
                  _infoRow(
                    context,
                    isDark,
                    Icons.business_outlined,
                    "Industry",
                    user.industry!.join(', '),
                  ),
                if ((user.companyName ?? '').isNotEmpty)
                  _infoRow(
                    context,
                    isDark,
                    Icons.domain_outlined,
                    "Company Name",
                    user.companyName!,
                  ),
                if ((user.companyType ?? '').isNotEmpty)
                  _infoRow(
                    context,
                    isDark,
                    Icons.storefront_outlined,
                    "Company Type",
                    user.companyType!,
                  ),
                if ((user.experienceYears ?? '').isNotEmpty)
                  _infoRow(
                    context,
                    isDark,
                    Icons.timeline_outlined,
                    "Experience",
                    "${user.experienceYears} Years",
                  ),
              ].fold<List<Widget>>([], (list, widget) {
                if (list.isNotEmpty) {
                  list.add(
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 4),
                      child: LDivider(),
                    ),
                  );
                }
                list.add(widget);
                return list;
              }),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // Skills & Looking for (Blurred/Gated for unconnected users, full for connected/own)
        if (!isConnected && !isOwnProfile)
          LockedPreviewCard(
            user: user,
            onConnectTap: () => _showConnectSheet(context, user),
          )
        else ...[
          // Skills Chip List Widget
          Container(
            padding: const EdgeInsets.all(16),
            width: double.infinity,
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF1A2733) : Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: isDark ? Colors.white10 : LColors.chipBorder,
              ),
              boxShadow: LShadows.subtle,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Skills & Expertise",
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: isDark ? Colors.white : LColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 12),
                SkillsWrapWidget(skills: user.skills ?? []),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // Looking For Chips Widget
          Container(
            padding: const EdgeInsets.all(16),
            width: double.infinity,
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF1A2733) : Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: isDark ? Colors.white10 : LColors.chipBorder,
              ),
              boxShadow: LShadows.subtle,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Looking For",
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: isDark ? Colors.white : LColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: (user.lookingFor ?? []).map((goal) {
                    String emoji = "🤝";
                    if (goal.toLowerCase().contains("founder")) emoji = "🚀";
                    if (goal.toLowerCase().contains("collab")) emoji = "💼";
                    if (goal.toLowerCase().contains("invest")) emoji = "💰";

                    return Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: isDark
                            ? const Color(0xFF1E2F3D)
                            : const Color(0xFFF3F7F9),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: isDark ? Colors.white10 : LColors.chipBorder,
                          width: 1,
                        ),
                      ),
                      child: Text(
                        "$emoji $goal",
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: isDark
                              ? Colors.white.withOpacity(0.9)
                              : LColors.textPrimary,
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
        ],

        if (isOwnProfile) ...[
          const SizedBox(height: 14),
          ProfileActivity(userLogin: user),
        ],
      ],
    );
  }

  bool _hasPersonalTabContent(UserDataModel user) {
    final hasBio = _hasRealBio(user.personalBio);
    final hasLanguages = user.language != null && user.language!.isNotEmpty;
    final hasInterests = user.interest != null && user.interest!.isNotEmpty;
    final hasSocials =
        user.linkedinUrl?.isNotEmpty == true ||
        user.instagramUrl?.isNotEmpty == true ||
        user.facebookUrl?.isNotEmpty == true;
    return hasBio || hasLanguages || hasInterests || hasSocials;
  }

  Widget _buildPersonalTab(
    BuildContext context,
    UserDataModel user,
    bool isConnected,
  ) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // Gated details check
    if (!isConnected && !isOwnProfile) {
      return Column(
        key: const ValueKey(1),
        children: [
          LockedPreviewCard(
            user: user,
            onConnectTap: () => _showConnectSheet(context, user),
          ),
        ],
      );
    }

    if (!_hasPersonalTabContent(user)) {
      return Padding(
        padding: const EdgeInsets.only(top: 10),
        child: _buildEmptyPlaceholder(
          isDark,
          'No Additional Details',
          '${user.name ?? "This user"} hasn\'t added a personal bio, interests, or languages to their profile yet.',
          Icons.explore_outlined,
        ),
      );
    }

    final hasPersonalDetails =
        (user.language != null && user.language!.isNotEmpty) ||
        (user.interest != null && user.interest!.isNotEmpty);

    return Column(
      key: const ValueKey(1),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Personal Bio Quote card
        if (_hasRealBio(user.personalBio)) ...[
          Container(
            padding: const EdgeInsets.all(16),
            width: double.infinity,
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF1E2F3D) : LColors.tealBg,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: isDark ? Colors.white10 : LColors.tealBorder,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Personal Bio",
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: isDark ? Colors.white : LColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  user.personalBio!,
                  style: TextStyle(
                    color: isDark ? Colors.white70 : Colors.black87,
                    fontSize: 14,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
        ],

        // Languages, Interests, Social Personality
        if (hasPersonalDetails) ...[
          Container(
            padding: const EdgeInsets.all(16),
            width: double.infinity,
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF1A2733) : Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: isDark ? Colors.white10 : LColors.chipBorder,
              ),
              boxShadow: LShadows.subtle,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Personal details",
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: isDark ? Colors.white : LColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 12),
                ...[
                  // Languages
                  if (user.language != null && user.language!.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            "Languages",
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: Colors.grey,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Wrap(
                            spacing: 6,
                            runSpacing: 6,
                            children: user.language!
                                .map(
                                  (lang) => Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: isDark
                                          ? Colors.white10
                                          : const Color(0xFFF3F5F7),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Text(
                                      lang,
                                      style: const TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                )
                                .toList(),
                          ),
                        ],
                      ),
                    ),
                  // Interests
                  if (user.interest != null && user.interest!.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            "Interests",
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: Colors.grey,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Wrap(
                            spacing: 6,
                            runSpacing: 6,
                            children: user.interest!
                                .map(
                                  (interest) => Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: isDark
                                          ? Colors.white10
                                          : const Color(0xFFF3F5F7),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Text(
                                      interest,
                                      style: const TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                )
                                .toList(),
                          ),
                        ],
                      ),
                    ),
                ].fold<List<Widget>>([], (list, widget) {
                  if (list.isNotEmpty) {
                    list.add(
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 4),
                        child: LDivider(),
                      ),
                    );
                  }
                  list.add(widget);
                  return list;
                }),
              ],
            ),
          ),
          const SizedBox(height: 14),
        ],

        // Social Links Card
        if (user.linkedinUrl?.isNotEmpty == true ||
            user.instagramUrl?.isNotEmpty == true ||
            user.facebookUrl?.isNotEmpty == true) ...[
          Container(
            padding: const EdgeInsets.all(16),
            width: double.infinity,
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF1A2733) : Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: isDark ? Colors.white10 : LColors.chipBorder,
              ),
              boxShadow: LShadows.subtle,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Social Links",
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: isDark ? Colors.white : LColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 12),
                PremiumSocialButtons(user: user),
              ],
            ),
          ),
          const SizedBox(height: 14),
        ],
      ],
    );
  }

  Widget _infoRow(
    BuildContext ctx,
    bool isDark,
    IconData icon,
    String label,
    String value,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 16, color: LColors.teal),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 11,
                    color: isDark
                        ? LColors.textSecondaryDk
                        : LColors.textSecondary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: isDark ? Colors.white : LColors.textPrimary,
                  ),
                ),
              ],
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
        ? Colors.white.withOpacity(0.06)
        : const Color(0xFFE2E8F0);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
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
              color: LColors.teal.withOpacity(0.1),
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

  void _showBlockReportOptions(BuildContext context, UserDataModel user) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              MainButton(
                title: "Report User",
                bgColor: LColors.tealBg,
                titleColor: Colors.red,
                iconpath: "assets/icons/security.svg",
                mainAxisAlignment: MainAxisAlignment.start,
                onTap: () {
                  Navigator.pop(sheetContext);
                  _showReportDialog(context, user.id.toString());
                },
              ),
              const SizBoxH(size: 0.01),
              MainButton(
                title: "Block User",
                bgColor: LColors.tealBg,
                titleColor: Colors.red,
                iconpath: "assets/icons/bin.svg",
                mainAxisAlignment: MainAxisAlignment.start,
                onTap: () async {
                  Navigator.pop(sheetContext);
                  final confirm = await showDialog<bool>(
                    context: context,
                    builder: (ctx) => AlertDialog(
                      title: const Text("Block User"),
                      content: Text("Are you sure you want to block ${user.name}? You will no longer be able to message each other."),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(ctx, false),
                          child: const Text("Cancel"),
                        ),
                        TextButton(
                          onPressed: () => Navigator.pop(ctx, true),
                          child: const Text("Block", style: TextStyle(color: Colors.red)),
                        ),
                      ],
                    ),
                  );
                  if (confirm == true) {
                    final detailProvider = Provider.of<DetailProvider>(context, listen: false);
                    await detailProvider.profileblockApi(
                      context: context,
                      profileblock: user.id.toString(),
                    );
                    if (context.mounted) {
                      Navigator.pop(context);
                    }
                  }
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showReportDialog(BuildContext context, String targetUserId) {
    final TextEditingController reasonController = TextEditingController();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: isDark ? const Color(0xFF1E2F3D) : Colors.white,
        title: Text(
          "Report User",
          style: TextStyle(
            color: isDark ? Colors.white : LColors.textPrimary,
            fontWeight: FontWeight.bold,
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Please enter the reason for reporting this user:",
              style: TextStyle(
                fontSize: 13,
                color: isDark ? LColors.textSecondaryDk : LColors.textSecondary,
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: reasonController,
              maxLines: 3,
              style: TextStyle(
                color: isDark ? Colors.white : LColors.textPrimary,
                fontSize: 14,
              ),
              decoration: InputDecoration(
                hintText: "Enter details here...",
                hintStyle: TextStyle(
                  color: isDark ? Colors.white54 : Colors.grey,
                  fontSize: 13,
                ),
                contentPadding: const EdgeInsets.all(12),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide(
                    color: isDark ? Colors.white24 : Colors.grey.shade300,
                  ),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide(
                    color: isDark ? Colors.white12 : Colors.grey.shade300,
                  ),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: const BorderSide(
                    color: LColors.teal,
                  ),
                ),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            onPressed: () async {
              final comment = reasonController.text.trim();
              if (comment.isEmpty) {
                SnackbarHelper.showError(context, "Please enter a reason");
                return;
              }
              Navigator.pop(ctx);
              
              // Call the report API
              final detailProvider = Provider.of<DetailProvider>(context, listen: false);
              await detailProvider.profilereportApi(
                context: context,
                reportid: targetUserId,
                comment: comment,
              );
            },
            child: const Text("Submit", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _showConnectSheet(BuildContext context, UserDataModel user) {
    showConnectionRequestBottomSheet(
      context: context,
      userId: user.id.toString(),
      userName: user.name ?? '',
      userProfilePic: user.profilePic,
      userRole: user.currentRole,
      onResult: (success) {
        if (success) {
          profileProvider.markRequestSent();
          _requestSent = true;
        }
      },
    );
  }
}
