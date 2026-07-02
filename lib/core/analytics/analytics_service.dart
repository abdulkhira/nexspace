// ignore_for_file: avoid_print

import 'dart:async';

import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:flutter/foundation.dart';

/// Centralized Firebase Analytics service.
///
/// All calls are static and fire-and-forget (wrapped in [unawaited]) so they
/// can never block the UI or throw uncaught exceptions in production.
///
/// Naming rules:
///  • Event names : lowercase, snake_case, ≤ 40 characters
///  • Param names : lowercase, snake_case, ≤ 40 characters
///  • Param values: strings ≤ 100 characters, numbers only
class AnalyticsService {
  AnalyticsService._();

  static final FirebaseAnalytics _analytics = FirebaseAnalytics.instance;

  // ──────────────────────────────────────────────────────────────────────────
  // INTERNAL HELPERS
  // ──────────────────────────────────────────────────────────────────────────

  static void _log(String name, [Map<String, Object>? parameters]) {
    unawaited(
      _analytics.logEvent(name: name, parameters: parameters).catchError((e) {
        if (kDebugMode) print('[Analytics] Error logging "$name": $e');
      }),
    );
  }

  static void logEvent({required String name, Map<String, Object>? parameters}) {
    _log(name, parameters);
  }

  // ──────────────────────────────────────────────────────────────────────────
  // USER IDENTITY
  // ──────────────────────────────────────────────────────────────────────────

  /// Call once after a successful login or signup.
  static void setUser(String userId) {
    unawaited(_analytics.setUserId(id: userId).catchError((e) {
      if (kDebugMode) print('[Analytics] setUser error: $e');
    }));
  }

  /// Call on logout or account deletion.
  static void clearUser() {
    unawaited(_analytics.setUserId(id: null).catchError((_) {}));
  }

  /// Set a user property (for cohort analysis).
  static void setUserProperty(String name, String? value) {
    unawaited(_analytics.setUserProperty(name: name, value: value).catchError((_) {}));
  }

  // ──────────────────────────────────────────────────────────────────────────
  // SCREEN TRACKING
  // ──────────────────────────────────────────────────────────────────────────

  static void logScreenView(String screenName, {String? userId}) {
    unawaited(
      _analytics.logScreenView(
        screenName: screenName,
        screenClass: screenName,
      ).catchError((_) {}),
    );
    _log('screen_view', {
      'screen_name': screenName,
      if (userId != null && userId.isNotEmpty) 'user_id': userId,
      'timestamp_ms': DateTime.now().millisecondsSinceEpoch,
    });
  }

  /// Log the time a user spent on a screen (called from [ScreenTimeMixin]).
  static void logTimeOnScreen(String screenName, int durationSeconds) {
    _log('time_on_screen', {
      'screen_name': screenName,
      'duration_sec': durationSeconds,
    });
  }

  // ──────────────────────────────────────────────────────────────────────────
  // AUTHENTICATION
  // ──────────────────────────────────────────────────────────────────────────

  static void logLogin({String method = 'phone'}) =>
      _log('login', {'method': method});

  static void logSignUp({String method = 'phone'}) =>
      _analytics.logSignUp(signUpMethod: method).catchError((_) {});

  static void logLogout() => _log('logout');

  static void logOtpRequested({String method = 'phone'}) =>
      _log('otp_requested', {'method': method});

  static void logOtpVerified({String method = 'phone'}) =>
      _log('otp_verified', {'method': method});

  static void logForgotPassword() => _log('forgot_password');

  // ──────────────────────────────────────────────────────────────────────────
  // ONBOARDING / PROFILE CREATION
  // ──────────────────────────────────────────────────────────────────────────

  static void logOnboardingStepStarted(int step, String stepName) =>
      _log('onboarding_step_started', {'step': step, 'step_name': stepName});

  static void logOnboardingStepCompleted(int step, String stepName) =>
      _log('onboarding_step_completed', {'step': step, 'step_name': stepName});

  static void logOnboardingCompleted() =>
      _log('onboarding_completed', {'total_steps': 11});

  static void logProfileCreated() => _log('profile_created');

  // ──────────────────────────────────────────────────────────────────────────
  // HOME / DISCOVERY
  // ──────────────────────────────────────────────────────────────────────────

  static void logHomeScreenViewed() => _log('home_screen_viewed');

  static void logProfileCardViewed(String profileId, {int position = 0}) =>
      _log('profile_card_viewed', {
        'profile_id': profileId,
        'position': position,
      });

  static void logProfileCardLiked(String profileId) =>
      _log('profile_card_liked', {'profile_id': profileId});

  static void logProfileCardSkipped(String profileId) =>
      _log('profile_card_skipped', {'profile_id': profileId});

  static void logProfileDetailViewed(String profileId, {String source = 'home'}) =>
      _log('profile_detail_viewed', {
        'profile_id': profileId,
        'source': source,
      });

  static void logMatchCreated(String matchedUserId) =>
      _log('match_created', {'matched_user_id': matchedUserId});

  static void logNoMoreProfilesShown({bool filtersActive = false}) =>
      _log('no_more_profiles_shown', {
        'filters_active': filtersActive ? 1 : 0,
      });

  // ──────────────────────────────────────────────────────────────────────────
  // FILTERS
  // ──────────────────────────────────────────────────────────────────────────

  static void logFilterOpened({String source = 'home'}) =>
      _log('filter_opened', {'source': source});

  static void logFilterApplied({
    double? distanceKm,
    double? ageMin,
    double? ageMax,
    String? gender,
    bool hasIndustry = false,
    bool hasSkills = false,
    bool hasLanguage = false,
  }) =>
      _log('filter_applied', {
        if (distanceKm != null) 'distance_km': distanceKm.round(),
        if (ageMin != null) 'age_min': ageMin.round(),
        if (ageMax != null) 'age_max': ageMax.round(),
        if (gender != null) 'gender': gender,
        'has_industry': hasIndustry ? 1 : 0,
        'has_skills': hasSkills ? 1 : 0,
        'has_language': hasLanguage ? 1 : 0,
      });

  static void logFilterReset() => _log('filter_reset');

  static void logLocationScopeChanged(String scope) =>
      _log('location_scope_changed', {'scope': scope});

  // ──────────────────────────────────────────────────────────────────────────
  // CONNECTIONS
  // ──────────────────────────────────────────────────────────────────────────

  static void logConnectRequestSent(String receiverId, {bool hasNote = false}) =>
      _log('connect_request_sent', {
        'receiver_id': receiverId,
        'has_note': hasNote ? 1 : 0,
      });

  static void logConnectRequestAccepted(String senderId) =>
      _log('connect_request_accepted', {'sender_id': senderId});

  static void logConnectRequestRejected(String senderId) =>
      _log('connect_request_rejected', {'sender_id': senderId});

  static void logConnectionRequestScreenViewed({int pendingCount = 0}) =>
      _log('connection_requests_viewed', {'pending_count': pendingCount});

  // ──────────────────────────────────────────────────────────────────────────
  // CHAT
  // ──────────────────────────────────────────────────────────────────────────

  static void logChatOpened(String chatPartnerId, {String source = 'chat_list'}) =>
      _log('chat_opened', {
        'chat_partner_id': chatPartnerId,
        'source': source,
      });

  static void logMessageSent(String chatPartnerId, {String messageType = 'text'}) =>
      _log('message_sent', {
        'chat_partner_id': chatPartnerId,
        'message_type': messageType,
      });

  static void logChatListViewed() => _log('chat_list_viewed');

  // ──────────────────────────────────────────────────────────────────────────
  // PROFILE
  // ──────────────────────────────────────────────────────────────────────────

  static void logOwnProfileViewed() => _log('own_profile_viewed');

  static void logProfileEditStarted() => _log('profile_edit_started');

  static void logProfileEditSaved({int fieldsUpdated = 0}) =>
      _log('profile_edit_saved', {'fields_updated': fieldsUpdated});

  static void logProfilePictureUpdated() => _log('profile_picture_updated');

  // ──────────────────────────────────────────────────────────────────────────
  // SEARCH
  // ──────────────────────────────────────────────────────────────────────────

  static void logSearchPerformed(String keyword, {int resultCount = 0}) =>
      _log('search_performed', {
        'keyword_length': keyword.length,
        'result_count': resultCount,
      });

  static void logSearchResultTapped(String profileId, {int position = 0}) =>
      _log('search_result_tapped', {
        'profile_id': profileId,
        'position': position,
      });

  static void logRecentSearchCleared() => _log('recent_search_cleared');

  // ──────────────────────────────────────────────────────────────────────────
  // WISHLIST (FAVOURITES)
  // ──────────────────────────────────────────────────────────────────────────

  static void logProfileWishlisted(String profileId) =>
      _log('profile_wishlisted', {'profile_id': profileId});

  static void logProfileUnwishlisted(String profileId) =>
      _log('profile_unwishlisted', {'profile_id': profileId});

  static void logWishlistScreenViewed({int itemCount = 0}) =>
      _log('wishlist_screen_viewed', {'item_count': itemCount});

  // ──────────────────────────────────────────────────────────────────────────
  // MAP
  // ──────────────────────────────────────────────────────────────────────────

  static void logMapScreenViewed() => _log('map_screen_viewed');

  static void logMapUserTapped(String profileId) =>
      _log('map_user_tapped', {'profile_id': profileId});

  static void logVisibilityToggled(String status, {int? durationMinutes}) =>
      _log('visibility_toggled', {
        'status': status,
        if (durationMinutes != null) 'duration_minutes': durationMinutes,
      });

  // ──────────────────────────────────────────────────────────────────────────
  // EVENTS (PROFESSIONAL EVENTS)
  // ──────────────────────────────────────────────────────────────────────────

  static void logEventsScreenViewed() => _log('events_screen_viewed');

  static void logEventDetailViewed(String eventId, {String category = ''}) =>
      _log('event_detail_viewed', {
        'event_id': eventId,
        'category': category,
      });

  static void logEventJoined(String eventId, {bool isPaid = false}) =>
      _log('event_joined', {
        'event_id': eventId,
        'is_paid': isPaid ? 1 : 0,
      });

  static void logEventCreated({String category = '', bool isPaid = false}) =>
      _log('event_created', {
        'category': category,
        'is_paid': isPaid ? 1 : 0,
      });

  // ──────────────────────────────────────────────────────────────────────────
  // LESHLETS / BROWSE
  // ──────────────────────────────────────────────────────────────────────────

  static void logBrowseScreenViewed() => _log('browse_screen_viewed');

  static void logBrowseProfileViewed(String profileId) =>
      _log('browse_profile_viewed', {'profile_id': profileId});

  // ──────────────────────────────────────────────────────────────────────────
  // PREMIUM / SUBSCRIPTION
  // ──────────────────────────────────────────────────────────────────────────

  static void logPremiumScreenViewed({String source = 'direct'}) =>
      _log('premium_screen_viewed', {'source': source});

  static void logSubscriptionPlanSelected(String planId, {double price = 0}) =>
      _log('subscription_plan_selected', {
        'plan_id': planId,
        'price': price,
      });

  static void logSubscriptionPurchaseInitiated(String planId, {double price = 0}) =>
      _log('subscription_purchase_init', {
        'plan_id': planId,
        'price': price,
      });

  static void logSubscriptionPurchaseCompleted(String planId, {double price = 0}) {
    _log('subscription_purchase_done', {
      'plan_id': planId,
      'price': price,
    });
    unawaited(_analytics.logPurchase(
      currency: 'INR',
      value: price,
      items: [AnalyticsEventItem(itemId: planId, itemName: 'Subscription Plan')],
    ).catchError((_) {}));
  }

  static void logBoostProfileTapped(String duration) =>
      _log('boost_profile_tapped', {'duration': duration});

  static void logProfileBoosted(String duration) =>
      _log('profile_boosted', {'duration': duration});

  static void logWhoViewedMeTapped() => _log('who_viewed_me_tapped');

  // ──────────────────────────────────────────────────────────────────────────
  // SETTINGS
  // ──────────────────────────────────────────────────────────────────────────

  static void logSettingsScreenViewed() => _log('settings_screen_viewed');

  static void logThemeChanged(String theme) =>
      _log('theme_changed', {'theme': theme});

  static void logLanguageChanged(String language) =>
      _log('language_changed', {'language': language});

  static void logNotificationSettingChanged(String type, {bool enabled = true}) =>
      _log('notification_setting_changed', {
        'type': type,
        'enabled': enabled ? 1 : 0,
      });

  static void logAccountDeleted() => _log('account_deleted');

  static void logBlockListViewed() => _log('block_list_viewed');

  static void logUserBlocked(String targetId) =>
      _log('user_blocked', {'target_id': targetId});

  static void logUserReported(String targetId, {String reason = ''}) =>
      _log('user_reported', {
        'target_id': targetId,
        'reason': reason,
      });

  // ──────────────────────────────────────────────────────────────────────────
  // NAVIGATION / DRAWER
  // ──────────────────────────────────────────────────────────────────────────

  static void logDrawerOpened() => _log('drawer_opened');

  static void logTabSwitched(String tabName, int tabIndex) =>
      _log('tab_switched', {
        'tab_name': tabName,
        'tab_index': tabIndex,
      });

  static void logInviteFriendsTapped() => _log('invite_friends_tapped');

  // ──────────────────────────────────────────────────────────────────────────
  // QR
  // ──────────────────────────────────────────────────────────────────────────

  static void logQrCodeViewed() => _log('qr_code_viewed');

  static void logQrScanned({bool success = true}) =>
      _log('qr_scanned', {'success': success ? 1 : 0});

  static void logSpaceQrScanAttempt(String userId) =>
      _log('space_qr_scan_attempt', {'user_id': userId});

  static void logSpaceQrScanSuccess(String userId, String spaceId) =>
      _log('space_qr_scan_success', {'user_id': userId, 'space_id': spaceId});

  static void logSpaceQrScanFailure(String userId, String errorReason) =>
      _log('space_qr_scan_failure', {'user_id': userId, 'error_reason': errorReason});

  static void logSpaceOpenedFromQr(String userId, String spaceId) =>
      _log('space_opened_from_qr', {'user_id': userId, 'space_id': spaceId});

  static void logSpaceEnteredFromQr(String userId, String spaceId) =>
      _log('space_entered_from_qr', {'user_id': userId, 'space_id': spaceId});

  // ──────────────────────────────────────────────────────────────────────────
  // SPACES / MISC CTAs
  // ──────────────────────────────────────────────────────────────────────────

  static void logSpacesScreenViewed() => _log('spaces_screen_viewed');

  static void logSpaceDetailViewed(String spaceId) =>
      _log('space_detail_viewed', {'space_id': spaceId});

  static void logSpaceCheckedIn(String spaceId, String visitStatus) =>
      _log('space_checked_in', {'space_id': spaceId, 'visit_status': visitStatus});

  static void logContactSupportTapped() => _log('contact_support_tapped');

  static void logFaqScreenViewed() => _log('faq_screen_viewed');

  static void logSkippedProfilesViewed() => _log('skipped_profiles_viewed');
}
