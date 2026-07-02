import 'dart:async';
import 'package:flutter/material.dart';
import 'package:nexspace/core/app_design_system.dart';
import 'package:nexspace/presentation/screens/BottomNavBar/homeProvider/homeprovier.dart';
import 'package:nexspace/presentation/widgets/main_button.dart';
import 'package:nexspace/presentation/widgets/sizeboxx.dart';
import 'package:provider/provider.dart';
import 'package:stream_chat_flutter/stream_chat_flutter.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:nexspace/main.dart';
import 'chatting_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:nexspace/presentation/screens/other/profileAbout/detailprovider.dart';
import 'package:nexspace/presentation/widgets/snackbar_helper.dart';

class ChattingPage extends StatefulWidget {
  final String otherUserId;
  final String resiverUseremail;
  final String proPic;
  final String receiverName;

  const ChattingPage({
    super.key,
    required this.otherUserId,
    required this.resiverUseremail,
    required this.proPic,
    required this.receiverName,
  });

  @override
  State<ChattingPage> createState() => _ChattingPageState();
}

class _ChattingPageState extends State<ChattingPage> with WidgetsBindingObserver, RouteAware {
  late ChattingProvider chattingProvider;
  late HomeProvider homeProvider;
  final StreamMessageComposerController _messageInputController = StreamMessageComposerController();
  final FocusNode _chatFocusNode = FocusNode();
  bool _isKeyboardVisible = false;
  bool _microphonePermissionGranted = false;
  bool _recordingStarted = false;

  Channel? _channel;
  bool _isLoadingChannel = true;
  String? _errorMessage;
  StreamSubscription? _channelSubscription;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    chattingProvider = Provider.of<ChattingProvider>(context, listen: false);
    chattingProvider.activeChatUserId = widget.otherUserId;
    chattingProvider.resetUnreadCount(widget.otherUserId, context);
    _checkInitialMicrophonePermission();
  }

  Future<void> _checkInitialMicrophonePermission() async {
    final granted = await Permission.microphone.isGranted;
    if (mounted) {
      setState(() {
        _microphonePermissionGranted = granted;
      });
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    routeObserver.subscribe(this, ModalRoute.of(context)!);
    if (_channel == null) {
      final inheritedStreamChannel = context.findAncestorWidgetOfExactType<StreamChannel>();
      if (inheritedStreamChannel != null) {
        _channel = inheritedStreamChannel.channel;
        _isLoadingChannel = false;
        _setupChannel(_channel!);
      } else {
        _initChannel();
      }
    }
  }

  @override
  void didPushNext() {
    if (_chatFocusNode.hasFocus) {
      _chatFocusNode.unfocus();
    }
  }

  @override
  void didChangeMetrics() {
    super.didChangeMetrics();
    if (!mounted) return;
    final view = View.of(context);
    final isCurrentlyVisible = view.viewInsets.bottom > 0;
    if (_isKeyboardVisible && !isCurrentlyVisible) {
      if (_chatFocusNode.hasFocus) {
        _chatFocusNode.unfocus();
      }
    }
    _isKeyboardVisible = isCurrentlyVisible;
  }

  void _setupChannel(Channel channel) async {
    if (_channelSubscription != null) return;

    // Fetch fresh presence status of the other user
    try {
      final currentUserId = StreamChat.of(context).currentUser?.id;
      final otherMember = channel.state?.members.firstWhere(
        (m) => m.userId != currentUserId,
        orElse: () => Member(userId: ''),
      );
      if (otherMember != null && otherMember.userId != null && otherMember.userId!.isNotEmpty) {
        channel.client.queryUsers(
          filter: Filter.equal('id', otherMember.userId!),
          presence: true,
        ).then((_) {
          if (mounted) setState(() {});
        }).catchError((_) {});
      }
    } catch (_) {}

    // 1. Mark read on entry
    try {
      await channel.markRead();
    } catch (e) {
      debugPrint("Error marking channel read on entry: $e");
    }

    // 2. Listen to channel events
    _channelSubscription = channel.on().listen((event) async {
      if (!mounted) return;

      // Update UI on presence / status changes
      if (event.type == 'user.presence.changed' || event.type == 'user.updated') {
        setState(() {});
      }

      if (event.type == 'message.new') {
        final currentUserId = StreamChat.of(context).currentUser?.id;
        if (event.message?.user?.id != currentUserId) {
          try {
            await channel.markRead();
          } catch (e) {
            debugPrint("Error marking channel read on new message: $e");
          }
          // Reset local unread counters/badges
          chattingProvider.resetUnreadCount(widget.otherUserId, context);
        }
        setState(() {});
      }
    });
  }

  Future<void> _initChannel() async {
    try {
      final currentUserId = StreamChat.of(context).currentUser?.id ?? '';
      if (currentUserId.isEmpty) {
        await chattingProvider.connectStreamUser(context);
      }

      if (!mounted) return;
      final client = StreamChat.of(context).client;
      final activeUserId = client.state.currentUser?.id ?? '';
      if (activeUserId.isEmpty) {
        throw Exception("Failed to connect user to Stream Chat");
      }

      final otherUserId = widget.otherUserId;
      final channelId = getChatRoomId(activeUserId, otherUserId);

      final channel = client.channel(
        'messaging',
        id: channelId,
        extraData: {
          'members': [activeUserId, otherUserId],
        },
      );

      await channel.watch();

      if (mounted) {
        setState(() {
          _channel = channel;
          _isLoadingChannel = false;
        });
        _setupChannel(channel);
      }
    } catch (e) {
      debugPrint("Error initializing Stream channel: $e");
      if (mounted) {
        setState(() {
          _errorMessage = e.toString();
          _isLoadingChannel = false;
        });
      }
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) async {
    if (state == AppLifecycleState.resumed) {
      if (_channel != null) {
        try {
          await _channel!.markRead();
        } catch (e) {
          debugPrint("Error marking channel read on app resume: $e");
        }
      }
      _checkInitialMicrophonePermission();
    }
  }

  @override
  void dispose() {
    routeObserver.unsubscribe(this);
    _chatFocusNode.dispose();
    chattingProvider.activeChatUserId = null;
    _channelSubscription?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    _messageInputController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    chattingProvider = Provider.of<ChattingProvider>(context);
    homeProvider = Provider.of<HomeProvider>(context);
    final channel = _channel;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: _buildAppBar(context, channel),
      body: SafeArea(
        child: _isLoadingChannel
            ? const Center(
                child: CircularProgressIndicator(
                  color: LColors.teal,
                ),
              )
            : _errorMessage != null
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24.0),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.error_outline_rounded, color: Colors.red, size: 48),
                          const SizedBox(height: 16),
                          Text(
                            "Failed to load chat",
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: isDark ? Colors.white : LColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            _errorMessage!,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 12,
                              color: isDark ? LColors.textSecondaryDk : LColors.textSecondary,
                            ),
                          ),
                          const SizedBox(height: 24),
                          MainButton(
                            title: "Retry",
                            onTap: () {
                              setState(() {
                                _isLoadingChannel = true;
                                _errorMessage = null;
                              });
                              _initChannel();
                            },
                          ),
                        ],
                      ),
                    ),
                  )
                : StreamChannel(
                    channel: channel!,
                    child: Column(
                      children: [
                        Expanded(
                          child: GestureDetector(
                            behavior: HitTestBehavior.translucent,
                            onTap: () {
                              if (_chatFocusNode.hasFocus) {
                                _chatFocusNode.unfocus();
                              }
                            },
                            child: NotificationListener<ScrollNotification>(
                              onNotification: (notification) {
                                if (notification is ScrollUpdateNotification) {
                                  if (_chatFocusNode.hasFocus) {
                                    _chatFocusNode.unfocus();
                                  }
                                }
                                return false;
                              },
                              child: StreamMessageListView(
                                onReplyTap: (message) {
                                  _messageInputController.quotedMessage = message;
                                },
                                onEditMessageTap: (message) {
                                  _messageInputController.editMessage(message);
                                },
                                messageBuilder: (context, message, defaultProps) {
                                  final currentUserId = StreamChat.of(context).currentUser?.id;
                                  final isOwn = message.user?.id == currentUserId;
                                  return DefaultStreamMessageItem(
                                    props: defaultProps.copyWith(
                                      actionsBuilder: (context, defaultActions) {
                                        return defaultActions.where((action) {
                                          final val = action.props.value;
                                          if (isOwn) {
                                            return val is QuotedReply ||
                                                val is CopyMessage ||
                                                val is EditMessage ||
                                                val is DeleteMessage;
                                          } else {
                                            return val is QuotedReply ||
                                                val is CopyMessage;
                                          }
                                        }).toList();
                                      },
                                    ),
                                  );
                                },
                              ),
                            ),
                          ),
                        ),
                        // Icebreaker chips
                        _MessageTemplates(messageInputController: _messageInputController),
                        StreamComponentFactory(
                          builders: StreamComponentBuilders(
                            extensions: streamChatComponentBuilders(
                              messageComposerLeading: (context, props) {
                                VoiceRecordingCallback? interceptedCallback;
                                if (props.voiceRecordingCallback != null) {
                                  interceptedCallback = VoiceRecordingCallback(
                                    onLongPressStart: () {
                                      if (_microphonePermissionGranted) {
                                        _recordingStarted = true;
                                        props.voiceRecordingCallback!.onLongPressStart();
                                      } else {
                                        _checkAndRequestMicrophonePermission(context).then((granted) {
                                          if (granted) {
                                            if (context.mounted) {
                                              ScaffoldMessenger.of(context).showSnackBar(
                                                const SnackBar(content: Text("Microphone permission granted. Press and hold again to record.")),
                                              );
                                            }
                                          }
                                        });
                                      }
                                    },
                                    onLongPressCancel: () {
                                      if (_recordingStarted) {
                                        _recordingStarted = false;
                                        props.voiceRecordingCallback!.onLongPressCancel();
                                      }
                                    },
                                    onLongPressEnd: (details) {
                                      if (_recordingStarted) {
                                        _recordingStarted = false;
                                        props.voiceRecordingCallback!.onLongPressEnd(details);
                                      }
                                    },
                                    onLongPressMoveUpdate: props.voiceRecordingCallback!.onLongPressMoveUpdate == null
                                        ? null
                                        : (details) {
                                            if (_recordingStarted) {
                                              props.voiceRecordingCallback!.onLongPressMoveUpdate!(details);
                                            }
                                          },
                                  );
                                }

                                return DefaultStreamMessageComposerLeading(
                                  props: MessageComposerLeadingProps.from(
                                    MessageComposerComponentProps(
                                      controller: props.controller,
                                      isFloating: props.isFloating,
                                      onSendPressed: props.onSendPressed,
                                      voiceRecordingCallback: interceptedCallback,
                                      onAttachmentButtonPressed: () async {
                                        final granted = await _checkAndRequestStoragePermission(context);
                                        if (granted && props.onAttachmentButtonPressed != null) {
                                          props.onAttachmentButtonPressed!();
                                        }
                                      },
                                      isPickerOpen: props.isPickerOpen,
                                      focusNode: props.focusNode,
                                      currentUserId: props.currentUserId,
                                      audioRecorderState: props.audioRecorderState,
                                      onQuotedMessageCleared: props.onQuotedMessageCleared,
                                      cooldownTimeOut: props.cooldownTimeOut,
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                          child: StreamMessageComposer(
                            messageComposerController: _messageInputController,
                            focusNode: _chatFocusNode,
                            autofocus: false,
                          ),
                        ),
                      ],
                    ),
                  ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(BuildContext context, Channel? channel) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final hasAvatar = widget.proPic.isNotEmpty &&
        widget.proPic != 'null' &&
        !widget.proPic.contains('assets/');

    return PreferredSize(
      preferredSize: const Size.fromHeight(70),
      child: Container(
        decoration: BoxDecoration(
          color: Theme.of(context).scaffoldBackgroundColor,
          border: Border(
            bottom: BorderSide(
              color: isDark ? Colors.white.withOpacity(0.07) : LColors.chipBorder,
              width: 1,
            ),
          ),
        ),
        child: SafeArea(
          bottom: false,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
            child: Row(
              children: [
                IconButton(
                  icon: Icon(
                    Icons.arrow_back_ios_new_rounded,
                    size: 20,
                    color: isDark ? Colors.white : LColors.textPrimary,
                  ),
                  onPressed: () => Navigator.of(context).pop(),
                ),
                Stack(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: LColors.teal.withOpacity(0.35),
                          width: 1.5,
                        ),
                      ),
                      child: ClipOval(
                        child: hasAvatar
                            ? CachedNetworkImage(
                                imageUrl: widget.proPic,
                                fit: BoxFit.cover,
                                placeholder: (context, url) => const Center(
                                  child: CircularProgressIndicator(strokeWidth: 2),
                                ),
                                errorWidget: (context, url, error) =>
                                    _avatarFallback(widget.receiverName),
                              )
                            : _avatarFallback(widget.receiverName),
                      ),
                    ),
                  ],
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        widget.receiverName.isEmpty ? 'Unknown User' : widget.receiverName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: isDark ? Colors.white : LColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      if (channel == null)
                        Text(
                          'Connecting...',
                          style: TextStyle(
                            fontSize: 11,
                            color: isDark ? LColors.textSecondaryDk : LColors.textSecondary,
                          ),
                        )
                      else
                        BetterStreamBuilder<List<Member>>(
                          stream: channel.state!.membersStream,
                          initialData: channel.state!.members,
                          builder: (context, members) {
                            final currentUserId = StreamChat.of(context).currentUser?.id;
                            final otherMember = members.firstWhere(
                              (m) => m.userId != currentUserId,
                              orElse: () => Member(userId: ''),
                            );
                            final otherUser = channel.client.state.users[otherMember.userId] ?? otherMember.user;
                            if (otherUser == null) return const Text('Offline', style: TextStyle(fontSize: 11));

                            // Check typing status
                            return BetterStreamBuilder<Iterable<User>>(
                              stream: channel.state!.typingEventsStream.map((map) => map.keys),
                              initialData: channel.state!.typingEvents.keys,
                              builder: (context, typingUsers) {
                                if (typingUsers.any((u) => u.id == otherUser.id)) {
                                  return const Text(
                                    'typing...',
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: Colors.teal,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  );
                                }

                                if (otherUser.online) {
                                  return const Text(
                                    'Online',
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: Colors.green,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  );
                                }

                                if (otherUser.lastActive != null) {
                                  final timeDifference = DateTime.now().difference(otherUser.lastActive!);
                                  if (timeDifference.inMinutes < 60) {
                                    return Text(
                                      'Active ${timeDifference.inMinutes}m ago',
                                      style: TextStyle(
                                        fontSize: 11,
                                        color: isDark ? LColors.textSecondaryDk : LColors.textSecondary,
                                      ),
                                    );
                                  }
                                }
                                return Text(
                                  'Offline',
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: isDark ? LColors.textSecondaryDk : LColors.textSecondary,
                                  ),
                                );
                              },
                            );
                          },
                        ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: channel == null ? null : () => _showChatOptionsModalSheet(context, channel),
                  icon: Icon(
                    Icons.more_horiz_rounded,
                    size: 24,
                    color: channel == null
                        ? Colors.grey
                        : (isDark ? Colors.white70 : LColors.textSecondary),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _avatarFallback(String name) {
    final cleanName = name.trim().isEmpty ? 'U' : name.trim();
    final initials = cleanName
        .split(RegExp(r'\s+'))
        .take(2)
        .map((s) => s[0].toUpperCase())
        .join();
    return Container(
      color: const Color(0xFFB0CDE8),
      child: Center(
        child: Text(
          initials,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w800,
            color: Color(0xFF05678D),
          ),
        ),
      ),
    );
  }

  void _showChatOptionsModalSheet(BuildContext context, Channel channel) {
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
              if (channel.state?.messages.isNotEmpty == true) ...[
                StreamBuilder<bool>(
                  stream: channel.isMutedStream,
                  initialData: channel.isMuted,
                  builder: (context, snapshot) {
                    final isMuted = snapshot.data ?? false;
                    return MainButton(
                      title: isMuted ? "Unmute Chat" : "Mute Chat",
                      bgColor: LColors.tealBg,
                      titleColor: LColors.tealDark,
                      iconpath: "assets/icons/mute.svg",
                      mainAxisAlignment: MainAxisAlignment.start,
                      onTap: () async {
                        Navigator.pop(sheetContext);
                        if (isMuted) {
                          await channel.unmute();
                        } else {
                          await channel.mute();
                        }
                      },
                    );
                  },
                ),
                const SizBoxH(size: 0.01),
                MainButton(
                  title: "Clear Conversation",
                  bgColor: LColors.tealBg,
                  titleColor: LColors.tealDark,
                  iconpath: "assets/icons/clear.svg",
                  mainAxisAlignment: MainAxisAlignment.start,
                  onTap: () async {
                    Navigator.pop(sheetContext);
                    final confirm = await showDialog<bool>(
                      context: context,
                      builder: (ctx) => AlertDialog(
                        title: const Text("Clear Conversation"),
                        content: const Text(
                            "This will permanently clear all messages. This action cannot be undone."),
                        actions: [
                          TextButton(
                              onPressed: () => Navigator.pop(ctx, false),
                              child: const Text("Cancel")),
                          TextButton(
                            onPressed: () => Navigator.pop(ctx, true),
                            child: const Text("Clear", style: TextStyle(color: Colors.red)),
                          ),
                        ],
                      ),
                    );
                    if (confirm == true) {
                      await channel.hide(clearHistory: true);
                      if (context.mounted) Navigator.pop(context);
                    }
                  },
                ),
                const SizBoxH(size: 0.01),
              ],
              MainButton(
                title: "Delete Conversation",
                bgColor: LColors.tealBg,
                titleColor: Colors.red,
                iconpath: "assets/icons/bin.svg",
                mainAxisAlignment: MainAxisAlignment.start,
                onTap: () async {
                  Navigator.pop(sheetContext);
                  final confirm = await showDialog<bool>(
                    context: context,
                    builder: (ctx) => AlertDialog(
                      title: const Text("Delete Conversation"),
                      content: const Text(
                          "This will permanently delete this conversation. This action cannot be undone."),
                      actions: [
                        TextButton(
                            onPressed: () => Navigator.pop(ctx, false),
                            child: const Text("Cancel")),
                        TextButton(
                          onPressed: () => Navigator.pop(ctx, true),
                          child: const Text("Delete", style: TextStyle(color: Colors.red)),
                        ),
                      ],
                    ),
                  );
                  if (confirm == true) {
                    await channel.hide(clearHistory: true);
                    if (context.mounted) Navigator.pop(context);
                  }
                },
              ),
              const SizBoxH(size: 0.01),
              MainButton(
                title: "Report User",
                bgColor: LColors.tealBg,
                titleColor: Colors.red,
                iconpath: "assets/icons/security.svg",
                mainAxisAlignment: MainAxisAlignment.start,
                onTap: () {
                  Navigator.pop(sheetContext);
                  final currentUserId = StreamChat.of(context).currentUser?.id;
                  final otherMember = channel.state?.members.firstWhere(
                    (m) => m.userId != currentUserId,
                    orElse: () => Member(userId: ''),
                  );
                  final otherUserId = otherMember?.userId ?? '';
                  if (otherUserId.isNotEmpty) {
                    _showReportDialog(context, otherUserId);
                  }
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
                  final currentUserId = StreamChat.of(context).currentUser?.id;
                  final otherMember = channel.state?.members.firstWhere(
                    (m) => m.userId != currentUserId,
                    orElse: () => Member(userId: ''),
                  );
                  final otherUserId = otherMember?.userId ?? '';
                  if (otherUserId.isNotEmpty) {
                    final confirm = await showDialog<bool>(
                      context: context,
                      builder: (ctx) => AlertDialog(
                        title: const Text("Block User"),
                        content: Text("Are you sure you want to block ${widget.receiverName}? You will no longer be able to message each other."),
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
                        profileblock: otherUserId,
                      );
                      if (context.mounted) {
                        Navigator.pop(context);
                      }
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

  Future<bool> _checkAndRequestMicrophonePermission(BuildContext context) async {
    PermissionStatus status = await Permission.microphone.status;
    if (!status.isGranted) {
      status = await Permission.microphone.request();
    }
    if (status.isGranted) {
      if (mounted) {
        setState(() {
          _microphonePermissionGranted = true;
        });
      }
      return true;
    }
    if (status.isPermanentlyDenied) {
      if (context.mounted) {
        _showPermissionDeniedDialog(
          context,
          "Microphone permission is permanently denied. Please enable it in Settings to record voice messages.",
        );
      }
      return false;
    }
    if (context.mounted) {
      _showPermissionDeniedDialog(
        context,
        "Microphone permission is required to record voice messages.",
      );
    }
    return false;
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

  Future<bool> _checkAndRequestStoragePermission(BuildContext context) async {
    final theme = Theme.of(context);
    final isAndroid = theme.platform == TargetPlatform.android;
    final isIOS = theme.platform == TargetPlatform.iOS;

    if (isAndroid) {
      PermissionStatus status = await Permission.photos.status;
      if (!status.isGranted && !status.isLimited) {
        status = await Permission.photos.request();
      }
      
      if (status.isGranted || status.isLimited) {
        return true;
      }
      
      PermissionStatus storageStatus = await Permission.storage.status;
      if (!storageStatus.isGranted) {
        storageStatus = await Permission.storage.request();
      }
      
      if (storageStatus.isGranted) {
        return true;
      }

      if (status.isPermanentlyDenied || storageStatus.isPermanentlyDenied) {
        if (context.mounted) {
          _showPermissionDeniedDialog(
            context,
            "Storage and Photos permission is permanently denied. Please enable it in Settings to select images and files.",
          );
        }
        return false;
      }

      if (context.mounted) {
        _showPermissionDeniedDialog(
          context,
          "Storage and Photos permission is required to select images and files for chats.",
        );
      }
      return false;
    } else if (isIOS) {
      PermissionStatus status = await Permission.photos.status;
      if (!status.isGranted && !status.isLimited) {
        status = await Permission.photos.request();
      }
      
      if (status.isGranted || status.isLimited) {
        return true;
      }
      
      if (status.isPermanentlyDenied) {
        if (context.mounted) {
          _showPermissionDeniedDialog(
            context,
            "Photos permission is permanently denied. Please enable it in Settings to select images.",
          );
        }
        return false;
      }

      if (context.mounted) {
        _showPermissionDeniedDialog(
          context,
          "Photos permission is required to select images for chats.",
        );
      }
      return false;
    }
    return true;
  }

  void _showPermissionDeniedDialog(BuildContext context, String message) {
    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text("Permission Required"),
          content: Text(message),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text("Cancel"),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(dialogContext).pop();
                openAppSettings();
              },
              child: const Text("Open Settings"),
            ),
          ],
        );
      },
    );
  }
}

class _MessageTemplates extends StatefulWidget {
  final StreamMessageComposerController messageInputController;
  const _MessageTemplates({required this.messageInputController});

  @override
  State<_MessageTemplates> createState() => _MessageTemplatesState();
}

class _MessageTemplatesState extends State<_MessageTemplates> {
  bool _dismissed = false;

  static const _templates = [
    "👋 Hello",
    "🤝 Let's Connect",
    "☕ Coffee Chat",
    "💼 Collaboration",
    "🚀 Startup Discussion"
  ];

  @override
  Widget build(BuildContext context) {
    if (_dismissed) return const SizedBox.shrink();
    return Container(
      height: 38,
      margin: const EdgeInsets.only(bottom: 4),
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        itemCount: _templates.length + 1,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (ctx, i) {
          if (i == _templates.length) {
            return GestureDetector(
              onTap: () => setState(() => _dismissed = true),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey.shade300),
                    borderRadius: BorderRadius.circular(50)),
                child: const Icon(Icons.close, size: 14, color: Colors.grey),
              ),
            );
          }
          return GestureDetector(
            onTap: () {
              widget.messageInputController.textFieldController.text = _templates[i];
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                  color: LColors.teal.withOpacity(0.08),
                  border: Border.all(color: LColors.teal.withOpacity(0.2)),
                  borderRadius: BorderRadius.circular(50)),
              child: Text(
                _templates[i],
                style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: LColors.teal),
              ),
            ),
          );
        },
      ),
    );
  }
}
