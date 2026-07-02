import 'package:flutter/material.dart';
import 'package:nexspace/core/app_design_system.dart';
import 'package:nexspace/language/localization/app_localization.dart';
import 'package:nexspace/presentation/widgets/custom_image.dart';
import 'package:nexspace/presentation/screens/BottomNavBar/homeProvider/homeprovier.dart';
import 'package:provider/provider.dart';
import 'package:nexspace/main.dart';
import 'package:nexspace/core/config.dart';
import 'package:nexspace/presentation/firebase/chat_page.dart';
import 'package:nexspace/core/analytics/analytics_service.dart';
import 'package:stream_chat_flutter/stream_chat_flutter.dart';
import 'package:nexspace/presentation/firebase/chatting_provider.dart';

void showConnectionRequestBottomSheet({
  required BuildContext context,
  required String userId,
  required String userName,
  required String? userProfilePic,
  required String? userRole,
  required Function(bool success) onResult,
}) {
  final noteController = TextEditingController();
  bool sending = false;
  bool initialized = false;
  String currentStatus = 'none';
  bool loadingStatus = true;
  String? receivedNote;

  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (sheetCtx) => StatefulBuilder(
      builder: (ctx, setState) {
        final isDark = Theme.of(ctx).brightness == Brightness.dark;
        final sheetBg = isDark ? const Color(0xFF1A2733) : Colors.white;

        if (!initialized) {
          initialized = true;
          dioClient.post(
            "${Config.baseUrlApi}${Config.connectionStatus}",
            data: {"uid": preferences.uid, "profile_id": userId},
          ).then((response) async {
            if (response.statusCode == 200 && response.data["Result"] == true) {
              final status = response.data["status"] ?? 'none';
              final senderId = response.data["sender_id"]?.toString();
              receivedNote = response.data["note"]?.toString();
              if (status == 'pending') {
                if (senderId != null) {
                  if (ctx.mounted) {
                    setState(() {
                      if (senderId == preferences.uid.toString()) {
                        currentStatus = 'pending_sent';
                      } else {
                        currentStatus = 'pending_received';
                      }
                      loadingStatus = false;
                    });
                  }
                } else {
                  // Fallback for live production server where sender_id is not returned
                  try {
                    final sentListResponse = await dioClient.post(
                      "${Config.baseUrlApi}/connection/list",
                      data: {"uid": preferences.uid, "type": "sent"},
                    );
                    bool isSender = false;
                    if (sentListResponse.statusCode == 200 &&
                        sentListResponse.data["Result"] == true) {
                      final list = sentListResponse.data["UserList"] as List?;
                      if (list != null) {
                        isSender = list.any((item) =>
                            item["profile_id"]?.toString() == userId.toString());
                      }
                    }
                    if (ctx.mounted) {
                      setState(() {
                        currentStatus =
                            isSender ? 'pending_sent' : 'pending_received';
                        loadingStatus = false;
                      });
                    }
                  } catch (_) {
                    if (ctx.mounted) {
                      setState(() {
                        loadingStatus = false;
                      });
                    }
                  }
                }
              } else {
                if (ctx.mounted) {
                  setState(() {
                    currentStatus = status;
                    loadingStatus = false;
                  });
                }
              }
            } else {
              if (ctx.mounted) {
                setState(() {
                  loadingStatus = false;
                });
              }
            }
          }).catchError((_) {
            if (ctx.mounted) {
              setState(() {
                loadingStatus = false;
              });
            }
          });
        }

        if (loadingStatus) {
          return Container(
            height: 220,
            decoration: BoxDecoration(
              color: sheetBg,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
            ),
            padding: const EdgeInsets.all(24),
            child: const Center(
              child: CircularProgressIndicator(color: LColors.teal),
            ),
          );
        }

        return Container(
          decoration: BoxDecoration(
            color: sheetBg,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          ),
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 24,
            left: 20,
            right: 20,
            top: 8,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Drag handle
              Center(
                child: Container(
                  width: 36,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 18),
                  decoration: BoxDecoration(
                    color: isDark
                        ? Colors.white.withOpacity(0.15)
                        : LColors.chipBorder,
                    borderRadius: BorderRadius.circular(50),
                  ),
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    currentStatus == 'pending_sent'
                        ? (AppLocalizations.of(ctx)?.translate('Request Pending') ?? 'Request Pending')
                        : currentStatus == 'pending_received'
                            ? (AppLocalizations.of(ctx)?.translate('Request Received') ?? 'Request Received')
                            : currentStatus == 'accepted'
                                ? (AppLocalizations.of(ctx)?.translate('Connected') ?? 'Connected')
                                : (AppLocalizations.of(ctx)?.translate('Send Connection Request') ?? 'Send Connection Request'),
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: isDark ? Colors.white : LColors.textPrimary,
                    ),
                  ),
                  if (currentStatus == 'none' || currentStatus == 'rejected')
                    Text(
                      "${noteController.text.length}/256",
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: Colors.grey,
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 14),
              // User preview row (inside rounded bordered box)
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: isDark ? LColors.chipBgDark : LColors.tealBg,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: isDark
                        ? Colors.white.withOpacity(0.08)
                        : LColors.tealBorder,
                  ),
                ),
                child: Row(
                  children: [
                    CustomRoundedImage(
                      imageUrl: (userProfilePic?.isNotEmpty == true)
                          ? userProfilePic!.split(r'$;').first
                          : '',
                      radius: 22,
                      userName: userName.isNotEmpty ? userName : 'U',
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            userName,
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 14,
                              color:
                                  isDark ? Colors.white : LColors.textPrimary,
                            ),
                          ),
                          if (userRole != null && userRole.isNotEmpty) ...[
                            const SizedBox(height: 2),
                            Text(
                              userRole,
                              style: const TextStyle(
                                fontSize: 12,
                                color: LColors.teal,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              // Descriptive status message
              if (currentStatus == 'pending_sent') ...[
                Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: Text(
                    AppLocalizations.of(ctx)?.translate("You have already sent a connection request to this user. Please wait for their response.") ??
                        "You have already sent a connection request to this user. Please wait for their response.",
                    style: TextStyle(
                      fontSize: 13,
                      color: isDark ? Colors.white70 : Colors.black87,
                    ),
                  ),
                ),
              ] else if (currentStatus == 'pending_received') ...[
                Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: Text(
                    AppLocalizations.of(ctx)?.translate("This user has sent you a connection request. Would you like to connect?") ??
                        "This user has sent you a connection request. Would you like to connect?",
                    style: TextStyle(
                      fontSize: 13,
                      color: isDark ? Colors.white70 : Colors.black87,
                    ),
                  ),
                ),
              ] else if (currentStatus == 'accepted') ...[
                Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: Text(
                    AppLocalizations.of(ctx)?.translate("You are already connected with this user.") ??
                        "You are already connected with this user.",
                    style: TextStyle(
                      fontSize: 13,
                      color: isDark ? Colors.white70 : Colors.black87,
                    ),
                  ),
                ),
              ],
              if (currentStatus == 'none' || currentStatus == 'rejected') ...[
                // Note field
                Container(
                  decoration: BoxDecoration(
                    color: isDark ? LColors.chipBgDark : LColors.chipBg,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: isDark
                          ? Colors.white.withOpacity(0.10)
                          : LColors.chipBorder,
                    ),
                  ),
                  child: TextField(
                    controller: noteController,
                    maxLines: 3,
                    maxLength: 256,
                    onChanged: (text) {
                      setState(() {});
                    },
                    style: TextStyle(
                      fontSize: 14,
                      color: isDark ? Colors.white : LColors.textPrimary,
                    ),
                    decoration: InputDecoration(
                      hintText: AppLocalizations.of(ctx)
                              ?.translate('Add a personalised note (optional)') ??
                          'Add a personalised note (optional)',
                      hintStyle: TextStyle(
                        color: isDark ? Colors.white38 : LColors.textHint,
                        fontSize: 14,
                      ),
                      border: InputBorder.none,
                      counterText: "",
                      contentPadding: const EdgeInsets.all(14),
                    ),
                  ),
                ),
                const SizedBox(height: 18),
              ],
              if (currentStatus == 'none' || currentStatus == 'rejected') ...[
                LPrimaryButton(
                  label: sending
                      ? (AppLocalizations.of(ctx)?.translate('Sending…') ??
                          'Sending…')
                      : (AppLocalizations.of(ctx)?.translate('Send Request') ??
                          'Send Request'),
                  icon: sending ? null : Icons.send_rounded,
                  loading: sending,
                  onTap: sending
                      ? null
                      : () async {
                          setState(() => sending = true);
                          final success =
                              await ctx.read<HomeProvider>().connectWithUser(
                                    ctx,
                                    userId,
                                    note: noteController.text.trim(),
                                  );

                          // invoke callback with result
                          onResult(success != false);

                          if (success != false) {
                            if (ctx.mounted && Navigator.canPop(sheetCtx)) {
                              Navigator.pop(sheetCtx);
                            }
                          } else {
                            setState(() => sending = false);
                          }
                        },
                ),
              ] else if (currentStatus == 'pending_sent') ...[
                LPrimaryButton(
                  label: AppLocalizations.of(ctx)?.translate('Request Sent') ??
                      'Request Sent',
                  icon: Icons.hourglass_bottom_rounded,
                  onTap: null,
                ),
              ] else if (currentStatus == 'pending_received') ...[
                Row(
                  children: [
                    Expanded(
                      flex: 6,
                      child: LPrimaryButton(
                        label: sending
                            ? (AppLocalizations.of(ctx)?.translate('Accepting…') ??
                                'Accepting…')
                            : (AppLocalizations.of(ctx)?.translate('Accept Request') ??
                                'Accept Request'),
                        icon: sending ? null : Icons.check_circle_outline_rounded,
                        loading: sending,
                        onTap: sending
                            ? null
                            : () async {
                                setState(() => sending = true);
                                try {
                                  final response = await dioClient.post(
                                    "${Config.baseUrlApi}/connection/action",
                                    data: {
                                      "uid": preferences.uid,
                                      "profile_id": userId,
                                      "action": "accept"
                                    },
                                  );
                                  if (response.statusCode == 200 &&
                                      response.data["Result"] == true) {
                                    AnalyticsService.logConnectRequestAccepted(
                                        userId);
                                    
                                    // Post the note to Stream Chat if present!
                                    if (receivedNote != null && receivedNote!.trim().isNotEmpty) {
                                      try {
                                        final channelId = getChatRoomId(preferences.uid, userId);
                                        final channel = streamChatClient.channel(
                                          'messaging',
                                          id: channelId,
                                          extraData: {
                                            'members': [preferences.uid, userId],
                                          },
                                        );
                                        await channel.watch();
                                        await channel.sendMessage(
                                          Message(text: "💬 Request Note: ${receivedNote!.trim()}"),
                                        );
                                      } catch (e) {
                                        debugPrint("Error sending connection note in chat: $e");
                                      }
                                    }

                                    onResult(true);
                                    if (ctx.mounted &&
                                        Navigator.canPop(sheetCtx)) {
                                      Navigator.pop(sheetCtx);
                                    }
                                  } else {
                                    setState(() => sending = false);
                                  }
                                } catch (_) {
                                  setState(() => sending = false);
                                }
                              },
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      flex: 4,
                      child: LSecondaryButton(
                        label: AppLocalizations.of(ctx)?.translate('Decline') ??
                            'Decline',
                        icon: Icons.cancel_outlined,
                        isDark: isDark,
                        onTap: sending
                            ? null
                            : () async {
                                setState(() => sending = true);
                                try {
                                  final response = await dioClient.post(
                                    "${Config.baseUrlApi}/connection/action",
                                    data: {
                                      "uid": preferences.uid,
                                      "profile_id": userId,
                                      "action": "reject"
                                    },
                                  );
                                  if (response.statusCode == 200 &&
                                      response.data["Result"] == true) {
                                    AnalyticsService.logConnectRequestRejected(
                                        userId);
                                    onResult(true);
                                    if (ctx.mounted &&
                                        Navigator.canPop(sheetCtx)) {
                                      Navigator.pop(sheetCtx);
                                    }
                                  } else {
                                    setState(() => sending = false);
                                  }
                                } catch (_) {
                                  setState(() => sending = false);
                                }
                              },
                      ),
                    ),
                  ],
                ),
              ] else if (currentStatus == 'accepted') ...[
                LPrimaryButton(
                  label:
                      AppLocalizations.of(ctx)?.translate('Message') ?? 'Message',
                  icon: Icons.chat_bubble_outline_rounded,
                  onTap: () {
                    if (ctx.mounted && Navigator.canPop(sheetCtx)) {
                      Navigator.pop(sheetCtx);
                    }
                    Navigator.push(
                      ctx,
                      MaterialPageRoute(
                        builder: (_) => ChattingPage(
                          otherUserId: userId,
                          resiverUseremail: "",
                          proPic: userProfilePic ?? '',
                          receiverName: userName,
                        ),
                      ),
                    );
                  },
                ),
              ],
            ],
          ),
        );
      },
    ),
  );
}
