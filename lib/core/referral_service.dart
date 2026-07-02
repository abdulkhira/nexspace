import 'package:nexspace/core/config.dart';
import 'package:nexspace/core/network/dio_client.dart';
import 'package:nexspace/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Handles NexSpace Space QR referral attribution.
/// Flow:
///   1. User scans a NexSpace Space QR → [recordScan] saves locally + calls /referral_scan
///   2. User registers → [convertReferral] calls /referral_convert, links user to space
///   3. Home screen reads [pendingAttribution] to show "You joined via X" banner
class ReferralService {
  static final ReferralService _instance = ReferralService._internal();
  factory ReferralService() => _instance;
  ReferralService._internal();

  static const _keySpaceId = 'referral_space_id';
  static const _keySpaceName = 'referral_space_name';
  static const _keyScanTs = 'referral_scan_ts';
  static const _keyConverted = 'referral_converted';
  static const _keyShowBanner = 'referral_show_banner';

  final DioClient _api = DioClient();

  // ─── Read pending referral ────────────────────────────────────────────────
  Future<String?> get pendingSpaceId async =>
      (await SharedPreferences.getInstance()).getString(_keySpaceId);

  Future<String?> get pendingSpaceName async =>
      (await SharedPreferences.getInstance()).getString(_keySpaceName);

  Future<bool> get shouldShowBanner async =>
      (await SharedPreferences.getInstance()).getBool(_keyShowBanner) ?? false;

  Future<void> dismissBanner() async =>
      (await SharedPreferences.getInstance()).setBool(_keyShowBanner, false);

  // ─── Step 1: QR Scan ─────────────────────────────────────────────────────
  /// Call when a NexSpace Space QR is scanned (before or after login).
  /// [qrCode] is the raw QR string, expected format: "nexspace_space:<id>:<name>"
  Future<bool> recordScan(String qrCode) async {
    try {
      final parts = qrCode.split(':');
      if (parts.length < 2 || parts[0] != 'nexspace_space') return false;

      final spaceId = parts[1];
      final spaceName = parts.length > 2 ? Uri.decodeComponent(parts[2]) : 'NexSpace Space';

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_keySpaceId, spaceId);
      await prefs.setString(_keySpaceName, spaceName);
      await prefs.setString(_keyScanTs, DateTime.now().toIso8601String());
      await prefs.setBool(_keyConverted, false);

      // Call /referral_scan (fire-and-forget, uid may not exist yet)
      try {
        await _api.post("${Config.baseUrlApi}${Config.referralScan}", data: {
          "qr_code": spaceId,
          "scan_timestamp": DateTime.now().toIso8601String(),
          "uid": preferences.uid.isNotEmpty ? preferences.uid : null,
        });
      } catch (_) {}

      return true;
    } catch (_) {
      return false;
    }
  }

  // ─── Step 2: Post-registration conversion ────────────────────────────────
  /// Call after successful user registration (reg_user returns Result: true).
  Future<void> convertReferral(String newUid) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final spaceId = prefs.getString(_keySpaceId);
      final converted = prefs.getBool(_keyConverted) ?? false;

      if (spaceId == null || converted) return;

      final response = await _api.post(
        "${Config.baseUrlApi}${Config.referralConvert}",
        data: {
          "uid": newUid,
          "nexspace_space_id": spaceId,
          "scan_timestamp": prefs.getString(_keyScanTs),
          "registration_timestamp": DateTime.now().toIso8601String(),
        },
      );

      if (response.statusCode == 200 && response.data["Result"] == true) {
        await prefs.setBool(_keyConverted, true);
        await prefs.setBool(_keyShowBanner, true);
      }
    } catch (_) {}
  }

  // ─── Clear ────────────────────────────────────────────────────────────────
  Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keySpaceId);
    await prefs.remove(_keySpaceName);
    await prefs.remove(_keyScanTs);
    await prefs.remove(_keyConverted);
    await prefs.remove(_keyShowBanner);
  }
}
