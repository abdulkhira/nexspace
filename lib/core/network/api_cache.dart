import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Per-endpoint TTL configuration (in seconds).
const Map<String, int> _ttlMap = {
  '/api/home_data': 300,           // 5 min — swipe feed
  '/api/browse_users': 300,        // 5 min — nexspaces explore
  '/api/browse_events': 300,       // 5 min — events
  '/api/u_notification_list': 60,  // 1 min — notifications
  '/api/search_users': 120,        // 2 min — search
  '/api/wishlist_list': 300,       // 5 min — favourites
  '/api/connection/list': 300,     // 5 min — connection requests
  '/api/like_me': 300,             // 5 min — who liked me
  '/api/favourite': 300,           // 5 min — swipe favourites tab
  '/api/passed': 300,              // 5 min — passed tab
  '/api/new_match': 300,           // 5 min — new matches
  '/api/user_info': 3600,          // 1 hr — other user profile
  '/api/profile_info': 3600,       // 1 hr — own profile
  '/api/nearby_users': 120,        // 2 min — map pins
};

const int _defaultTtl = 300; // 5 min fallback
const String _prefix = 'swr_';

class ApiCache {
  /// Build a cache key from the endpoint path and params (uid excluded).
  static String _buildKey(String endpoint, Map<String, dynamic>? params) {
    final filtered = Map<String, dynamic>.from(params ?? {})..remove('uid');
    final sorted = Map.fromEntries(
      filtered.entries.toList()..sort((a, b) => a.key.compareTo(b.key)),
    );
    final raw = '$endpoint|${jsonEncode(sorted)}';
    return _prefix + md5.convert(utf8.encode(raw)).toString();
  }

  static int _ttlFor(String endpoint) {
    for (final entry in _ttlMap.entries) {
      if (endpoint.endsWith(entry.key) || endpoint.contains(entry.key)) {
        return entry.value;
      }
    }
    return _defaultTtl;
  }

  /// Returns cached data. Pass [ignoreExpiry] = true to get stale data.
  static Future<Map<String, dynamic>?> get(
    String endpoint,
    Map<String, dynamic>? params, {
    bool ignoreExpiry = false,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final key = _buildKey(endpoint, params);
    final raw = prefs.getString(key);
    if (raw == null) return null;

    try {
      final wrapper = jsonDecode(raw) as Map<String, dynamic>;
      final ts = wrapper['ts'] as int? ?? 0;
      final data = wrapper['data'] as Map<String, dynamic>;

      if (!ignoreExpiry) {
        final ttl = _ttlFor(endpoint);
        final age = DateTime.now().millisecondsSinceEpoch ~/ 1000 - ts;
        if (age > ttl) return null;
      }
      return data;
    } catch (_) {
      return null;
    }
  }

  /// Store [data] for this endpoint + params.
  static Future<void> set(
    String endpoint,
    Map<String, dynamic>? params,
    Map<String, dynamic> data,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    final key = _buildKey(endpoint, params);
    final wrapper = {
      'ts': DateTime.now().millisecondsSinceEpoch ~/ 1000,
      'data': data,
    };
    await prefs.setString(key, jsonEncode(wrapper));
  }

  /// Remove cached data for a specific endpoint (and optional params).
  /// If [params] is null, removes ALL keys that match the endpoint pattern.
  static Future<void> invalidate(String endpoint, [Map<String, dynamic>? params]) async {
    final prefs = await SharedPreferences.getInstance();
    if (params != null) {
      await prefs.remove(_buildKey(endpoint, params));
    } else {
      // Remove every key whose stored endpoint matches
      final all = prefs.getKeys().where((k) => k.startsWith(_prefix));
      for (final k in all) {
        final raw = prefs.getString(k);
        if (raw != null && raw.contains(endpoint.replaceAll('/api/', ''))) {
          await prefs.remove(k);
        }
      }
    }
  }

  /// Wipe all SWR cache entries (call on logout).
  static Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    final keys = prefs.getKeys().where((k) => k.startsWith(_prefix)).toList();
    for (final k in keys) {
      await prefs.remove(k);
    }
  }
}
