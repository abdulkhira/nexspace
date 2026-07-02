import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:nexspace/core/config.dart';
import 'package:nexspace/core/app_design_system.dart';
import 'package:nexspace/main.dart';
import 'package:nexspace/presentation/widgets/custom_image.dart';
import 'package:nexspace/core/analytics/analytics_service.dart';
import 'package:nexspace/core/analytics/screen_time_mixin.dart';

class WhoViewedScreen extends StatefulWidget {
  static const String route = "/whoViewedScreen";
  const WhoViewedScreen({super.key});

  @override
  State<WhoViewedScreen> createState() => _WhoViewedScreenState();
}

class _WhoViewedScreenState extends State<WhoViewedScreen> with ScreenTimeMixin {
  @override
  String get analyticsScreenName => 'who_viewed_me_screen';
  bool _isLoading = true;
  List<Map<String, dynamic>> _viewers = [];
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadViewers();
  }

  Future<void> _loadViewers() async {
    setState(() => _isLoading = true);
    try {
      final response = await dioClient.post(
        "${Config.baseUrlApi}${Config.whoViewedProfile}",
        data: {"uid": preferences.uid},
      );
      if (response.statusCode == 200 && response.data["Result"] == true) {
        final list = response.data["Viewers"] as List? ?? [];
        _viewers = list.map<Map<String, dynamic>>((e) => Map<String, dynamic>.from(e)).toList();
        _error = null;
      } else {
        _error = response.data["ResponseMsg"] ?? "Failed to load";
      }
    } on DioException catch (e) {
      _error = e.response?.data?["ResponseMsg"] ?? "Something went wrong";
    } catch (e) {
      _error = e.toString();
    }
    setState(() => _isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: const LAppBar(title: 'Who Viewed Your Profile'),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadViewers,
              color: LColors.teal,
              child: _error != null
                  ? SingleChildScrollView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      child: Container(
                        height: MediaQuery.of(context).size.height - 180,
                        alignment: Alignment.center,
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.lock_outline, size: 64, color: LColors.teal),
                            const SizedBox(height: 16),
                            Text(
                              _error!,
                              textAlign: TextAlign.center,
                              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                                    color: LColors.textSecondary,
                                  ),
                            ),
                            const SizedBox(height: 24),
                            ElevatedButton(
                              onPressed: () {
                                AnalyticsService.logWhoViewedMeTapped();
                                Navigator.pushNamed(context, '/premiumScreen');
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: LColors.teal,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(100)),
                                padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 14),
                              ),
                              child: const Text("Upgrade to Premium", style: TextStyle(color: Colors.white)),
                            ),
                          ],
                        ),
                      ),
                    )
                  : _viewers.isEmpty
                      ? SingleChildScrollView(
                          physics: const AlwaysScrollableScrollPhysics(),
                          child: Container(
                            height: MediaQuery.of(context).size.height - 180,
                            alignment: Alignment.center,
                            child: Text(
                              "No one has viewed your profile yet",
                              style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: LColors.textSecondary),
                            ),
                          ),
                        )
                      : ListView.separated(
                          physics: const AlwaysScrollableScrollPhysics(),
                          padding: const EdgeInsets.all(16),
                          itemCount: _viewers.length,
                          separatorBuilder: (_, __) => const SizedBox(height: 12),
                          itemBuilder: (context, index) {
                            final v = _viewers[index];
                            return _viewerCard(context, v);
                          },
                        ),
            ),
    );
  }

  Widget _viewerCard(BuildContext context, Map<String, dynamic> v) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 8, offset: const Offset(0, 2)),
        ],
      ),
      child: Row(
        children: [
          CustomRoundedImage(
            imageUrl: v["profile_pic"] ?? '',
            radius: 25,
            userName: v["name"] ?? '',
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  v["name"] ?? "Unknown",
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600),
                ),
                if (v["current_role"] != null)
                  Text(
                    "${v["current_role"]}${v["industry"] != null ? " · ${v["industry"]}" : ""}",
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(color: LColors.textSecondary),
                  ),
              ],
            ),
          ),
          if (v["viewed_at"] != null)
            Text(
              _formatTime(v["viewed_at"]),
              style: Theme.of(context).textTheme.bodySmall?.copyWith(color: LColors.textSecondary, fontSize: 11),
            ),
        ],
      ),
    );
  }

  String _formatTime(String dateStr) {
    try {
      final dt = DateTime.parse(dateStr);
      final diff = DateTime.now().difference(dt);
      if (diff.inMinutes < 60) return "${diff.inMinutes}m ago";
      if (diff.inHours < 24) return "${diff.inHours}h ago";
      if (diff.inDays < 7) return "${diff.inDays}d ago";
      return "${dt.day}/${dt.month}/${dt.year}";
    } catch (_) {
      return dateStr;
    }
  }
}
