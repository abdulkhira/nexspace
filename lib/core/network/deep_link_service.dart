import 'dart:async';
import 'dart:developer';
import 'package:app_links/app_links.dart';
import 'package:nexspace/core/config.dart';
import 'package:nexspace/core/network/dio_client.dart';
import 'package:nexspace/main.dart';
import 'package:nexspace/modules/spaces/screens/space_detail_screen.dart';

class DeepLinkService {
  static final DeepLinkService _instance = DeepLinkService._internal();
  factory DeepLinkService() => _instance;
  DeepLinkService._internal();

  final _appLinks = AppLinks();
  StreamSubscription<Uri>? _linkSubscription;
  final DioClient _api = DioClient();
  bool _isInitialized = false;

  Future<void> init() async {
    if (_isInitialized) return;
    _isInitialized = true;

    log("Initializing DeepLinkService...", name: "DeepLinkService");

    // Handle cold startup deep links (app opened via link from terminated state)
    try {
      final initialUri = await _appLinks.getInitialLink();
      if (initialUri != null) {
        log("Cold start deep link received: $initialUri", name: "DeepLinkService");
        await handleUri(initialUri);
      }
    } catch (e) {
      log("Error getting initial deep link: $e", name: "DeepLinkService");
    }

    // Handle incoming links when the app is running (background/foreground)
    _linkSubscription = _appLinks.uriLinkStream.listen((uri) async {
      log("Warm start deep link received: $uri", name: "DeepLinkService");
      await handleUri(uri);
    }, onError: (err) {
      log("Error in deep link stream: $err", name: "DeepLinkService");
    });
  }

  Future<void> handleUri(Uri uri) async {
    log("Parsing deep link URI: $uri", name: "DeepLinkService");

    String host = uri.host;
    String path = uri.path;
    String fullPath = "$host$path";

    if (fullPath.contains("join/space/")) {
      final parts = fullPath.split("join/space/");
      if (parts.length > 1) {
        final spaceIdStr = parts[1].split("/").first.split("?").first;
        final spaceId = int.tryParse(spaceIdStr);
        final referralId = uri.queryParameters['referral_id'] ?? '';

        if (spaceId != null) {
          log("Detected space ID: $spaceId, referral ID: $referralId", name: "DeepLinkService");
          await processSpaceAttributionAndRedirect(spaceId, referralId);
        }
      }
    }
  }

  Future<void> processSpaceAttributionAndRedirect(int spaceId, String referralId) async {
    final uid = preferences.uid;

    // Cache the space ID and referral ID locally in preferences
    preferences.pendingSpaceId = spaceId.toString();
    preferences.pendingReferralId = referralId;

    if (uid.isNotEmpty) {
      // User is authenticated, proceed to convert and redirect immediately
      await convertPendingReferralAndRedirect();
    } else {
      log("User is not authenticated. Attribution cached for post-login.", name: "DeepLinkService");
    }
  }

  Future<void> convertPendingReferralAndRedirect() async {
    final uid = preferences.uid;
    final spaceId = preferences.pendingSpaceId;
    final referralId = preferences.pendingReferralId;

    if (uid.isEmpty || spaceId.isEmpty) return;

    log("Converting referral... User: $uid, Space: $spaceId, Referral: $referralId", name: "DeepLinkService");

    try {
      final response = await _api.post(
        "${Config.baseUrlApi}${Config.referralConvert}",
        data: {
          "uid": uid,
          "referral_id": referralId.isNotEmpty ? referralId : null,
          "nexspace_space_id": spaceId,
        },
      );

      if (response.statusCode == 200) {
        log("Referral converted successfully on backend!", name: "DeepLinkService");
      }
    } catch (e) {
      log("Error converting referral: $e", name: "DeepLinkService");
    }

    // Clear stored pending values
    preferences.pendingSpaceId = '';
    preferences.pendingReferralId = '';

    // Push the Space Detail page
    final targetSpaceId = int.tryParse(spaceId);
    if (targetSpaceId != null) {
      if (navigatorKey.currentState != null) {
        log("Redirecting to Space Details screen for Space: $targetSpaceId", name: "DeepLinkService");
        navigatorKey.currentState!.pushNamed(
          SpaceDetailScreen.route,
          arguments: {'spaceId': targetSpaceId},
        );
      } else {
        log("Navigator state not available for redirection.", name: "DeepLinkService");
      }
    }
  }

  Future<void> checkDeferredAttribution() async {
    // If we already have a pending space ID, no need to run deferred detection
    if (preferences.pendingSpaceId.isNotEmpty) {
      if (preferences.uid.isNotEmpty) {
        await convertPendingReferralAndRedirect();
      }
      return;
    }

    log("Checking for deferred deep link attribution...", name: "DeepLinkService");

    try {
      final response = await _api.post(
        "${Config.baseUrlApi}/referral/detect",
      );

      if (response.statusCode == 200 && response.data != null) {
        final data = response.data;
        if (data['Result'] == true && data['data'] != null) {
          final payload = data['data'];
          final spaceId = payload['space_id']?.toString() ?? '';
          final referralId = payload['referral_id']?.toString() ?? '';

          if (spaceId.isNotEmpty) {
            log("Deferred deep link detected! Space: $spaceId, Referral: $referralId", name: "DeepLinkService");
            preferences.pendingSpaceId = spaceId;
            preferences.pendingReferralId = referralId;

            if (preferences.uid.isNotEmpty) {
              await convertPendingReferralAndRedirect();
            }
          }
        }
      }
    } catch (e) {
      log("Deferred deep link detection error (silent): $e", name: "DeepLinkService");
    }
  }

  void dispose() {
    _linkSubscription?.cancel();
  }
}
