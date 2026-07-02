import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:nexspace/core/app_design_system.dart';
import 'package:nexspace/core/config.dart';
import 'package:nexspace/core/network/dio_client.dart';
import 'package:nexspace/core/referral_service.dart';
import 'package:nexspace/main.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:nexspace/core/analytics/analytics_service.dart';
import 'package:nexspace/core/analytics/screen_time_mixin.dart';

class QrScannerScreen extends StatefulWidget {
  static const String route = "/qrScannerScreen";
  final String mode;

  const QrScannerScreen({super.key, this.mode = 'checkin'});

  @override
  State<QrScannerScreen> createState() => _QrScannerScreenState();
}

class _QrScannerScreenState extends State<QrScannerScreen> with ScreenTimeMixin {
  @override
  String get analyticsScreenName => 'qr_scanner_screen';

  final MobileScannerController _controller = MobileScannerController();
  final DioClient _api = DioClient();

  bool _isProcessing = false;
  String? _resultMessage;
  bool _resultSuccess = false;
  bool _torchOn = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _onDetect(BarcodeCapture capture) async {
    if (_isProcessing) return;
    final barcode = capture.barcodes.firstOrNull;
    if (barcode == null || barcode.rawValue == null) return;

    setState(() => _isProcessing = true);
    _controller.stop();

    final qrData = barcode.rawValue!;

    if (widget.mode == 'join_space') {
      AnalyticsService.logSpaceQrScanAttempt(preferences.uid);
      try {
        final endpoint = "${Config.baseUrlApi}${Config.spaceDetails}";
        final body = {"uid": preferences.uid, "qr_code": qrData};
        final response = await _api.post(endpoint, data: body);

        if (response.statusCode == 200 && response.data["Result"] == true) {
          final spaceData = response.data["SpaceDetails"];
          final spaceId = spaceData["space_id"]?.toString() ?? "";
          AnalyticsService.logSpaceQrScanSuccess(preferences.uid, spaceId);

          if (mounted) {
            setState(() => _isProcessing = false);
            _showSpaceConfirmationDialog(spaceData);
          }
          return;
        } else {
          final errorMsg = response.data["ResponseMsg"] ?? "Invalid QR Code";
          AnalyticsService.logSpaceQrScanFailure(preferences.uid, errorMsg);
          _resultSuccess = false;
          _resultMessage = "Invalid or expired QR code.";
        }
      } catch (e) {
        AnalyticsService.logSpaceQrScanFailure(preferences.uid, e.toString());
        _resultSuccess = false;
        _resultMessage = "Invalid or expired QR code.";
      }

      if (mounted) {
        setState(() => _isProcessing = false);
        _showResultDialog();
      }
      return;
    }

    // ── NexSpace Space referral QR ──────────────────────────────────────────
    if (qrData.startsWith('nexspace_space:')) {
      final recorded = await ReferralService().recordScan(qrData);
      if (mounted) {
        AnalyticsService.logQrScanned(success: recorded);
        setState(() {
          _resultSuccess = recorded;
          _resultMessage = recorded
              ? 'NexSpace Space scanned! You\'ll be attributed when you sign up.'
              : 'Failed to record referral scan.';
          _isProcessing = false;
        });
        _showResultDialog();
      }
      return;
    }

    // ── Space check-in ─────────────────────────────────────────────
    try {
      final endpoint = "${Config.baseUrlApi}${Config.spaceCheckin}";
      final body = {"uid": preferences.uid, "qr_code": qrData};

      final response = await _api.post(endpoint, data: body);

      if (response.statusCode == 200 && response.data["Result"] == true) {
        AnalyticsService.logQrScanned(success: true);
        _resultSuccess = true;
        _resultMessage = response.data["ResponseMsg"] ?? "Check-in successful!";
      } else {
        AnalyticsService.logQrScanned(success: false);
        _resultSuccess = false;
        _resultMessage = response.data["ResponseMsg"] ?? "Check-in failed";
      }
    } on DioException catch (e) {
      AnalyticsService.logQrScanned(success: false);
      _resultSuccess = false;
      _resultMessage = e.response?.data?["ResponseMsg"] ?? "Network error. Please try again.";
    } catch (e) {
      _resultSuccess = false;
      _resultMessage = "Something went wrong. Please try again.";
    }

    if (mounted) {
      setState(() => _isProcessing = false);
      _showResultDialog();
    }
  }

  void _showSpaceConfirmationDialog(Map<String, dynamic> spaceData) {
    final title = spaceData["title"] ?? "Unnamed Space";
    final spaceType = spaceData["space_type"]?["name"] ?? "Space";
    final banner = spaceData["banner"] as String?;
    final location = spaceData["location"] ?? "";
    final activeUsers = spaceData["current_users_count"] ?? 0;
    final spaceId = spaceData["space_id"] as int? ?? 0;

    final isDark = Theme.of(context).brightness == Brightness.dark;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        backgroundColor: isDark ? const Color(0xFF1E2E3D) : Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        contentPadding: EdgeInsets.zero,
        clipBehavior: Clip.antiAlias,
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Banner or Fallback image
            if (banner != null && banner.isNotEmpty)
              Image.network(
                banner,
                height: 140,
                width: double.infinity,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => _buildBannerFallback(),
              )
            else
              _buildBannerFallback(),
            
            Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Space Type Badge
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: LColors.primary.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(LRadius.pill),
                    ),
                    child: Text(
                      spaceType,
                      style: const TextStyle(
                        color: LColors.primary,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  // Space Title
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: isDark ? Colors.white : LColors.primary,
                      fontFamily: 'Satoshi-Bold',
                    ),
                  ),
                  const SizedBox(height: 16),
                  
                  // Location Row
                  if (location.isNotEmpty)
                    Row(
                      children: [
                        const Icon(Icons.location_on_rounded, size: 16, color: LColors.primary),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            location,
                            style: TextStyle(
                              fontSize: 14,
                              color: isDark ? Colors.white70 : Colors.black87,
                            ),
                          ),
                        ),
                      ],
                    ),
                  
                  const SizedBox(height: 8),
                  
                  // Active Users Row
                  Row(
                    children: [
                      const Icon(Icons.people_alt_rounded, size: 16, color: LColors.primary),
                      const SizedBox(width: 8),
                      Text(
                        "$activeUsers Active Users",
                        style: TextStyle(
                          fontSize: 14,
                          color: isDark ? Colors.white70 : Colors.black87,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  
                  const SizedBox(height: 12),
                  Text(
                    "Would you like to open this Space?",
                    style: TextStyle(
                      fontSize: 13,
                      color: isDark ? Colors.white54 : Colors.black54,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () {
                    Navigator.pop(ctx);
                    _controller.start();
                  },
                  style: OutlinedButton.styleFrom(
                    foregroundColor: LColors.primary,
                    side: const BorderSide(color: LColors.primary),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                  child: const Text('Cancel', style: TextStyle(fontWeight: FontWeight.w700)),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pop(ctx); // Pop Dialog
                    Navigator.pop(context); // Pop QrScannerScreen
                    
                    AnalyticsService.logSpaceOpenedFromQr(preferences.uid, spaceId.toString());
                    
                    Navigator.pushNamed(
                      context,
                      "/spaceDetail",
                      arguments: {
                        'spaceId': spaceId,
                        'qrSource': 'in_app_qr_scan',
                      },
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: LColors.primary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    elevation: 0,
                  ),
                  child: const Text('Open Space', style: TextStyle(fontWeight: FontWeight.w700)),
                ),
              ),
            ],
          ),
        ],
        actionsPadding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
      ),
    );
  }

  Widget _buildBannerFallback() {
    return Container(
      height: 140,
      width: double.infinity,
      color: LColors.primary.withOpacity(0.1),
      child: const Icon(
        Icons.radar_rounded,
        size: 50,
        color: LColors.primary,
      ),
    );
  }

  void _showResultDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        contentPadding: const EdgeInsets.fromLTRB(24, 28, 24, 8),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: (_resultSuccess ? Colors.green : Colors.red).withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                _resultSuccess ? Icons.check_circle_rounded : Icons.error_outline_rounded,
                color: _resultSuccess ? Colors.green : Colors.red,
                size: 56,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              _resultSuccess ? 'Check-in Successful!' : 'Check-in Failed',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: _resultSuccess ? Colors.green.shade700 : Colors.red.shade700,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              _resultMessage ?? "",
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 14, color: Color(0xFF6B7280)),
            ),
            const SizedBox(height: 4),
          ],
        ),
        actions: [
          SizedBox(
            width: double.infinity,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: ElevatedButton(
                onPressed: () {
                  Navigator.pop(context);
                  if (_resultSuccess) {
                    Navigator.pop(context, true);
                  } else {
                    _controller.start();
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: _resultSuccess ? LColors.teal : Colors.red.shade600,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(50)),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  elevation: 0,
                ),
                child: Text(
                  _resultSuccess ? 'Done' : 'Try Again',
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        title: const Text('Scan Space QR', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
        actions: [
          IconButton(
            icon: Icon(_torchOn ? Icons.flash_on_rounded : Icons.flash_off_rounded,
                color: _torchOn ? Colors.amber : Colors.white),
            onPressed: () {
              _controller.toggleTorch();
              setState(() => _torchOn = !_torchOn);
            },
          ),
          IconButton(
            icon: const Icon(Icons.flip_camera_ios_rounded, color: Colors.white),
            onPressed: () => _controller.switchCamera(),
          ),
        ],
      ),
      body: Stack(
        children: [
          MobileScanner(
            controller: _controller,
            onDetect: _onDetect,
          ),
          // ── Scan frame overlay ─────────────────────────────────────────
          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 260,
                  height: 260,
                  decoration: BoxDecoration(
                    border: Border.all(color: LColors.teal, width: 3),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Stack(
                    children: [
                      // Corner accents
                      for (final align in [
                        Alignment.topLeft, Alignment.topRight,
                        Alignment.bottomLeft, Alignment.bottomRight
                      ])
                        Align(
                          alignment: align,
                          child: Container(
                            width: 28, height: 28,
                            decoration: BoxDecoration(
                              border: Border(
                                top: align.y < 0
                                    ? const BorderSide(color: LColors.teal, width: 4)
                                    : BorderSide.none,
                                bottom: align.y > 0
                                    ? const BorderSide(color: LColors.teal, width: 4)
                                    : BorderSide.none,
                                left: align.x < 0
                                    ? const BorderSide(color: LColors.teal, width: 4)
                                    : BorderSide.none,
                                right: align.x > 0
                                    ? const BorderSide(color: LColors.teal, width: 4)
                                    : BorderSide.none,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.55),
                    borderRadius: BorderRadius.circular(30),
                  ),
                  child: Text(
                    'Point camera at the Space QR code',
                    style: TextStyle(color: Colors.white.withOpacity(0.9), fontSize: 14),
                  ),
                ),
              ],
            ),
          ),
          // ── Processing overlay ─────────────────────────────────────────
          if (_isProcessing)
            Container(
              color: Colors.black54,
              child: const Center(
                child: CircularProgressIndicator(color: LColors.teal),
              ),
            ),
        ],
      ),
    );
  }
}
