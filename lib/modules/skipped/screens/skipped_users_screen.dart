import 'package:flutter/material.dart';
import 'package:nexspace/core/app_design_system.dart';
import 'package:nexspace/core/config.dart';
import 'package:nexspace/main.dart';
import 'package:nexspace/modules/skipped/model/skipped_user_model.dart';
import 'package:nexspace/modules/profile/screens/user_profile_page.dart';
import 'package:nexspace/presentation/widgets/custom_image.dart';
import 'package:nexspace/presentation/widgets/snackbar_helper.dart';
import 'package:nexspace/presentation/widgets/connect_bottom_sheet.dart';

class SkippedUsersScreen extends StatefulWidget {
  static const String route = '/skippedUsers';
  const SkippedUsersScreen({super.key});

  @override
  State<SkippedUsersScreen> createState() => _SkippedUsersScreenState();
}

class _SkippedUsersScreenState extends State<SkippedUsersScreen> {
  List<SkippedUser> _users = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final resp = await dioClient.post(
        '${Config.baseUrlApi}${Config.passed}',
        data: {'uid': preferences.uid},
      );
      if (resp.statusCode == 200 && resp.data['Result'] == true) {
        final list = resp.data['PassedList'] as List? ?? [];
        setState(() {
          _users = list.map((e) => SkippedUser.fromJson(e)).toList();
        });
      }
    } catch (e) {
      if (mounted)
        SnackbarHelper.showError(context, 'Failed to load skipped users');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _handleReconnect(SkippedUser user) {
    showConnectionRequestBottomSheet(
      context: context,
      userId: user.profileId,
      userName: user.profileName,
      userProfilePic: user.profilePic,
      userRole: user.currentRole,
      onResult: (success) async {
        if (success) {
          try {
            await dioClient.post(
              '${Config.baseUrlApi}${Config.delUnlike}',
              data: {'uid': preferences.uid, 'profile_id': user.profileId},
            );
            if (mounted) {
              setState(() {
                _users.remove(user);
              });
              SnackbarHelper.showSuccess(context,
                  '${user.profileName} removed from skipped — connection request sent!');
            }
          } catch (e) {
            if (mounted) {
              SnackbarHelper.showError(context, 'Could not complete reconnection. Try again.');
            }
          }
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF111E28) : LColors.background,
      appBar: LAppBar(
        title: 'Skipped Profiles',
        // actions: [
        //   if (_users.isNotEmpty)
        //     Padding(
        //       padding: const EdgeInsets.only(right: 16),
        //       child: Center(
        //         child: Container(
        //           padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        //           decoration: BoxDecoration(
        //             color: LColors.teal.withOpacity(0.12),
        //             borderRadius: BorderRadius.circular(20),
        //           ),
        //           child: Text(
        //             '${_users.length}',
        //             style: TextStyle(
        //               color: LColors.teal,
        //               fontSize: 12,
        //               fontWeight: FontWeight.w700,
        //             ),
        //           ),
        //         ),
        //       ),
        //     ),
        // ],
      ),
      body: RefreshIndicator(
        onRefresh: _load,
        color: LColors.teal,
        child: _loading
            ? const Center(child: CircularProgressIndicator())
            : _users.isEmpty
                ? SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    child: Container(
                      height: MediaQuery.of(context).size.height - 180,
                      alignment: Alignment.center,
                      child: _buildEmpty(isDark),
                    ),
                  )
                : Column(
                    children: [
                      _buildBanner(isDark),
                      Expanded(
                        child: ListView.separated(
                          physics: const AlwaysScrollableScrollPhysics(),
                          padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                          itemCount: _users.length,
                          separatorBuilder: (_, __) =>
                              const SizedBox(height: 10),
                          itemBuilder: (ctx, i) =>
                              _buildCard(_users[i], isDark),
                        ),
                      ),
                    ],
                  ),
      ),
    );
  }

  Widget _buildBanner(bool isDark) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: LColors.teal.withOpacity(0.08),
        borderRadius: BorderRadius.circular(LRadius.md),
        border: Border.all(color: LColors.teal.withOpacity(0.2)),
      ),
      child: Row(
        children: [
          Icon(Icons.info_outline_rounded, size: 16, color: LColors.teal),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'Tap "Reconnect" on any profile to send them a connection request and remove them from skipped.',
              style: TextStyle(
                fontSize: 12,
                color: isDark ? Colors.white60 : LColors.textSecondary,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCard(SkippedUser user, bool isDark) {
    return Container(
      decoration: BoxDecoration(
        color: isDark ? LColors.surfaceDark : LColors.surface,
        borderRadius: BorderRadius.circular(LRadius.lg),
        border: Border.all(
          color: isDark ? Colors.white.withOpacity(0.06) : LColors.chipBorder,
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(LRadius.lg),
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => UserProfilePage(profileId: user.profileId),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              // Avatar
              Container(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: isDark
                        ? Colors.white.withOpacity(0.1)
                        : LColors.chipBorder,
                    width: 2,
                  ),
                ),
                child: ClipOval(
                  child: CustomRoundedImage(
                    imageUrl: user.profilePic,
                    radius: 28,
                    userName: user.profileName,
                  ),
                ),
              ),
              const SizedBox(width: 14),
              // Info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      user.profileName,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: isDark ? Colors.white : LColors.textPrimary,
                      ),
                    ),
                    if (user.currentRole.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        user.currentRole,
                        style: TextStyle(
                          fontSize: 12,
                          color: LColors.teal,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                    if (user.city.isNotEmpty) ...[
                      const SizedBox(height: 3),
                      Row(
                        children: [
                          Icon(Icons.location_on_outlined,
                              size: 12,
                              color:
                                  isDark ? Colors.white38 : LColors.textHint),
                          const SizedBox(width: 3),
                          Text(
                            user.city,
                            style: TextStyle(
                              fontSize: 12,
                              color: isDark
                                  ? Colors.white38
                                  : LColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ],
                    if (user.bio.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        user.bio,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12,
                          color:
                              isDark ? Colors.white38 : LColors.textSecondary,
                          height: 1.4,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 10),
              // Action
              GestureDetector(
                onTap: () => _handleReconnect(user),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: LColors.teal,
                    borderRadius: BorderRadius.circular(LRadius.pill),
                  ),
                  child: const Text(
                    'Reconnect',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }



  Widget _buildEmpty(bool isDark) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: LColors.teal.withOpacity(0.08),
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.swipe_left_outlined,
                  size: 36, color: LColors.teal),
            ),
            const SizedBox(height: 20),
            Text(
              'No Skipped Profiles',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: isDark ? Colors.white : LColors.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Profiles you swipe past will appear here so you can revisit them anytime.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13,
                color: isDark ? Colors.white38 : LColors.textSecondary,
                height: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
