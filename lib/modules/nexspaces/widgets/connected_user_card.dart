import 'dart:math' as math;
import 'package:flutter_glide/flutter_glide.dart';
import 'package:nexspace/core/app_design_system.dart';
import 'package:nexspace/data/models/browse_users_model.dart';
import 'package:nexspace/language/localization/app_localization.dart';
import 'package:nexspace/main.dart';
import 'package:nexspace/presentation/screens/BottomNavBar/match/matchprovider.dart';
import 'package:flutter/material.dart';
import 'package:nexspace/modules/profile/screens/user_profile_page.dart';
import 'package:nexspace/presentation/firebase/chat_page.dart';
import 'package:provider/provider.dart';
import 'package:nexspace/presentation/screens/BottomNavBar/homeProvider/homeprovier.dart';
import 'package:nexspace/modules/nexspaces/cubit/match_cubit.dart';
import 'package:nexspace/presentation/widgets/connect_bottom_sheet.dart';
import 'package:nexspace/core/network/dio_client.dart';
import 'package:nexspace/core/config.dart';
import 'package:nexspace/presentation/widgets/snackbar_helper.dart';

class BrowseUserWidget extends StatelessWidget {
  final List<BrowseUser> userList;
  final MatchProvider matchProvider;
  final String searchQuery;
  final VoidCallback? onClearSearch;
  const BrowseUserWidget({
    super.key,
    required this.userList,
    required this.matchProvider,
    this.searchQuery = '',
    this.onClearSearch,
  });

  @override
  Widget build(BuildContext context) {
    final myId = int.tryParse(preferences.uid);
    var filtered = userList.where((u) => u.profileId != myId).toList();
    final bool hasNoConnections = filtered.isEmpty;

    if (searchQuery.isNotEmpty) {
      final query = searchQuery.trim().toLowerCase();
      filtered = filtered.where((u) {
        final name = (u.name ?? '').toLowerCase();
        final role = (u.currentRole ?? '').toLowerCase();
        final company = (u.companyName ?? '').toLowerCase();
        final industry = (u.industry ?? []).join(' ').toLowerCase();
        return name.contains(query) ||
            role.contains(query) ||
            company.contains(query) ||
            industry.contains(query);
      }).toList();
    }

    return Expanded(
      child: RefreshIndicator(
        onRefresh: () async {
          final cubit = context.read<MatchCubit>();
          final result = await cubit.getConnectedUsers(
            context,
            filters: cubit.getActiveFilters(),
            forceRefresh: true,
          );
          cubit.completeState(result);
        },
        color: LColors.teal,
        child: filtered.isEmpty
            ? SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                child: Container(
                  height: MediaQuery.of(context).size.height - 240,
                  alignment: Alignment.center,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 32),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (hasNoConnections) ...[
                          const _NetworkingIllustration(),
                          const SizedBox(height: 28),
                          Text(
                            AppLocalizations.of(
                                  context,
                                )?.translate("No connections yet") ??
                                "No connections yet",
                            style: Theme.of(context).textTheme.headlineSmall,
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 10),
                          Text(
                            AppLocalizations.of(context)?.translate(
                                  "Connect with professionals to see your network here",
                                ) ??
                                "Connect with professionals to see your network here",
                            style: Theme.of(context).textTheme.bodyMedium
                                ?.copyWith(color: LColors.textSecondary),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 24),
                          GestureDetector(
                            onTap: () {
                              Provider.of<HomeProvider>(
                                context,
                                listen: false,
                              ).setSelectPage(0);
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 28,
                                vertical: 12,
                              ),
                              decoration: BoxDecoration(
                                color: LColors.teal,
                                borderRadius: BorderRadius.circular(50),
                              ),
                              child: Text(
                                AppLocalizations.of(
                                      context,
                                    )?.translate("Start Exploring") ??
                                    "Start Exploring",
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                        ] else ...[
                          const Icon(
                            Icons.search_off_rounded,
                            size: 48,
                            color: LColors.teal,
                          ),
                          const SizedBox(height: 28),
                          Text(
                            AppLocalizations.of(
                                  context,
                                )?.translate("No connections match search") ??
                                "No connections match search",
                            style: Theme.of(context).textTheme.headlineSmall,
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 10),
                          Text(
                            AppLocalizations.of(context)?.translate(
                                  "Try checking your spelling or adjusting your keywords",
                                ) ??
                                "Try checking your spelling or adjusting your keywords",
                            style: Theme.of(context).textTheme.bodyMedium
                                ?.copyWith(color: LColors.textSecondary),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 24),
                          if (onClearSearch != null)
                            GestureDetector(
                              onTap: onClearSearch,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 28,
                                  vertical: 12,
                                ),
                                decoration: BoxDecoration(
                                  color: LColors.teal,
                                  borderRadius: BorderRadius.circular(50),
                                ),
                                child: Text(
                                  AppLocalizations.of(
                                        context,
                                      )?.translate("Clear Search") ??
                                      "Clear Search",
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ],
                    ),
                  ),
                ),
              )
            : ListView.separated(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                itemCount: filtered.length,
                separatorBuilder: (_, __) => const SizedBox(height: 14),
                itemBuilder: (context, index) =>
                    _nexspaceCard(context, filtered[index]),
              ),
      ),
    );
  }

  Widget _emptyState(BuildContext context) => Expanded(
    child: Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const _NetworkingIllustration(),
            const SizedBox(height: 28),
            Text(
              AppLocalizations.of(context)?.translate("No connections yet") ??
                  "No connections yet",
              style: Theme.of(context).textTheme.headlineSmall,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 10),
            Text(
              AppLocalizations.of(context)?.translate(
                    "Connect with professionals to see your network here",
                  ) ??
                  "Connect with professionals to see your network here",
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: LColors.textSecondary),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            GestureDetector(
              onTap: () {
                Provider.of<HomeProvider>(
                  context,
                  listen: false,
                ).setSelectPage(0);
              },
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 28,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: LColors.teal,
                  borderRadius: BorderRadius.circular(50),
                ),
                child: Text(
                  AppLocalizations.of(context)?.translate("Start Exploring") ??
                      "Start Exploring",
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );

  String _initials(String? name) {
    if (name == null || name.trim().isEmpty) return '?';
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.length == 1) return parts[0][0].toUpperCase();
    return (parts[0][0] + parts[1][0]).toUpperCase();
  }

  Future<bool> _cancelConnectionRequest(BuildContext context, String profileId) async {
    try {
      final api = DioClient();
      final response = await api.post(
        "${Config.baseUrlApi}/connection/remove",
        data: {
          "uid": preferences.uid,
          "profile_id": profileId,
        },
      );
      if (response.statusCode == 200 && response.data["Result"] == true) {
        if (context.mounted) {
          SnackbarHelper.showSuccess(context, response.data["ResponseMsg"] ?? "Request withdrawn successfully");
        }
        return true;
      } else {
        if (context.mounted) {
          SnackbarHelper.showError(context, response.data["ResponseMsg"] ?? "Failed to withdraw request");
        }
        return false;
      }
    } catch (e) {
      if (context.mounted) {
        SnackbarHelper.showError(context, "Error: $e");
      }
      return false;
    }
  }

  Widget _nexspaceCard(BuildContext context, BrowseUser data) {
    final hasPhoto = data.profilePic != null && data.profilePic!.isNotEmpty;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bodyBg = isDark ? const Color(0xFF1A2733) : Colors.white;
    final textColor = isDark ? Colors.white : const Color(0xFF0D1B26);
    final subtitleColor = isDark
        ? const Color(0xFF9DB8C9)
        : const Color(0xFF4A6074);
    final chipBg = isDark ? const Color(0xFF243040) : const Color(0xFFF2F5F8);
    final chipBorder = isDark
        ? Colors.white.withOpacity(0.10)
        : const Color(0xFFDDE6ED);

    // Online status stable hash
    final isOnline = data.onlineStatus == 1;

    // Combined details (Company and Industry)
    final companyText = data.companyName ?? '';
    final industryText = (data.industry != null && data.industry!.isNotEmpty)
        ? data.industry!.join(', ')
        : '';
    final combinedDetails = [
      companyText.isNotEmpty ? companyText : null,
      industryText.isNotEmpty ? industryText : null,
    ].whereType<String>().join(' · ');

    // Distance
    final distanceText = data.distanceKm != null && data.distanceKm! > 0
        ? '${data.distanceKm!.toStringAsFixed(1)} km'
        : null;

    return InteractiveScale(
      onTap: () {
        Navigator.pushNamed(
          context,
          UserProfilePage.profilePageRoute,
          arguments: {"profileId": data.profileId},
        );
      },
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: bodyBg,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isDark
                ? Colors.white.withOpacity(0.06)
                : const Color(0xFFEFF4FF),
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(isDark ? 0.2 : 0.04),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header Section: Avatar + Details
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Circular Profile Avatar with status indicator
                Stack(
                  children: [
                    Container(
                      width: 54,
                      height: 54,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: const Color(0xFFB0CDE8),
                        border: Border.all(
                          color: isDark
                              ? Colors.white24
                              : Colors.black.withOpacity(0.05),
                          width: 1.5,
                        ),
                      ),
                      child: ClipOval(
                        child: hasPhoto
                            ? GlideImage(
                                data.profilePic!,
                                fit: BoxFit.cover,
                                placeholder: const SizedBox.shrink(),
                                shimmerBaseColor: const Color(0xFFB0CDE8),
                                shimmerHighlightColor: const Color(0xFFD6E9F5),
                                errorWidget: Center(
                                  child: Text(
                                    _initials(data.name),
                                    style: const TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.w800,
                                      color: LColors.teal,
                                    ),
                                  ),
                                ),
                              )
                            : Center(
                                child: Text(
                                  _initials(data.name),
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w800,
                                    color: LColors.teal,
                                  ),
                                ),
                              ),
                      ),
                    ),
                    Positioned(
                      bottom: 1,
                      right: 1,
                      child: Container(
                        width: 11,
                        height: 11,
                        decoration: BoxDecoration(
                          color: isOnline
                              ? const Color(0xFF4CAF50)
                              : const Color(0xFF9E9E9E),
                          shape: BoxShape.circle,
                          border: Border.all(color: bodyBg, width: 1.8),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(width: 12),
                // Text details
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              data.name ?? '',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                color: textColor,
                                fontFamily: 'Satoshi-Bold',
                              ),
                            ),
                          ),
                          // if (data.isPremium == 1) ...[
                          //   const SizedBox(width: 4),
                          //   const Text('👑', style: TextStyle(fontSize: 14)),
                          // ],
                          const SizedBox(width: 8),
                          _connectionBadge(data.connectionStatus ?? '', isDark),
                        ],
                      ),
                      const SizedBox(height: 3),
                      if (data.currentRole != null &&
                          data.currentRole!.isNotEmpty)
                        Text(
                          data.currentRole!,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: subtitleColor,
                          ),
                        ),
                      const SizedBox(height: 2),
                      if (combinedDetails.isNotEmpty)
                        Text(
                          combinedDetails,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 12,
                            color: subtitleColor.withOpacity(0.85),
                          ),
                        ),
                      const SizedBox(height: 4),
                      if (distanceText != null)
                        Row(
                          children: [
                            const Text('📍 ', style: TextStyle(fontSize: 11)),
                            Text(
                              '$distanceText away',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w500,
                                color: subtitleColor.withOpacity(0.8),
                              ),
                            ),
                          ],
                        ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            // Interest + skill tags
            if (data.industry != null && data.industry!.isNotEmpty) ...[
              Wrap(
                spacing: 7,
                runSpacing: 7,
                children: _buildTags(data, isDark, chipBg, chipBorder),
              ),
              const SizedBox(height: 12),
            ],
            // Action buttons row
            // Action buttons row
            Builder(
              builder: (context) {
                final status = data.connectionStatus ?? '';
                final Widget secondButton;
                if (status == 'accepted' || data.canChat == 1) {
                  secondButton = Expanded(
                    child: InteractiveScale(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => ChattingPage(
                              proPic: data.profilePic ?? "",
                              otherUserId: data.profileId?.toString() ?? "",
                              resiverUseremail: data.name ?? "",
                              receiverName: data.name ?? 'Unknown User',
                            ),
                          ),
                        );
                      },
                      child: Container(
                        height: 34,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: LColors.teal,
                          borderRadius: BorderRadius.circular(50),
                          boxShadow: [
                            BoxShadow(
                              color: LColors.teal.withOpacity(0.2),
                              blurRadius: 6,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(
                              Icons.chat_bubble_outline_rounded,
                              size: 14,
                              color: Colors.white,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              AppLocalizations.of(
                                    context,
                                  )?.translate("Message") ??
                                  'Message',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                } else if (status == 'pending' || status == 'pending_sent') {
                  secondButton = Expanded(
                    child: InteractiveScale(
                      onTap: () {
                        showDialog(
                          context: context,
                          builder: (dialogContext) => AlertDialog(
                            title: const Text("Withdraw Request"),
                            content: const Text("Are you sure you want to withdraw this connection request?"),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(dialogContext),
                                child: const Text("Cancel"),
                              ),
                              TextButton(
                                onPressed: () async {
                                  Navigator.pop(dialogContext);
                                  final success = await _cancelConnectionRequest(
                                    context,
                                    data.profileId.toString(),
                                  );
                                  if (success && context.mounted) {
                                    context.read<MatchCubit>().getConnectedUsers(
                                      context,
                                      filters: {},
                                      forceRefresh: true,
                                    );
                                  }
                                },
                                child: const Text(
                                  "Withdraw",
                                  style: TextStyle(color: Colors.red),
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                      child: Container(
                        height: 34,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: isDark
                              ? const Color(0xFF233240)
                              : const Color(0xFFF3F5F7),
                          borderRadius: BorderRadius.circular(50),
                          border: Border.all(
                            color: isDark ? Colors.white12 : LColors.chipBorder,
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.hourglass_bottom_rounded,
                              size: 14,
                              color: isDark
                                  ? Colors.white60
                                  : LColors.textSecondary,
                            ),
                            const SizedBox(width: 6),
                            const Text(
                              "Request Sent",
                              style: TextStyle(
                                color: LColors.textSecondary,
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                } else if (status == 'received' ||
                    status == 'pending_received') {
                  secondButton = Expanded(
                    child: InteractiveScale(
                      onTap: () {
                        showConnectionRequestBottomSheet(
                          context: context,
                          userId: data.profileId.toString(),
                          userName: data.name ?? '',
                          userProfilePic: data.profilePic,
                          userRole: data.currentRole,
                          onResult: (success) {
                            if (success) {
                              final cubit = context.read<MatchCubit>();
                              cubit
                                  .getConnectedUsers(
                                    context,
                                    filters: cubit.getActiveFilters(),
                                    forceRefresh: true,
                                  )
                                  .then((result) {
                                    cubit.completeState(result);
                                  });
                            }
                          },
                        );
                      },
                      child: Container(
                        height: 34,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: LColors.teal,
                          borderRadius: BorderRadius.circular(50),
                          boxShadow: [
                            BoxShadow(
                              color: LColors.teal.withOpacity(0.2),
                              blurRadius: 6,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(
                              Icons.check_circle_outline_rounded,
                              size: 14,
                              color: Colors.white,
                            ),
                            const SizedBox(width: 6),
                            const Text(
                              'Review Request',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                } else {
                  secondButton = Expanded(
                    child: InteractiveScale(
                      onTap: () {
                        showConnectionRequestBottomSheet(
                          context: context,
                          userId: data.profileId.toString(),
                          userName: data.name ?? '',
                          userProfilePic: data.profilePic,
                          userRole: data.currentRole,
                          onResult: (success) {
                            if (success) {
                              final cubit = context.read<MatchCubit>();
                              cubit
                                  .getConnectedUsers(
                                    context,
                                    filters: cubit.getActiveFilters(),
                                    forceRefresh: true,
                                  )
                                  .then((result) {
                                    cubit.completeState(result);
                                  });
                            }
                          },
                        );
                      },
                      child: Container(
                        height: 34,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: LColors.teal,
                          borderRadius: BorderRadius.circular(50),
                          boxShadow: [
                            BoxShadow(
                              color: LColors.teal.withOpacity(0.2),
                              blurRadius: 6,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(
                              Icons.person_add_alt_1_rounded,
                              size: 14,
                              color: Colors.white,
                            ),
                            const SizedBox(width: 6),
                            const Text(
                              'Connect',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }

                return Row(
                  children: [
                    Expanded(
                      child: InteractiveScale(
                        onTap: () {
                          Navigator.pushNamed(
                            context,
                            UserProfilePage.profilePageRoute,
                            arguments: {"profileId": data.profileId},
                          );
                        },
                        child: Container(
                          height: 34,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: Colors.transparent,
                            borderRadius: BorderRadius.circular(50),
                            border: Border.all(
                              color: LColors.teal.withOpacity(0.3),
                              width: 1.5,
                            ),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(
                                Icons.person_outline_rounded,
                                size: 14,
                                color: LColors.teal,
                              ),
                              const SizedBox(width: 6),
                              const Text(
                                'View Profile',
                                style: TextStyle(
                                  color: LColors.teal,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    secondButton,
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _buildTags(
    BrowseUser data,
    bool isDark,
    Color chipBg,
    Color chipBorder,
  ) {
    final tags = <Widget>[];
    final interests = (data.industry ?? []).where((t) => t.isNotEmpty).toList();

    // Display up to 2 industry/skill tags
    final maxToShow = 2;
    final displayInterests = interests.take(maxToShow).toList();

    for (final t in displayInterests) {
      tags.add(_tagChip(t, outlined: true, isDark: isDark));
    }

    // If there are more tags, show a "+X" chip
    if (interests.length > maxToShow) {
      final remaining = interests.length - maxToShow;
      tags.add(
        _tagChip(
          '+$remaining',
          outlined: false,
          isDark: isDark,
          isCounter: true,
        ),
      );
    }

    return tags;
  }

  Widget _tagChip(
    String label, {
    required bool outlined,
    required bool isDark,
    bool isCounter = false,
  }) {
    final borderCol = isCounter
        ? Colors.transparent
        : (isDark
              ? const Color(0xFF0D6B8C).withOpacity(0.4)
              : const Color(0xFF05678D).withOpacity(0.3));
    final bgCol = isCounter
        ? (isDark ? const Color(0xFF1E2D3D) : const Color(0xFFEFF4FF))
        : Colors.transparent;
    final textCol = isCounter
        ? const Color(0xFF004D65)
        : (isDark ? const Color(0xFF00B4D8) : const Color(0xFF05678D));

    if (outlined || isCounter) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: bgCol,
          borderRadius: BorderRadius.circular(50),
          border: Border.all(color: borderCol, width: 1.2),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 11,
            color: textCol,
            fontWeight: FontWeight.w700,
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF243040) : const Color(0xFFF2F5F8),
        borderRadius: BorderRadius.circular(50),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11,
          color: isDark ? Colors.white70 : const Color(0xFF4A6074),
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _connectionBadge(String status, bool isDark) {
    final cleanStatus = status.trim().toLowerCase();
    if (cleanStatus.isEmpty ||
        cleanStatus == 'none' ||
        cleanStatus == 'rejected') {
      return const SizedBox.shrink();
    }
    final isPending = cleanStatus == 'pending';
    final bg = isPending
        ? (isDark ? const Color(0xFF3B2F1F) : const Color(0xFFFFF4E5))
        : (isDark ? const Color(0xFF1F3B2B) : const Color(0xFFE8F5E9));
    final textCol = isPending
        ? const Color(0xFFFF9800)
        : const Color(0xFF4CAF50);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        isPending ? 'Pending' : 'Connected',
        style: TextStyle(
          color: textCol,
          fontSize: 10,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _NetworkingIllustration extends StatefulWidget {
  const _NetworkingIllustration();
  @override
  State<_NetworkingIllustration> createState() =>
      _NetworkingIllustrationState();
}

class _NetworkingIllustrationState extends State<_NetworkingIllustration>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _pulse;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);
    _pulse = Tween<double>(
      begin: 0.92,
      end: 1.08,
    ).animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const satellites = [
      {'angle': -0.8, 'emoji': '💼'},
      {'angle': 0.8, 'emoji': '🚀'},
      {'angle': -2.4, 'emoji': '🤝'},
      {'angle': 2.4, 'emoji': '📊'},
    ];
    return ScaleTransition(
      scale: _pulse,
      child: SizedBox(
        height: 180,
        width: 180,
        child: Stack(
          alignment: Alignment.center,
          children: [
            // Outer ring
            Container(
              width: 180,
              height: 180,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: LColors.teal.withOpacity(0.06),
              ),
            ),
            // Inner ring
            Container(
              width: 130,
              height: 130,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: LColors.teal.withOpacity(0.10),
              ),
            ),
            // Centre
            Container(
              width: 84,
              height: 84,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: LColors.teal.withOpacity(0.15),
              ),
              child: Icon(Icons.people_rounded, size: 44, color: LColors.teal),
            ),
            // Satellite icons at equal angles
            for (final s in satellites)
              Positioned(
                left: 90 + 78 * math.cos(s['angle'] as double) - 18,
                top: 90 + 78 * math.sin(s['angle'] as double) - 18,
                child: Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black12,
                        blurRadius: 6,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Center(
                    child: Text(
                      s['emoji'] as String,
                      style: const TextStyle(fontSize: 18),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Touch scale animation wrapper for adding premium feedback on taps.
class InteractiveScale extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;
  const InteractiveScale({super.key, required this.child, this.onTap});

  @override
  State<InteractiveScale> createState() => _InteractiveScaleState();
}

class _InteractiveScaleState extends State<InteractiveScale>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 100),
      lowerBound: 0.96,
      upperBound: 1.0,
      value: 1.0,
    );
    _scaleAnimation = Tween<double>(begin: 0.96, end: 1.0).animate(_controller);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => _controller.reverse(),
      onTapUp: (_) {
        _controller.forward();
        if (widget.onTap != null) widget.onTap!();
      },
      onTapCancel: () => _controller.forward(),
      child: ScaleTransition(scale: _scaleAnimation, child: widget.child),
    );
  }
}
