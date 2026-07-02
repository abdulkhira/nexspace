import 'package:flutter/material.dart';
import 'package:nexspace/core/app_design_system.dart';
import 'package:nexspace/core/config.dart';
import 'package:nexspace/main.dart';
import 'package:provider/provider.dart';
import 'package:timeago/timeago.dart' as timeago;
import 'package:nexspace/data/models/notificationmodel.dart';
import 'package:nexspace/core/network/api_cache.dart';
import 'package:nexspace/presentation/screens/BottomNavBar/notification/notification_provider.dart';
import 'package:nexspace/presentation/firebase/chat_page.dart';
import 'package:nexspace/modules/profile/screens/user_profile_page.dart';
import 'package:nexspace/presentation/screens/other/settings/dynamic_page.dart';

class NotificationCard extends StatelessWidget {
  final NotificationDatum notification;
  const NotificationCard({super.key, required this.notification});

  Future<void> _markRead(BuildContext context) async {
    if (notification.isRead == true) return;
    // Optimistic update first
    notification.isRead = true;
    // ignore: use_build_context_synchronously
    context.read<NotificationProvider>().notifyListeners();
    try {
      await dioClient.post(
        "${Config.baseUrlApi}/notification_read",
        data: {"notification_id": notification.id},
      );
      // Bust cache so next visit fetches fresh is_read state
      await ApiCache.invalidate(Config.notificationList);
    } catch (_) {}
  }

  IconData _iconForTitle(String? title) {
    final t = (title ?? '').toLowerCase();
    if (t.contains('like') || t.contains('liked')) return Icons.favorite_rounded;
    if (t.contains('match')) return Icons.handshake_rounded;
    if (t.contains('connect') || t.contains('request')) return Icons.people_rounded;
    if (t.contains('message') || t.contains('chat')) return Icons.chat_bubble_rounded;
    if (t.contains('event')) return Icons.event_rounded;
    return Icons.notifications_rounded;
  }

  void _handleNotificationTap(BuildContext context) {
    _markRead(context);

    final refId = notification.referenceId;
    if (refId == null || refId == 0) {
      // General announcement/broadcast notification
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => DynamicPage(
            title: notification.title ?? "Announcement",
            content: notification.description ?? "",
          ),
        ),
      );
      return;
    }

    final title = (notification.title ?? '').toLowerCase();
    final description = (notification.description ?? '').toLowerCase();

    final isChat = title.contains('message') ||
        title.contains('chat') ||
        description.contains('message') ||
        description.contains('chat');

    if (isChat) {
      String senderName = "User";
      if (notification.title != null) {
        final lowerTitle = notification.title!.toLowerCase();
        if (!lowerTitle.contains("message") && !lowerTitle.contains("chat")) {
          senderName = notification.title!;
        }
      }
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => ChattingPage(
            otherUserId: refId.toString(),
            resiverUseremail: "",
            proPic: "",
            receiverName: senderName,
          ),
        ),
      );
    } else {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => UserProfilePage(profileId: refId),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isUnread = notification.isRead == false;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = isDark ? LColors.surfaceDark : LColors.surface;
    final unreadBg = isDark ? LColors.teal.withOpacity(0.12) : LColors.tealBg;

    return GestureDetector(
      onTap: () => _handleNotificationTap(context),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: isUnread ? unreadBg : cardBg,
          borderRadius: BorderRadius.circular(LRadius.lg),
          border: Border.all(
            color: isUnread
                ? LColors.teal.withOpacity(0.25)
                : (isDark ? Colors.white.withOpacity(0.06) : LColors.chipBorder),
          ),
          boxShadow: isUnread ? LShadows.card : LShadows.subtle,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Icon avatar
            Container(
              width: 42, height: 42,
              decoration: BoxDecoration(
                color: isUnread ? LColors.teal : (isDark ? LColors.chipBgDark : LColors.chipBg),
                shape: BoxShape.circle,
              ),
              child: Icon(
                _iconForTitle(notification.title),
                size: 18,
                color: isUnread ? Colors.white : (isDark ? LColors.textSecondaryDk : LColors.textSecondary),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          notification.title ?? '',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: isUnread ? FontWeight.w700 : FontWeight.w600,
                            color: isDark ? Colors.white : LColors.textPrimary,
                            height: 1.3,
                          ),
                        ),
                      ),
                      if (isUnread) ...[const SizedBox(width: 8),
                        Container(width: 8, height: 8,
                          decoration: const BoxDecoration(color: LColors.teal, shape: BoxShape.circle))],
                    ],
                  ),
                  if ((notification.description ?? '').isNotEmpty) ...[const SizedBox(height: 3),
                    Text(notification.description!,
                      maxLines: 2, overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 12, color: isDark ? LColors.textSecondaryDk : LColors.textSecondary, height: 1.4))],
                  const SizedBox(height: 6),
                  Text(
                    notification.datetime != null ? timeago.format(notification.datetime!.toLocal()) : '',
                    style: TextStyle(fontSize: 11, color: isDark ? Colors.white38 : LColors.textHint, fontWeight: FontWeight.w500),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
