import 'package:flutter/material.dart';
import 'package:nexspace/core/analytics/analytics_service.dart';

/// Mixin that automatically tracks how long a user spends on a screen.
///
/// Usage:
/// ```dart
/// class _MyScreenState extends State<MyScreen> with ScreenTimeMixin {
///   @override
///   String get analyticsScreenName => 'my_screen';
/// }
/// ```
///
/// Automatically calls [AnalyticsService.logTimeOnScreen] on [dispose].
mixin ScreenTimeMixin<T extends StatefulWidget> on State<T> {
  DateTime? _screenEnterTime;

  /// Override this in each screen to provide a meaningful name.
  String get analyticsScreenName;

  @override
  void initState() {
    super.initState();
    _screenEnterTime = DateTime.now();
    // Log the screen view immediately on enter
    AnalyticsService.logScreenView(analyticsScreenName);
  }

  @override
  void dispose() {
    if (_screenEnterTime != null) {
      final durationSeconds =
          DateTime.now().difference(_screenEnterTime!).inSeconds;
      if (durationSeconds > 0) {
        AnalyticsService.logTimeOnScreen(analyticsScreenName, durationSeconds);
      }
    }
    super.dispose();
  }
}
