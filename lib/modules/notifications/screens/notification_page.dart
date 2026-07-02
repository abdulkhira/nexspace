import 'package:flutter/material.dart';
import 'package:nexspace/core/analytics/analytics_service.dart';
import 'package:nexspace/core/app_design_system.dart';
import 'package:nexspace/modules/notifications/widgets/notification_card.dart';
import 'package:nexspace/presentation/screens/BottomNavBar/notification/notification_empty.dart';
import 'package:provider/provider.dart';
import 'package:nexspace/language/localization/app_localization.dart';

import 'package:nexspace/presentation/screens/BottomNavBar/notification/notification_provider.dart';

import 'package:nexspace/presentation/widgets/snackbar_helper.dart';
import 'package:nexspace/presentation/widgets/skeleton_loader.dart';

class NotificationPage extends StatefulWidget {
  static const String notificationRoute = "/notificationPage";

  const NotificationPage({super.key});

  @override
  State<NotificationPage> createState() => _NotificationPageState();
}

class _NotificationPageState extends State<NotificationPage> {
  @override
  void initState() {
    super.initState();
    AnalyticsService.logScreenView('notifications_screen');
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<NotificationProvider>().getNotification(context);
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = isDark ? const Color(0xFF111E28) : LColors.background;

    return Scaffold(
      backgroundColor: bg,
      appBar: LAppBar(
        title: AppLocalizations.of(context)?.translate("Notifications") ?? "Notifications",
        actions: [
          Consumer<NotificationProvider>(
            builder: (context, provider, _) {
              final hasUnread = provider.unreadCount > 0;
              return GestureDetector(
                onTap: hasUnread
                    ? () async {
                        await provider.markAllRead(context);
                        if (context.mounted) {
                          SnackbarHelper.showSuccess(context, "All marked as read");
                        }
                      }
                    : null,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                  decoration: BoxDecoration(
                    color: hasUnread ? LColors.tealBg : Colors.transparent,
                    borderRadius: BorderRadius.circular(LRadius.pill),
                    border: hasUnread ? Border.all(color: LColors.tealBorder) : null,
                  ),
                  child: Text("Mark all read",
                    style: TextStyle(
                      fontSize: 12, fontWeight: FontWeight.w600,
                      color: hasUnread ? LColors.teal : (isDark ? Colors.white30 : LColors.textHint),
                    )),
                ),
              );
            },
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () => context.read<NotificationProvider>().getNotification(context),
        color: LColors.teal,
        child: Consumer<NotificationProvider>(
          builder: (context, provider, _) {
            if (provider.isNotificationLoading) {
              return const NotificationSkeleton();
            }
            if (provider.notificationList.isEmpty) {
              return SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                child: Container(
                  height: MediaQuery.of(context).size.height - 180,
                  alignment: Alignment.center,
                  child: const NotificationEmpty(),
                ),
              );
            }
            return ListView.builder(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
              itemCount: provider.notificationList.length,
              itemBuilder: (context, index) =>
                  NotificationCard(notification: provider.notificationList[index]),
            );
          },
        ),
      ),
    );
  }
}
