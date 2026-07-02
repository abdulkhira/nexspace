import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:nexspace/core/analytics/analytics_service.dart';
import 'package:nexspace/modules/profile/screens/user_profile_page.dart';
import 'package:nexspace/presentation/screens/other/search/search_provider.dart';
import 'package:nexspace/presentation/widgets/custom_image.dart';
import 'package:provider/provider.dart';
import 'package:nexspace/core/app_design_system.dart';
import '../../../../language/localization/app_localization.dart';

class SearchScreen extends StatefulWidget {
  static const String searchScreenRoute = "/searchScreen";

  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    // Auto-focus the search field when screen opens
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<SearchProvider>().loadRecentSearchResults();
      _searchFocusNode.requestFocus();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      resizeToAvoidBottomInset: true,
      appBar: AppBar(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        elevation: 0,
        automaticallyImplyLeading: false,
        leading: InkWell(
          onTap: () {
            context.read<SearchProvider>().clearResults();
            Navigator.pop(context);
          },
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: Icon(Icons.arrow_back_ios_new, size: 22, color: LColors.tealDark),
          ),
        ),
        title: Container(
          height: 44,
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: LColors.tealBg, width: 1),
          ),
          child: TextField(
            controller: _searchController,
            focusNode: _searchFocusNode,
            textInputAction: TextInputAction.search,
            decoration: InputDecoration(
              hintText: AppLocalizations.of(context)?.translate("Search by name, skill or industry") ??
                  "Search by name, skill or industry",
              hintStyle: Theme.of(context).textTheme.bodyMedium?.copyWith(color: LColors.textSecondary),
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              suffixIconConstraints: const BoxConstraints(maxHeight: 32, maxWidth: 40),
              suffixIcon: _searchController.text.isNotEmpty
                  ? IconButton(
                      icon: Icon(Icons.close, size: 18, color: LColors.textSecondary),
                      onPressed: () {
                        _searchController.clear();
                        context.read<SearchProvider>().clearResults();
                      },
                      padding: EdgeInsets.zero,
                    )
                  : Padding(
                      padding: const EdgeInsets.only(right: 12),
                      child: SvgPicture.asset(
                        "assets/icons/Search.svg",
                        height: 20,
                        width: 20,
                        colorFilter: ColorFilter.mode(LColors.textSecondary, BlendMode.srcIn),
                      ),
                    ),
            ),
            onChanged: (value) {
              setState(() {}); // rebuild for clear button
              context.read<SearchProvider>().searchUsers(value);
              if (value.length >= 2) {
                AnalyticsService.logSearchPerformed(value);
              }
            },
          ),
        ),
      ),
      body: Consumer<SearchProvider>(
        builder: (context, provider, _) {
          final query = _searchController.text.trim();

          // ── Loading ──────────────────────────────────────────────────────
          if (provider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          // ── Empty query → show recents ────────────────────────────────
          if (query.isEmpty) {
            if (provider.recentSearchResults.isEmpty) {
              return _buildEmptyHint(context);
            }
            return _buildRecentList(context, provider);
          }

          // ── Query typed but no results ────────────────────────────────
          if (provider.searchResults.isEmpty) {
            return _buildNoResults(context, query);
          }

          // ── Search results ─────────────────────────────────────────────
          return _buildResultList(context, provider.searchResults, isRecent: false);
        },
      ),
    );
  }

  Widget _buildEmptyHint(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.search, size: 60, color: LColors.tealBg),
          const SizedBox(height: 12),
          Text(
            "Search for people by name,\nskill or industry",
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: LColors.textSecondary),
          ),
        ],
      ),
    );
  }

  Widget _buildNoResults(BuildContext context, String query) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.person_search, size: 60, color: LColors.tealBg),
          const SizedBox(height: 12),
          Text(
            "No profiles found for\n\"$query\"",
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: LColors.textSecondary),
          ),
          const SizedBox(height: 8),
          Text(
            "Try a different name, role or industry",
            style: Theme.of(context).textTheme.bodySmall?.copyWith(color: LColors.textSecondary),
          ),
        ],
      ),
    );
  }

  Widget _buildRecentList(BuildContext context, SearchProvider provider) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                AppLocalizations.of(context)?.translate("Recent") ?? "Recent",
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: Theme.of(context).indicatorColor,
                    ),
              ),
              InkWell(
                onTap: () => provider.clearRecentSearchResults(),
                child: Text(
                  AppLocalizations.of(context)?.translate("Clear All") ?? "Clear All",
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(color: LColors.textSecondary),
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: _buildResultList(context, provider.recentSearchResults, isRecent: true),
        ),
      ],
    );
  }

  Widget _buildResultList(BuildContext context, List<SearchUser> users, {required bool isRecent}) {
    return ListView.separated(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      itemCount: users.length,
      separatorBuilder: (_, __) => Divider(
        height: 1,
        color: LColors.tealBg,
        indent: 60,
      ),
      itemBuilder: (context, index) {
        final user = users[index];
        return InkWell(
          onTap: () {
            _searchFocusNode.unfocus();
            AnalyticsService.logSearchResultTapped(
              user.profileId?.toString() ?? '',
              position: index,
            );
            Navigator.pushNamed(
              context,
              UserProfilePage.profilePageRoute,
              arguments: {"profileId": user.profileId},
            );
          },
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Row(
              children: [
                // Avatar
                CustomRoundedImage(
                  imageUrl: user.profilePic,
                  radius: 24,
                  userName: user.name,
                ),
                const SizedBox(width: 14),
                // Name + role
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        user.name,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                              color: Theme.of(context).indicatorColor,
                            ),
                      ),
                      if (user.currentRole.isNotEmpty || user.industry.isNotEmpty) const SizedBox(height: 2),
                      if (user.currentRole.isNotEmpty || user.industry.isNotEmpty)
                        Text(
                          [user.currentRole, user.industry].where((s) => s.isNotEmpty).join(" · "),
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: LColors.textSecondary,
                              ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                    ],
                  ),
                ),
                if (isRecent)
                  Icon(Icons.history, size: 16, color: LColors.tealBg)
                else if (user.distanceKm > 0)
                  Text(
                    "${user.distanceKm.toStringAsFixed(1)} km",
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(color: LColors.textSecondary),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}
