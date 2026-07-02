import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:nexspace/core/analytics/analytics_service.dart';
import 'package:nexspace/core/config.dart';
import 'package:nexspace/core/app_design_system.dart';
import 'package:nexspace/main.dart';

class BoostProfileScreen extends StatefulWidget {
  static const String route = "/boostProfileScreen";
  const BoostProfileScreen({super.key});

  @override
  State<BoostProfileScreen> createState() => _BoostProfileScreenState();
}

class _BoostProfileScreenState extends State<BoostProfileScreen> {
  bool _isLoading = false;
  String? _message;
  bool _success = false;
  String? _boostedUntil;
  String _selectedDuration = '1h';

  final List<Map<String, String>> _durations = [
    {"key": "30m", "label": "30 min"},
    {"key": "1h", "label": "1 hour"},
    {"key": "3h", "label": "3 hours"},
  ];

  Future<void> _boost() async {
    setState(() {
      _isLoading = true;
      _message = null;
    });
    AnalyticsService.logBoostProfileTapped(_selectedDuration);
    try {
      final response = await dioClient.post(
        "${Config.baseUrlApi}${Config.boostProfile}",
        data: {"uid": preferences.uid, "duration": _selectedDuration},
      );
      if (response.statusCode == 200 && response.data["Result"] == true) {
        _success = true;
        _message = response.data["ResponseMsg"] ?? "Profile boosted!";
        _boostedUntil = response.data["data"]?["boosted_until"] ?? response.data["boosted_until"];
        AnalyticsService.logProfileBoosted(_selectedDuration);
      } else {
        _success = false;
        _message = response.data["ResponseMsg"] ?? "Failed to boost";
      }
    } on DioException catch (e) {
      _success = false;
      _message = e.response?.data?["ResponseMsg"] ?? "Something went wrong";
    } catch (e) {
      _success = false;
      _message = e.toString();
    }
    setState(() => _isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: const LAppBar(title: 'Profile Boost'),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            const SizedBox(height: 40),
            Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  colors: [LColors.teal, LColors.tealDark],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: const Icon(Icons.rocket_launch_rounded, size: 56, color: Colors.white),
            ),
            const SizedBox(height: 32),
            Text(
              "Boost Your Profile",
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).indicatorColor,
                  ),
            ),
            const SizedBox(height: 12),
            Text(
              "Get seen by more people! Boosting puts your profile at the top of discovery for 24 hours.",
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: LColors.textSecondary),
            ),
            const SizedBox(height: 12),
            _featureItem(context, Icons.trending_up, "Higher visibility in search results"),
            _featureItem(context, Icons.people_outline, "Appear first in nearby users"),
            _featureItem(context, Icons.timer_outlined, "Lasts for 24 hours"),
            _featureItem(context, Icons.calendar_today, "1 free boost per week (Premium)"),
            const SizedBox(height: 24),
            Text("Select Duration",
                style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600)),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: _durations.map((d) {
                final selected = _selectedDuration == d["key"];
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  child: ChoiceChip(
                    label: Text(d["label"]!),
                    selected: selected,
                    selectedColor: LColors.teal,
                    labelStyle: TextStyle(
                      color: selected ? Colors.white : LColors.textSecondary,
                      fontWeight: FontWeight.w600,
                    ),
                    onSelected: (_) => setState(() => _selectedDuration = d["key"]!),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 24),
            if (_message != null) ...[
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: _success ? Colors.green.withOpacity(0.1) : Colors.red.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  children: [
                    Icon(
                      _success ? Icons.check_circle : Icons.info_outline,
                      color: _success ? Colors.green : Colors.red,
                      size: 32,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _message!,
                      textAlign: TextAlign.center,
                      style: TextStyle(color: _success ? Colors.green.shade700 : Colors.red.shade700),
                    ),
                    if (_boostedUntil != null) ...[
                      const SizedBox(height: 4),
                      Text(
                        "Active until: $_boostedUntil",
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(color: LColors.textSecondary),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 24),
            ],
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _boost,
                style: ElevatedButton.styleFrom(
                  backgroundColor: LColors.teal,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(100)),
                ),
                child: _isLoading
                    ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                    : const Text("Boost Now", style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _featureItem(BuildContext context, IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Icon(icon, color: LColors.teal, size: 22),
          const SizedBox(width: 12),
          Expanded(
            child: Text(text, style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: LColors.textSecondary)),
          ),
        ],
      ),
    );
  }
}
