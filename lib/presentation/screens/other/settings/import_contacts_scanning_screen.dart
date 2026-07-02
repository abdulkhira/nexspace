import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_contacts/flutter_contacts.dart';
import 'package:nexspace/core/app_design_system.dart';
import 'package:nexspace/main.dart'; // For preferences
import 'package:nexspace/core/analytics/analytics_service.dart';
import 'package:nexspace/core/analytics/screen_time_mixin.dart';
import 'package:nexspace/modules/connections/repository/connection_repository.dart';
import 'package:nexspace/data/models/browse_users_model.dart';
import 'package:nexspace/presentation/firebase/chat_page.dart';
import 'package:nexspace/modules/profile/screens/user_profile_page.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:share_plus/share_plus.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:nexspace/presentation/widgets/snackbar_helper.dart';
import 'package:nexspace/presentation/widgets/connect_bottom_sheet.dart';

class ImportContactsScanningScreen extends StatefulWidget {
  static const String importContactsScanningRoute = "/importContactsScanning";

  const ImportContactsScanningScreen({super.key});

  @override
  State<ImportContactsScanningScreen> createState() => _ImportContactsScanningScreenState();
}

class _ImportContactsScanningScreenState extends State<ImportContactsScanningScreen> with ScreenTimeMixin {
  @override
  String get analyticsScreenName => 'contact_discovery_screen';

  bool _isLoading = true;
  String? _errorMessage;
  int _currentStep = 1; // 1 = Find Contacts, 2 = Matching Contacts, 3 = People You Know
  String _progressText = "";
  double _progressValue = 0.0;

  int _contactsScannedCount = 0;
  int _matchesFoundCount = 0;

  List<BrowseUser> _existingUsers = [];
  List<Map<String, String>> _nonUsers = [];
  List<dynamic> _filteredList = [];

  final TextEditingController _searchController = TextEditingController();
  String _selectedFilter = "All"; // "All", "NexSpace Users", "Already Connected", "Pending Requests", "Invite Friends"
  final Set<int> _actionLoadingIds = {};

  @override
  void initState() {
    super.initState();
    _startScanAndMatch();
  }

  Future<void> _startScanAndMatch() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
      _currentStep = 1;
      _progressText = "Reading contacts from your device...";
      _progressValue = 0.2;
    });

    try {
      // Step 1: Scan contacts from device
      bool permissionGranted = false;
      try {
        permissionGranted = await FlutterContacts.requestPermission(readonly: true);
      } catch (_) {
        permissionGranted = false;
      }

      if (!permissionGranted) {
        setState(() {
          _isLoading = false;
          _errorMessage = "Permission to access contacts was denied. Please check your settings.";
        });
        return;
      }

      List<Contact> deviceContacts = [];
      try {
        deviceContacts = await FlutterContacts.getContacts(withProperties: true);
      } on MissingPluginException catch (_) {
        setState(() {
          _isLoading = false;
          _errorMessage = "Contacts plugin not linked. Please build and run again.";
        });
        return;
      } catch (_) {
        setState(() {
          _isLoading = false;
          _errorMessage = "Failed to load device contacts.";
        });
        return;
      }

      final List<Map<String, String>> contactsList = [];
      for (var c in deviceContacts) {
        if (c.phones.isNotEmpty) {
          final phone = c.phones.first.number.trim();
          final name = c.displayName.isNotEmpty ? c.displayName : "Unknown";
          contactsList.add({
            "name": name,
            "phone": phone,
          });
        }
      }

      setState(() {
        _contactsScannedCount = contactsList.length;
        _progressValue = 0.5;
        _currentStep = 2;
        _progressText = "Matching contacts with NexSpace users...";
      });

      // Step 2: Backend Matching
      final response = await ConnectionRepository().matchContacts(
        uid: preferences.uid,
        contacts: contactsList,
      );

      if (response['Result'] == true) {
        final existingJson = response['existing_users'] as List? ?? [];
        final nonUsersJson = response['non_users'] as List? ?? [];

        _existingUsers = existingJson.map((e) => BrowseUser.fromJson(e)).toList();
        _nonUsers = nonUsersJson.map((e) => Map<String, String>.from(e)).toList();
        _matchesFoundCount = _existingUsers.length;

        // Log analytics events
        AnalyticsService.logEvent(name: 'contacts_imported', parameters: {'count': _contactsScannedCount});
        AnalyticsService.logEvent(name: 'contacts_matches_found', parameters: {'count': _matchesFoundCount});

        // Small delay for visual step transitions
        setState(() {
          _progressValue = 1.0;
          _progressText = "👥 $_matchesFoundCount Contacts Found On NexSpace";
        });
        await Future.delayed(const Duration(milliseconds: 1500));

        if (!mounted) return;

        setState(() {
          _currentStep = 3;
          _isLoading = false;
        });
        _applyFilterAndSearch();
      } else {
        setState(() {
          _isLoading = false;
          _errorMessage = response['ResponseMsg'] ?? "Failed to match contacts with backend.";
        });
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
        _errorMessage = "An unexpected error occurred during match: $e";
      });
    }
  }

  void _applyFilterAndSearch() {
    final query = _searchController.text.trim().toLowerCase();
    List<dynamic> list = [];

    if (_selectedFilter == "All") {
      list = [..._existingUsers, ..._nonUsers];
    } else if (_selectedFilter == "NexSpace Users") {
      list = _existingUsers;
    } else if (_selectedFilter == "Already Connected") {
      list = _existingUsers.where((u) => u.connectionStatus == "accepted").toList();
    } else if (_selectedFilter == "Pending Requests") {
      list = _existingUsers.where((u) => u.connectionStatus == "pending" || u.connectionStatus == "received").toList();
    } else if (_selectedFilter == "Invite Friends") {
      list = _nonUsers;
    }

    if (query.isNotEmpty) {
      list = list.where((item) {
        if (item is BrowseUser) {
          final name = (item.name ?? "").toLowerCase();
          final phone = (item.phone ?? "").toLowerCase();
          final contactName = (item.contactName ?? "").toLowerCase();
          return name.contains(query) || phone.contains(query) || contactName.contains(query);
        } else if (item is Map) {
          final name = (item['name'] ?? "").toLowerCase();
          final phone = (item['phone'] ?? "").toLowerCase();
          return name.contains(query) || phone.contains(query);
        }
        return false;
      }).toList();
    }

    setState(() {
      _filteredList = list;
    });
  }

  String _initials(String name) {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts.first.isNotEmpty ? parts.first[0].toUpperCase() : '?';
    return '${parts.first[0].toUpperCase()}${parts.last[0].toUpperCase()}';
  }

  String _formatPhone(String phone) {
    final digits = phone.replaceAll(RegExp(r'\D'), '');
    if (digits.length == 10) {
      return '+91 ${digits.substring(0, 5)}-${digits.substring(5, 10)}';
    }
    return phone;
  }

  Future<void> _connectUser(BrowseUser user) async {
    final profileId = user.profileId;
    if (profileId == null) return;

    showConnectionRequestBottomSheet(
      context: context,
      userId: profileId.toString(),
      userName: user.name ?? "",
      userProfilePic: user.profilePic,
      userRole: [
        if (user.currentRole != null && user.currentRole!.isNotEmpty) user.currentRole,
        if (user.companyName != null && user.companyName!.isNotEmpty) user.companyName,
      ].join(" @ "),
      onResult: (success) {
        if (success) {
          setState(() {
            user.connectionStatus = 'pending';
          });
        }
      },
    );
  }

  Future<void> _acceptRequest(BrowseUser user) async {
    final profileId = user.profileId;
    if (profileId == null) return;

    setState(() {
      _actionLoadingIds.add(profileId);
    });

    try {
      final res = await ConnectionRepository().handleRequest(
        uid: preferences.uid,
        profileId: profileId.toString(),
        action: 'accept',
      );

      if (res['Result'] == true) {
        setState(() {
          user.connectionStatus = 'accepted';
        });
        AnalyticsService.logConnectRequestAccepted(profileId.toString());
        SnackbarHelper.showSuccess(context, "You are now connected with ${user.name}!");
      } else {
        SnackbarHelper.showError(context, res['ResponseMsg'] ?? "Failed to accept request.");
      }
    } catch (e) {
      SnackbarHelper.showError(context, "An error occurred: $e");
    } finally {
      setState(() {
        _actionLoadingIds.remove(profileId);
      });
    }
  }

  void _showInviteOptions(Map<String, String> contact) {
    final name = contact['name'] ?? "Friend";
    final phone = contact['phone'] ?? "";

    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Invite $name",
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 20),
                ListTile(
                  leading: const CircleAvatar(
                    backgroundColor: Colors.green,
                    child: Icon(Icons.phone_android, color: Colors.white),
                  ),
                  title: const Text("Invite via SMS"),
                  onTap: () {
                    Navigator.pop(context);
                    _inviteSMS(phone);
                  },
                ),
                ListTile(
                  leading: const CircleAvatar(
                    backgroundColor: Color(0xFF25D366),
                    child: Icon(Icons.chat, color: Colors.white),
                  ),
                  title: const Text("Invite via WhatsApp"),
                  onTap: () {
                    Navigator.pop(context);
                    _inviteWhatsApp(phone);
                  },
                ),
                ListTile(
                  leading: const CircleAvatar(
                    backgroundColor: LColors.teal,
                    child: Icon(Icons.share, color: Colors.white),
                  ),
                  title: const Text("Share Invite Link"),
                  onTap: () {
                    Navigator.pop(context);
                    _shareInviteLink();
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _inviteSMS(String phone) async {
    final cleanPhone = phone.replaceAll(RegExp(r'\D'), '');
    final Uri url = Uri.parse("sms:$cleanPhone?body=Join me on NexSpace and discover professionals nearby. https://nexspace.com/join");
    if (await canLaunchUrl(url)) {
      await launchUrl(url);
      AnalyticsService.logEvent(name: 'invite_sent', parameters: {'type': 'sms'});
    } else {
      _showSnackBar("Could not launch SMS app");
    }
  }

  void _inviteWhatsApp(String phone) async {
    final cleanPhone = phone.replaceAll(RegExp(r'\D'), '');
    final Uri url = Uri.parse("https://wa.me/$cleanPhone?text=Join me on NexSpace and discover professionals nearby. https://nexspace.com/join");
    if (await canLaunchUrl(url)) {
      await launchUrl(url);
      AnalyticsService.logEvent(name: 'invite_sent', parameters: {'type': 'whatsapp'});
    } else {
      _showSnackBar("Could not launch WhatsApp");
    }
  }

  void _shareInviteLink() {
    Share.share("Join me on NexSpace and discover professionals nearby. Download the app here: https://nexspace.com/join");
    AnalyticsService.logEvent(name: 'invite_sent', parameters: {'type': 'link'});
  }

  void _showSnackBar(String msg) {
    SnackbarHelper.showInfo(context, msg);
  }

  Widget _buildStepUI() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 140,
              height: 140,
              decoration: BoxDecoration(
                color: LColors.tealBg,
                shape: BoxShape.circle,
                border: Border.all(color: LColors.tealBorder, width: 2),
              ),
              child: Center(
                child: _currentStep == 2 && _progressValue == 1.0
                    ? const Icon(Icons.check_circle, size: 70, color: LColors.teal)
                    : const CircularProgressIndicator(color: LColors.teal),
              ),
            ),
            const SizedBox(height: 40),
            Text(
              "Step $_currentStep of 3",
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: LColors.teal),
            ),
            const SizedBox(height: 12),
            Text(
              _currentStep == 1 ? "Find Contacts" : "Matching Contacts",
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: LColors.tealDark,
                  ),
            ),
            const SizedBox(height: 16),
            Text(
              _progressText,
              textAlign: TextAlign.center,
              style: const TextStyle(color: LColors.textSecondary, fontSize: 15),
            ),
            const SizedBox(height: 32),
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: LinearProgressIndicator(
                value: _progressValue,
                minHeight: 8,
                backgroundColor: LColors.tealBg,
                valueColor: const AlwaysStoppedAnimation<Color>(LColors.teal),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorUI() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline_rounded, size: 80, color: Colors.redAccent),
            const SizedBox(height: 24),
            Text(
              "An Error Occurred",
              style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Text(
              _errorMessage ?? "Unknown error",
              textAlign: TextAlign.center,
              style: const TextStyle(color: LColors.textSecondary),
            ),
            const SizedBox(height: 32),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: LColors.teal,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(50)),
              ),
              onPressed: _startScanAndMatch,
              child: const Text("Try Again", style: TextStyle(fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterChips() {
    final filters = ["All", "NexSpace Users", "Already Connected", "Pending Requests", "Invite Friends"];
    return SizedBox(
      height: 44,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: filters.length,
        itemBuilder: (context, index) {
          final filter = filters[index];
          final isSelected = _selectedFilter == filter;
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: FilterChip(
              label: Text(
                filter,
                style: TextStyle(
                  color: isSelected ? Colors.white : LColors.textSecondary,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                ),
              ),
              selected: isSelected,
              onSelected: (selected) {
                setState(() {
                  _selectedFilter = filter;
                });
                _applyFilterAndSearch();
              },
              backgroundColor: Theme.of(context).brightness == Brightness.dark
                  ? const Color(0xFF1E2D3A)
                  : LColors.chipBg,
              selectedColor: LColors.teal,
              checkmarkColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(50),
                side: BorderSide(
                  color: isSelected ? Colors.transparent : LColors.tealBorder,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildListItem(dynamic item) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    if (item is BrowseUser) {
      // NexSpace User Card
      final isActionLoading = _actionLoadingIds.contains(item.profileId);
      return Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF1E2D3A) : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: isDark ? Colors.white12 : LColors.tealBorder),
          boxShadow: LShadows.subtle,
        ),
        child: InkWell(
          onTap: () {
            if (item.profileId != null) {
              Navigator.pushNamed(
                context,
                UserProfilePage.profilePageRoute,
                arguments: {'profileId': item.profileId.toString()},
              );
            }
          },
          child: Row(
            children: [
              CircleAvatar(
                radius: 26,
                backgroundColor: LColors.tealBg,
                backgroundImage: (item.profilePic != null && item.profilePic!.isNotEmpty)
                    ? CachedNetworkImageProvider(item.profilePic!)
                    : null,
                child: (item.profilePic == null || item.profilePic!.isEmpty)
                    ? Text(
                        _initials(item.name ?? ""),
                        style: const TextStyle(
                          color: LColors.tealDark,
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                        ),
                      )
                    : null,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.name ?? "",
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                        color: isDark ? Colors.white : LColors.tealDark,
                      ),
                    ),
                    if (item.contactName != null && item.contactName != item.name) ...[
                      const SizedBox(height: 2),
                      Text(
                        "As: ${item.contactName}",
                        style: const TextStyle(fontSize: 12, color: LColors.textSecondary),
                      ),
                    ],
                    const SizedBox(height: 4),
                    Text(
                      [
                        if (item.currentRole != null && item.currentRole!.isNotEmpty) item.currentRole,
                        if (item.companyName != null && item.companyName!.isNotEmpty) item.companyName,
                      ].join(" @ "),
                      style: const TextStyle(fontSize: 12, color: LColors.textSecondary),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (item.mutualConnections != null && item.mutualConnections! > 0) ...[
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          const Icon(Icons.people_outline, size: 14, color: LColors.teal),
                          const SizedBox(width: 4),
                          Text(
                            "${item.mutualConnections} mutual connections",
                            style: const TextStyle(fontSize: 11, color: LColors.teal, fontWeight: FontWeight.w500),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 8),
              _buildConnectionButton(item, isActionLoading),
            ],
          ),
        ),
      );
    } else {
      // Non-User Card
      final name = item['name'] ?? "Unknown";
      final phone = item['phone'] ?? "";
      return Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF1E2D3A) : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: isDark ? Colors.white12 : LColors.tealBorder),
          boxShadow: LShadows.subtle,
        ),
        child: Row(
          children: [
            CircleAvatar(
              radius: 26,
              backgroundColor: LColors.tealBg,
              child: Text(
                _initials(name),
                style: const TextStyle(color: LColors.textSecondary, fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                      color: isDark ? Colors.white : LColors.tealDark,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _formatPhone(phone),
                    style: const TextStyle(fontSize: 12, color: LColors.textSecondary),
                  ),
                ],
              ),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: isDark ? Colors.teal.shade800 : LColors.tealBg,
                foregroundColor: isDark ? Colors.white : LColors.teal,
                elevation: 0,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              ),
              onPressed: () => _showInviteOptions(item),
              child: const Text("Invite", style: TextStyle(fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      );
    }
  }

  Widget _buildConnectionButton(BrowseUser user, bool isLoading) {
    if (isLoading) {
      return const SizedBox(
        width: 24,
        height: 24,
        child: CircularProgressIndicator(strokeWidth: 2, color: LColors.teal),
      );
    }

    switch (user.connectionStatus) {
      case 'accepted':
        return ElevatedButton.icon(
          style: ElevatedButton.styleFrom(
            backgroundColor: LColors.teal,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          ),
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => ChattingPage(
                  proPic: user.profilePic ?? "",
                  otherUserId: (user.profileId ?? "").toString(),
                  resiverUseremail: "",
                  receiverName: user.name ?? "",
                ),
              ),
            );
          },
          icon: const Icon(Icons.chat_bubble_outline, size: 14),
          label: const Text("Message", style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
        );
      case 'pending':
        return OutlinedButton(
          style: OutlinedButton.styleFrom(
            foregroundColor: Colors.grey,
            side: const BorderSide(color: Colors.grey),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          ),
          onPressed: null,
          child: const Text("Pending", style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
        );
      case 'received':
        return ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: LColors.teal,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          ),
          onPressed: () => _acceptRequest(user),
          child: const Text("Accept", style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
        );
      default:
        return ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: LColors.teal,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          ),
          onPressed: () => _connectUser(user),
          child: const Text("Connect", style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
        );
    }
  }

  Widget _buildEmptyState() {
    String message = "No contacts found.";
    if (_selectedFilter == "NexSpace Users") {
      message = "None of your contacts are currently using NexSpace.";
    } else if (_selectedFilter == "Already Connected") {
      message = "You have not connected with any contact yet.";
    } else if (_selectedFilter == "Pending Requests") {
      message = "No pending connection requests found.";
    } else if (_selectedFilter == "Invite Friends") {
      message = "All of your contacts are already using NexSpace!";
    } else if (_searchController.text.isNotEmpty) {
      message = "No results matching '${_searchController.text}'.";
    }

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 60, horizontal: 40),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.search_off_rounded, size: 70, color: Colors.grey),
          const SizedBox(height: 16),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(color: LColors.textSecondary, fontSize: 15),
          ),
        ],
      ),
    );
  }

  Widget _buildLoadedUI() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Search field
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
          child: Container(
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF1E2D3A) : LColors.chipBg,
              borderRadius: BorderRadius.circular(50),
              border: Border.all(color: isDark ? Colors.white10 : LColors.tealBorder),
            ),
            child: TextField(
              controller: _searchController,
              onChanged: (_) => _applyFilterAndSearch(),
              style: TextStyle(color: isDark ? Colors.white : LColors.textPrimary),
              decoration: InputDecoration(
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                isDense: true,
                hintText: "Search by name or number...",
                hintStyle: TextStyle(color: isDark ? Colors.white30 : LColors.textHint),
                prefixIcon: Icon(Icons.search, color: isDark ? Colors.white54 : LColors.teal),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear, size: 18),
                        onPressed: () {
                          _searchController.clear();
                          _applyFilterAndSearch();
                        },
                      )
                    : null,
                border: InputBorder.none,
              ),
            ),
          ),
        ),

        // Filter chips
        _buildFilterChips(),
        const SizedBox(height: 10),

        // Result List
        Expanded(
          child: _filteredList.isEmpty
              ? _buildEmptyState()
              : ListView.builder(
                  padding: const EdgeInsets.only(bottom: 24),
                  itemCount: _filteredList.length,
                  itemBuilder: (context, index) {
                    return _buildListItem(_filteredList[index]);
                  },
                ),
        ),

        // Privacy Text at bottom
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          color: isDark ? const Color(0xFF111E28) : LColors.tealBg,
          child: Text(
            "Your contacts are used only for matching and are never permanently stored.",
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12,
              color: isDark ? Colors.white54 : LColors.textSecondary,
              fontStyle: FontStyle.italic,
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).brightness == Brightness.dark
          ? const Color(0xFF111E28)
          : LColors.background,
      appBar: LAppBar(
        title: "People You Know",
        actions: [
          if (_currentStep == 3 && !_isLoading)
            IconButton(
              icon: const Icon(Icons.refresh),
              onPressed: _startScanAndMatch,
              tooltip: "Refresh Contacts",
            ),
        ],
      ),
      body: SafeArea(
        child: _errorMessage != null
            ? _buildErrorUI()
            : _isLoading
                ? _buildStepUI()
                : _buildLoadedUI(),
      ),
    );
  }
}
