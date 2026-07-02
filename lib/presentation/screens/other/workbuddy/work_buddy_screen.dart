import 'package:flutter/material.dart';
import 'package:nexspace/core/app_design_system.dart';
import 'package:nexspace/core/config.dart';
import 'package:nexspace/core/network/dio_client.dart';
import 'package:nexspace/main.dart';
import 'package:nexspace/presentation/widgets/snackbar_helper.dart';

class WorkBuddyScreen extends StatefulWidget {
  static const String route = '/workBuddyScreen';

  const WorkBuddyScreen({super.key});

  @override
  State<WorkBuddyScreen> createState() => _WorkBuddyScreenState();
}

class _WorkBuddyScreenState extends State<WorkBuddyScreen> {
  final DioClient _api = DioClient();

  bool _modeActive = false;
  bool _isLoading = false;
  bool _loadingNearby = false;
  List<dynamic> _nearby = [];

  String _selectedFocus = 'Deep Work';
  final _focusOptions = ['Deep Work', 'Brainstorming', 'Co-Working', 'Networking', 'Study Session'];

  @override
  void initState() {
    super.initState();
    _fetchNearby();
  }

  Future<void> _fetchNearby() async {
    setState(() => _loadingNearby = true);
    try {
      final res = await _api.post(
        '${Config.baseUrlApi}${Config.workbuddyNearby}',
        data: {'uid': preferences.uid},
      );
      if (res.statusCode == 200 && res.data['Result'] == true) {
        _nearby = res.data['Users'] ?? [];
      }
    } catch (_) {}
    if (mounted) setState(() => _loadingNearby = false);
  }

  Future<void> _toggleMode(bool value) async {
    setState(() => _isLoading = true);
    try {
      await _api.post(
        '${Config.baseUrlApi}${Config.workbuddyToggle}',
        data: {
          'uid': preferences.uid,
          'active': value ? 1 : 0,
          'focus': _selectedFocus,
        },
      );
      setState(() => _modeActive = value);
      if (value) await _fetchNearby();
    } catch (_) {}
    if (mounted) setState(() => _isLoading = false);
  }

  Future<void> _sendBuddyRequest(dynamic userId, String name) async {
    try {
      await _api.post(
        '${Config.baseUrlApi}${Config.workbuddyRequest}',
        data: {'uid': preferences.uid, 'receiver_id': userId},
      );
      if (mounted) {
        SnackbarHelper.showSuccess(context, 'Buddy request sent to $name!');
      }
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: LAppBar(title: 'WorkBuddy Mode'),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          // Header card
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [LColors.teal, LColors.teal.withOpacity(0.75)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.work_outline_rounded, color: Colors.white, size: 28),
                    const SizedBox(width: 10),
                    const Text(
                      'WorkBuddy Mode',
                      style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w800),
                    ),
                    const Spacer(),
                    _isLoading
                        ? const SizedBox(
                            width: 24, height: 24,
                            child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                        : Switch.adaptive(
                            value: _modeActive,
                            onChanged: _toggleMode,
                            activeColor: Colors.white,
                            activeTrackColor: Colors.white.withOpacity(0.4),
                          ),
                  ],
                ),
                const SizedBox(height: 10),
                const Text(
                  'Find nearby professionals to co-work, brainstorm, or study with right now.',
                  style: TextStyle(color: Colors.white, fontSize: 13, height: 1.4),
                ),
                if (_modeActive) ...[
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value: _selectedFocus,
                        dropdownColor: LColors.teal,
                        iconEnabledColor: Colors.white,
                        style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w600),
                        items: _focusOptions.map((f) => DropdownMenuItem(
                          value: f,
                          child: Text(f, style: const TextStyle(color: Colors.white)),
                        )).toList(),
                        onChanged: (val) {
                          if (val != null) setState(() => _selectedFocus = val);
                        },
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),

          const SizedBox(height: 24),

          // Status row
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: _modeActive ? LColors.tealBg : Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      _modeActive ? Icons.radio_button_checked : Icons.radio_button_off,
                      size: 12,
                      color: _modeActive ? LColors.teal : Colors.grey,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      _modeActive ? 'Active — Others can see you' : 'Inactive',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: _modeActive ? LColors.teal : Colors.grey,
                      ),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              if (_modeActive)
                TextButton.icon(
                  onPressed: _fetchNearby,
                  icon: const Icon(Icons.refresh_rounded, size: 16, color: LColors.teal),
                  label: const Text('Refresh', style: TextStyle(fontSize: 12, color: LColors.teal)),
                ),
            ],
          ),

          const SizedBox(height: 16),

          // Nearby WorkBuddies
          LSectionHeader('Nearby WorkBuddies'),
          const SizedBox(height: 12),

          if (_loadingNearby)
            const Center(child: Padding(
              padding: EdgeInsets.all(32),
              child: CircularProgressIndicator(color: LColors.teal),
            ))
          else if (_nearby.isEmpty)
            Container(
              padding: const EdgeInsets.all(32),
              decoration: BoxDecoration(
                color: isDark ? LColors.chipBgDark : LColors.chipBg,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                children: [
                  Icon(Icons.people_outline_rounded, size: 48, color: Colors.grey.shade400),
                  const SizedBox(height: 12),
                  Text(
                    _modeActive
                        ? 'No nearby WorkBuddies right now.\nCheck back later!'
                        : 'Enable WorkBuddy Mode to discover\nnearby professionals.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 14, color: Colors.grey.shade500, height: 1.5),
                  ),
                ],
              ),
            )
          else
            ...(_nearby.map((u) => _BuddyCard(user: u, onRequest: () => _sendBuddyRequest(u['id'], u['name'] ?? '')))),
        ],
      ),
    );
  }
}

class _BuddyCard extends StatefulWidget {
  final Map<String, dynamic> user;
  final VoidCallback onRequest;

  const _BuddyCard({required this.user, required this.onRequest});

  @override
  State<_BuddyCard> createState() => _BuddyCardState();
}

class _BuddyCardState extends State<_BuddyCard> {
  bool _requested = false;

  @override
  Widget build(BuildContext context) {
    final u = widget.user;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isDark ? LColors.chipBgDark : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: isDark ? Colors.white.withOpacity(0.08) : Colors.grey.shade100),
        boxShadow: isDark ? [] : [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 8, offset: const Offset(0, 2))],
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 26,
            backgroundColor: LColors.tealBg,
            backgroundImage: (u['profile_pic'] ?? '').isNotEmpty ? NetworkImage(u['profile_pic']) : null,
            child: (u['profile_pic'] ?? '').isEmpty
                ? Text((u['name'] ?? 'U')[0].toUpperCase(),
                    style: const TextStyle(fontWeight: FontWeight.w700, color: LColors.teal, fontSize: 16))
                : null,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(u['name'] ?? '', style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
              if ((u['current_role'] ?? '').isNotEmpty) ...[
                const SizedBox(height: 2),
                Text(u['current_role'], style: const TextStyle(fontSize: 12, color: LColors.teal, fontWeight: FontWeight.w600)),
              ],
              if ((u['focus'] ?? '').isNotEmpty) ...[
                const SizedBox(height: 4),
                Row(children: [
                  const Icon(Icons.work_outline_rounded, size: 12, color: Color(0xFF9CA3AF)),
                  const SizedBox(width: 4),
                  Text(u['focus'], style: const TextStyle(fontSize: 11, color: Color(0xFF9CA3AF))),
                ]),
              ],
              if (u['distance_km'] != null) ...[
                const SizedBox(height: 2),
                Row(children: [
                  const Icon(Icons.location_on_outlined, size: 12, color: Color(0xFF9CA3AF)),
                  const SizedBox(width: 3),
                  Text('${u['distance_km']} km away', style: const TextStyle(fontSize: 11, color: Color(0xFF9CA3AF))),
                ]),
              ],
            ]),
          ),
          const SizedBox(width: 8),
          GestureDetector(
            onTap: _requested ? null : () {
              widget.onRequest();
              setState(() => _requested = true);
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: _requested ? Colors.green.shade50 : LColors.teal,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                _requested ? 'Sent ✓' : 'Buddy Up',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: _requested ? Colors.green.shade700 : Colors.white,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
