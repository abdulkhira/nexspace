import 'package:flutter/material.dart';
import 'package:nexspace/core/app_design_system.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:nexspace/core/analytics/analytics_service.dart';
import 'package:nexspace/core/analytics/screen_time_mixin.dart';

class QrCodeScreen extends StatefulWidget {
  static const String route = "/qrCodeScreen";

  final String qrData;
  final String title;

  const QrCodeScreen({super.key, required this.qrData, required this.title});

  @override
  State<QrCodeScreen> createState() => _QrCodeScreenState();
}

class _QrCodeScreenState extends State<QrCodeScreen> with ScreenTimeMixin {
  @override
  String get analyticsScreenName => 'qr_code_screen';

  @override
  void initState() {
    super.initState();
    AnalyticsService.logQrCodeViewed();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: LAppBar(title: widget.title),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(color: Colors.black.withOpacity(0.08), blurRadius: 20, offset: const Offset(0, 4)),
                ],
              ),
              child: QrImageView(
                data: widget.qrData,
                version: QrVersions.auto,
                size: 250,
                eyeStyle: QrEyeStyle(eyeShape: QrEyeShape.square, color: LColors.teal),
                dataModuleStyle: QrDataModuleStyle(dataModuleShape: QrDataModuleShape.square, color: LColors.teal),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              "Show this QR code at check-in",
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: LColors.textSecondary,
                    fontWeight: FontWeight.w500,
                  ),
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: BoxDecoration(
                color: LColors.tealBg,
                borderRadius: BorderRadius.circular(8),
              ),
              child: SelectableText(
                widget.qrData,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: LColors.teal,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 1.2,
                    ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
