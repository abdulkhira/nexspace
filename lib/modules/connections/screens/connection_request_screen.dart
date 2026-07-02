import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nexspace/presentation/widgets/snackbar_helper.dart';
import 'package:nexspace/modules/connections/cubit/connection_cubit.dart';
import 'package:nexspace/modules/connections/cubit/connection_state_old.dart';
import 'package:nexspace/core/app_design_system.dart';
import 'package:nexspace/language/localization/app_localization.dart';
import 'package:nexspace/modules/profile/screens/user_profile_page.dart';
import 'package:nexspace/presentation/widgets/custom_image.dart';

class ConnectionRequestScreen extends StatefulWidget {
  static const route = "/connectionRequests";
  const ConnectionRequestScreen({super.key});
  @override
  State<ConnectionRequestScreen> createState() => _ConnectionRequestScreenState();
}

class _ConnectionRequestScreenState extends State<ConnectionRequestScreen> {
  int _selectedTab = 0; // 0 = Received, 1 = Sent
  late PageController _pageController;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(initialPage: _selectedTab);
    context.read<ConnectionCubit>().fetchRequests(context, type: "received", forceRefresh: true);
    context.read<ConnectionCubit>().fetchRequests(context, type: "sent", forceRefresh: true);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _refresh() async {
    await context.read<ConnectionCubit>().fetchRequests(context, type: "received", forceRefresh: true);
    await context.read<ConnectionCubit>().fetchRequests(context, type: "sent", forceRefresh: true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: LAppBar(
        title: AppLocalizations.of(context)?.translate('Connections') ?? 'Connections',
      ),
      body: Column(
        children: [
          // Tab selector
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
            child: Row(children: [
              _tab(0, "Received"),
              const SizedBox(width: 12),
              _tab(1, "Sent"),
            ]),
          ),

          // Swipeable List section
          Expanded(
            child: PageView(
              controller: _pageController,
              onPageChanged: (index) {
                setState(() => _selectedTab = index);
              },
              children: [
                _buildRequestList(context, 0),
                _buildRequestList(context, 1),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _tab(int index, String label) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final selected = _selectedTab == index;
    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() => _selectedTab = index);
          _pageController.animateToPage(
            index,
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeInOut,
          );
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 11),
          decoration: BoxDecoration(
            color: selected ? LColors.teal : (isDark ? LColors.chipBgDark : LColors.chipBg),
            borderRadius: BorderRadius.circular(LRadius.pill),
            border: Border.all(
              color: selected ? LColors.teal : (isDark ? Colors.white.withOpacity(0.08) : LColors.chipBorder),
            ),
            boxShadow: selected ? LShadows.button : null,
          ),
          child: Text(label,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: selected ? Colors.white : (isDark ? LColors.textSecondaryDk : LColors.textSecondary),
              )),
        ),
      ),
    );
  }

  Widget _buildRequestList(BuildContext context, int tabIndex) {
    return RefreshIndicator(
      onRefresh: _refresh,
      color: LColors.teal,
      child: BlocConsumer<ConnectionCubit, ConnectionStates>(
        listener: (ctx, state) {
          if (state is ConnectionErrorState) SnackbarHelper.showError(context, state.error);
        },
        builder: (ctx, state) {
          if (state is ConnectionLoadingState) {
            return const Center(child: CircularProgressIndicator(color: LColors.teal));
          }

          final list = state is ConnectionCompleteState
              ? (tabIndex == 0 ? (state.receivedRequests ?? []) : (state.sentRequests ?? []))
              : [];

          if (list.isEmpty) {
            return SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              child: Container(
                height: MediaQuery.of(context).size.height - 220,
                alignment: Alignment.center,
                child: _emptyState(context, tabIndex),
              ),
            );
          }

          return ListView.separated(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
            itemCount: list.length,
            separatorBuilder: (_, __) => const SizedBox(height: 10),
            itemBuilder: (ctx, i) {
              final user = list[i];
              return _requestCard(context, user, tabIndex);
            },
          );
        },
      ),
    );
  }

  Widget _requestCard(BuildContext context, dynamic user, int tabIndex) {
    final isReceived = tabIndex == 0;
    final note = user.note ?? '';
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => Navigator.pushNamed(context, UserProfilePage.profilePageRoute,
          arguments: {'profileId': user.profileId}),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isDark ? LColors.surfaceDark : LColors.surface,
          borderRadius: BorderRadius.circular(LRadius.lg),
          boxShadow: LShadows.subtle,
          border: Border.all(color: isDark ? Colors.white.withOpacity(0.06) : LColors.chipBorder),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: LColors.tealBorder, width: 1.5),
              ),
              child: ClipOval(
                child: CustomRoundedImage(
                    imageUrl: user.profilePic ?? '', radius: 26, userName: user.name ?? ''),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(user.name ?? '',
                    style: TextStyle(
                        fontSize: 14, fontWeight: FontWeight.w700,
                        color: isDark ? Colors.white : LColors.textPrimary)),
                if ((user.currentRole ?? '').isNotEmpty) ...[const SizedBox(height: 2),
                  Text(user.currentRole!,
                      style: const TextStyle(fontSize: 12, color: LColors.teal, fontWeight: FontWeight.w600))],
                if (note.isNotEmpty) ...[const SizedBox(height: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: isDark ? LColors.chipBgDark : LColors.tealBg,
                      borderRadius: BorderRadius.circular(LRadius.md),
                      border: Border.all(color: isDark ? Colors.white.withOpacity(0.08) : LColors.tealBorder),
                    ),
                    child: Text('"$note"',
                        style: TextStyle(
                            fontSize: 12,
                            color: isDark ? LColors.textSecondaryDk : LColors.textSecondary,
                            fontStyle: FontStyle.italic)),
                  )],
                if (isReceived) ...[const SizedBox(height: 10),
                  Row(children: [
                    Expanded(
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () => context.read<ConnectionCubit>().handleRequest(context,
                            profileId: user.profileId.toString(),
                            action: 'accept',
                            currentType: 'received',
                            note: user.note),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 9),
                          decoration: BoxDecoration(
                              color: LColors.teal, borderRadius: BorderRadius.circular(LRadius.pill),
                              boxShadow: LShadows.button),
                          child: const Text('Accept', textAlign: TextAlign.center,
                              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: Colors.white)),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () => context.read<ConnectionCubit>().handleRequest(context,
                            profileId: user.profileId.toString(), action: 'reject', currentType: 'received'),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 9),
                          decoration: BoxDecoration(
                            color: isDark ? LColors.chipBgDark : LColors.chipBg,
                            borderRadius: BorderRadius.circular(LRadius.pill),
                            border: Border.all(color: isDark ? Colors.white.withOpacity(0.10) : LColors.chipBorder),
                          ),
                          child: Text('Decline', textAlign: TextAlign.center,
                              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700,
                                  color: isDark ? LColors.textSecondaryDk : LColors.textSecondary)),
                        ),
                      ),
                    ),
                  ])] else ...[const SizedBox(height: 6),
                  GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () async {
                      final success = await context.read<ConnectionCubit>().cancelRequest(
                            context,
                            profileId: user.profileId.toString(),
                          );
                      if (success && context.mounted) {
                        context.read<ConnectionCubit>().fetchRequests(context, type: 'sent', forceRefresh: true);
                      }
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                      decoration: BoxDecoration(
                        color: isDark ? const Color(0xFF2C1C1C) : const Color(0xFFFFEBEE),
                        borderRadius: BorderRadius.circular(LRadius.pill),
                        border: Border.all(color: isDark ? Colors.red.withOpacity(0.3) : const Color(0xFFFFCDD2)),
                      ),
                      child: const Text(
                        'Cancel Request',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: Colors.red,
                        ),
                      ),
                    ),
                  )],
              ]),
            ),
          ],
        ),
      ),
    );
  }

  Widget _emptyState(BuildContext context, int tabIndex) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Center(
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Icon(Icons.people_outline_rounded, size: 60,
            color: isDark ? Colors.white12 : LColors.tealBorder),
        const SizedBox(height: 12),
        Text(
          tabIndex == 0 ? 'No pending requests' : 'No pending sent requests',
          style: TextStyle(
              color: isDark ? LColors.textSecondaryDk : LColors.textSecondary,
              fontWeight: FontWeight.w500),
        ),
      ]),
    );
  }
}
