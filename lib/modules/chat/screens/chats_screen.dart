// ignore_for_file: avoid_print, unused_local_variable

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:nexspace/core/analytics/analytics_service.dart';
import 'package:nexspace/presentation/widgets/custom_image.dart';
import 'package:provider/provider.dart';
import 'package:nexspace/core/app_design_system.dart';
import 'package:nexspace/language/localization/app_localization.dart';
import 'package:nexspace/presentation/firebase/chatting_provider.dart';
import 'package:nexspace/presentation/firebase/chat_page.dart';
import 'package:stream_chat_flutter/stream_chat_flutter.dart';

class ChatScreen extends StatefulWidget {
  static const String routeName = "/chatScreen";

  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  late final ChattingProvider _chattingProvider;
  StreamChannelListController? _channelListController;
  final TextEditingController _searchController = TextEditingController();
  bool _isSearch = false;

  @override
  void initState() {
    super.initState();
    _chattingProvider = Provider.of<ChattingProvider>(context, listen: false);
    _chattingProvider.addListener(_onChattingProviderChanged);
    _connectAndInitController();
    AnalyticsService.logChatListViewed();
  }

  void _onChattingProviderChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  Future<void> _connectAndInitController() async {
    // Connect user to Stream Chat first
    await _chattingProvider.connectStreamUser(context);
    _initializeStreamController();
  }

  void _initializeStreamController([Filter? customFilter]) {
    final currentUserId = StreamChat.of(context).currentUser?.id ?? '';
    if (currentUserId.isNotEmpty && mounted) {
      setState(() {
        _channelListController?.dispose();
        _channelListController = StreamChannelListController(
          client: StreamChat.of(context).client,
          filter: customFilter ?? Filter.in_('members', [currentUserId]),
          channelStateSort: [SortOption<ChannelState>.desc('last_message_at')],
          limit: 100,
        );
      });
      _channelListController?.doInitialLoad();
    }
  }

  @override
  void dispose() {
    _chattingProvider.removeListener(_onChattingProviderChanged);
    _channelListController?.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged(String query) {
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF111E28) : LColors.background,
      appBar: _buildAppBar(context),
      body: SafeArea(child: _buildBody(context)),
    );
  }

  PreferredSizeWidget _buildAppBar(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return LAppBar(
      title: AppLocalizations.of(context)?.translate('Chats') ?? 'Chats',
      showBack: false,
      actions: [
        GestureDetector(
          onTap: () {
            setState(() {
              _isSearch = !_isSearch;
              if (!_isSearch) {
                _searchController.clear();
                _onSearchChanged('');
              }
            });
          },
          child: Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: isDark ? Colors.white.withOpacity(0.08) : LColors.chipBg,
              borderRadius: BorderRadius.circular(LRadius.sm),
              border: Border.all(
                color: isDark
                    ? Colors.white.withOpacity(0.10)
                    : LColors.chipBorder,
              ),
            ),
            child: Icon(
              Icons.search_rounded,
              size: 18,
              color: isDark ? Colors.white70 : LColors.textSecondary,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildBody(BuildContext context) {
    if (_channelListController == null) {
      return const Center(child: CircularProgressIndicator());
    }

    final query = _searchController.text.trim().toLowerCase();
    final isSearching = _isSearch && query.isNotEmpty;

    Widget listWidget;

    if (isSearching) {
      final allChannels = _channelListController!.value.whenOrNull(
            (items, nextPageKey, error) => items,
          ) ??
          <Channel>[];
      final currentUserId = StreamChat.of(context).currentUser?.id ?? '';
      final filteredChannels = allChannels.where((channel) {
        final otherMember = channel.state?.members.firstWhere(
          (m) => m.userId != currentUserId,
          orElse: () => Member(userId: ''),
        );
        final otherUser = otherMember?.user;
        if (otherUser == null || otherUser.id.isEmpty) return false;

        final name = otherUser.name.toLowerCase();
        final channelName = (channel.name ?? '').toLowerCase();
        return name.contains(query) || channelName.contains(query);
      }).toList();

      if (filteredChannels.isEmpty) {
        listWidget = _buildEmptyState(context);
      } else {
        listWidget = ListView.builder(
          itemCount: filteredChannels.length,
          itemBuilder: (context, index) {
            final channel = filteredChannels[index];
            final otherMember = channel.state?.members.firstWhere(
              (m) => m.userId != currentUserId,
              orElse: () => Member(userId: ''),
            );
            final otherUser = otherMember?.user;
            if (otherUser == null || otherUser.id.isEmpty) {
              return const SizedBox.shrink();
            }

            final name = otherUser.name;
            final image = otherUser.image;
            final lastMessage = channel.state?.lastMessage;
            final lastMessageText = lastMessage?.text ?? '';
            final lastMessageTime = lastMessage?.createdAt;
            final unreadCount = channel.state?.unreadCount ?? 0;
            final isOnline = otherUser.online;

            return Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 5,
              ),
              child: _buildChatTile(
                context: context,
                imageUrl: image,
                name: name,
                message: lastMessageText,
                timestamp: lastMessageTime,
                unreadCount: unreadCount,
                isOnline: isOnline,
                onTap: () {
                  AnalyticsService.logChatOpened(
                    otherUser.id,
                    source: 'chat_list',
                  );
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => StreamChannel(
                        channel: channel,
                        child: ChattingPage(
                          otherUserId: otherUser.id,
                          resiverUseremail:
                              otherUser.extraData['email']?.toString() ?? '',
                          proPic: image ?? '',
                          receiverName: name,
                        ),
                      ),
                    ),
                  );
                },
              ),
            );
          },
        );
      }
    } else {
      listWidget = StreamChannelListView(
        controller: _channelListController!,
        emptyBuilder: (context) => _buildEmptyState(context),
        loadingBuilder: (context) =>
            const Center(child: CircularProgressIndicator()),
        errorBuilder: (context, error) => _buildEmptyState(context),
        itemBuilder: (context, channels, index, defaultTile) {
          final channel = channels[index];
          final currentUserId = StreamChat.of(context).currentUser?.id ?? '';
          final otherMember = channel.state?.members.firstWhere(
            (m) => m.userId != currentUserId,
            orElse: () => Member(userId: ''),
          );
          final otherUser = otherMember?.user;
          if (otherUser == null || otherUser.id.isEmpty) {
            return const SizedBox.shrink();
          }

          final name = otherUser.name;
          final image = otherUser.image;
          final lastMessage = channel.state?.lastMessage;
          final lastMessageText = lastMessage?.text ?? '';
          final lastMessageTime = lastMessage?.createdAt;
          final unreadCount = channel.state?.unreadCount ?? 0;
          final isOnline = otherUser.online;

          return Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 5,
            ),
            child: _buildChatTile(
              context: context,
              imageUrl: image,
              name: name,
              message: lastMessageText,
              timestamp: lastMessageTime,
              unreadCount: unreadCount,
              isOnline: isOnline,
              onTap: () {
                AnalyticsService.logChatOpened(
                  otherUser.id,
                  source: 'chat_list',
                );
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => StreamChannel(
                      channel: channel,
                      child: ChattingPage(
                        otherUserId: otherUser.id,
                        resiverUseremail:
                            otherUser.extraData['email']?.toString() ?? '',
                        proPic: image ?? '',
                        receiverName: name,
                      ),
                    ),
                  ),
                );
              },
            ),
          );
        },
      );
    }

    return Column(
      children: [
        if (_isSearch)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: _buildSearchField(context),
          ),
        Expanded(
          child: RefreshIndicator(
            onRefresh: () async {
              await _channelListController?.refresh();
            },
            color: LColors.teal,
            child: listWidget,
          ),
        ),
      ],
    );
  }

  Widget _buildSearchField(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      decoration: BoxDecoration(
        color: isDark ? LColors.chipBgDark : LColors.chipBg,
        borderRadius: BorderRadius.circular(LRadius.md),
        border: Border.all(
          color: isDark ? Colors.white.withOpacity(0.10) : LColors.chipBorder,
        ),
      ),
      child: TextField(
        style: TextStyle(
          fontSize: 14,
          color: isDark ? Colors.white : LColors.textPrimary,
        ),
        controller: _searchController,
        decoration: InputDecoration(
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 14,
            vertical: 12,
          ),
          isDense: true,
          hintText:
              AppLocalizations.of(context)?.translate('Search..') ?? 'Search..',
          hintStyle: TextStyle(
            fontSize: 14,
            color: isDark ? Colors.white38 : LColors.textHint,
          ),
          prefixIcon: Icon(
            Icons.search_rounded,
            size: 18,
            color: isDark ? Colors.white38 : LColors.textHint,
          ),
          suffixIcon: GestureDetector(
            onTap: () {
              setState(() {
                _isSearch = false;
                _searchController.clear();
                _onSearchChanged('');
              });
            },
            child: Icon(
              Icons.close_rounded,
              size: 18,
              color: isDark ? Colors.white54 : LColors.textSecondary,
            ),
          ),
          border: InputBorder.none,
        ),
        onChanged: _onSearchChanged,
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      child: Container(
        height: MediaQuery.of(context).size.height - 180,
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SizedBox(
              width: 180,
              height: 180,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Container(
                    width: 180,
                    height: 180,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: LColors.teal.withOpacity(0.07),
                    ),
                  ),
                  Container(
                    width: 120,
                    height: 120,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: LColors.teal.withOpacity(0.10),
                    ),
                  ),
                  Icon(
                    Icons.chat_bubble_outline_rounded,
                    size: 52,
                    color: LColors.teal.withOpacity(0.7),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            Text(
              AppLocalizations.of(context)?.translate('No chats yet') ??
                  'No chats yet',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
                fontSize: 20,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              AppLocalizations.of(context)?.translate(
                    'Connect with professionals to start a conversation',
                  ) ??
                  'Connect with professionals to start a conversation',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: LColors.textSecondary,
                height: 1.5,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildChatTile({
    required BuildContext context,
    required String? imageUrl,
    required String name,
    required String message,
    required DateTime? timestamp,
    required VoidCallback onTap,
    int unreadCount = 0,
    bool isOnline = false,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final hasUnread = unreadCount > 0;
    final cardBg = hasUnread
        ? (isDark
              ? LColors.teal.withOpacity(0.08)
              : LColors.teal.withOpacity(0.05))
        : (isDark ? LColors.surfaceDark : LColors.surface);
    final timeStr = timestamp != null ? DateFormat('hh:mm a').format(timestamp.toLocal()) : null;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: cardBg,
          borderRadius: BorderRadius.circular(LRadius.lg),
          boxShadow: LShadows.subtle,
          border: Border.all(
            color: hasUnread
                ? LColors.teal.withOpacity(0.30)
                : (isDark
                      ? Colors.white.withOpacity(0.06)
                      : LColors.chipBorder),
          ),
        ),
        child: Row(
          children: [
            // Avatar with online dot
            Stack(
              children: [
                Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: isDark
                          ? Colors.white.withOpacity(0.12)
                          : LColors.tealBorder,
                      width: 1.5,
                    ),
                  ),
                  child: ClipOval(
                    child: CustomRoundedImage(
                      imageUrl: imageUrl ?? '',
                      radius: 25,
                      userName: name,
                    ),
                  ),
                ),
                if (isOnline)
                  Positioned(
                    right: 2,
                    bottom: 2,
                    child: Container(
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(
                        color: Colors.green,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: isDark
                              ? const Color(0xFF111E28)
                              : Colors.white,
                          width: 2,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(width: 12),
            // Name + message
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: hasUnread ? FontWeight.w800 : FontWeight.w700,
                      color: isDark ? Colors.white : LColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    message,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: hasUnread ? FontWeight.w600 : FontWeight.w400,
                      color: hasUnread
                          ? (isDark ? Colors.white70 : LColors.textPrimary)
                          : (isDark
                                ? LColors.textSecondaryDk
                                : LColors.textSecondary),
                    ),
                  ),
                ],
              ),
            ),
            // Timestamp + unread badge
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                if (timeStr != null)
                  Text(
                    timeStr,
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      color: hasUnread
                          ? LColors.teal
                          : (isDark
                                ? LColors.textSecondaryDk
                                : LColors.textSecondary),
                    ),
                  ),
                if (hasUnread) ...[
                  const SizedBox(height: 4),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: LColors.teal,
                      borderRadius: BorderRadius.circular(LRadius.pill),
                    ),
                    child: Text(
                      unreadCount > 99 ? '99+' : '$unreadCount',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}
