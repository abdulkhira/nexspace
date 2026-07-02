import 'package:shared_preferences/shared_preferences.dart';

class Preferences {
  static final Preferences _instance = Preferences._internal();
  late SharedPreferences _prefs;

  factory Preferences() {
    return _instance;
  }

  Preferences._internal();

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  // Setters
  Future<void> setString(String key, String value) async {
    await _prefs.setString(key, value);
  }

  Future<void> setInt(String key, int value) async {
    await _prefs.setInt(key, value);
  }

  Future<void> setBool(String key, bool value) async {
    await _prefs.setBool(key, value);
  }

  Future<void> setDouble(String key, double value) async {
    await _prefs.setDouble(key, value);
  }

  Future<void> setStringList(String key, List<String> value) async {
    await _prefs.setStringList(key, value);
  }

  // Getters
  String getString(String key) {
    return _prefs.getString(key) ?? '';
  }

  String get token => _prefs.getString("token") ?? '';
  set token(String value) => _prefs.setString("token", value);

  String get fcmToken => _prefs.getString("fcmToken") ?? '';
  set fcmToken(String value) => _prefs.setString("fcmToken", value);

  String get uid => _prefs.getString("uid") ?? '';
  set uid(String value) => _prefs.setString("uid", value);

  String get deepLinkBaseUrl => _prefs.getString("deepLinkBaseUrl") ?? 'https://admin.nexspace.com';
  set deepLinkBaseUrl(String value) => _prefs.setString("deepLinkBaseUrl", value);

  String get pendingSpaceId => _prefs.getString("pendingSpaceId") ?? '';
  set pendingSpaceId(String value) => _prefs.setString("pendingSpaceId", value);

  String get pendingReferralId => _prefs.getString("pendingReferralId") ?? '';
  set pendingReferralId(String value) => _prefs.setString("pendingReferralId", value);

  String get recentSearchResults => _prefs.getString("SearchResults") ?? '';
  set recentSearchResults(String value) =>
      _prefs.setString("SearchResults", value);

  bool get isLogin => _prefs.getBool("isLogin") ?? false;
  set isLogin(bool value) => _prefs.setBool("isLogin", value);

  int getInt(String key) {
    return _prefs.getInt(key) ?? 0;
  }

  bool getBool(String key) {
    return _prefs.getBool(key) ?? false;
  }

  double getDouble(String key) {
    return _prefs.getDouble(key) ?? 0.0;
  }

  List<String> getStringList(String key) {
    return _prefs.getStringList(key) ?? [];
  }

  // Remove
  Future<void> remove(String key) async {
    await _prefs.remove(key);
  }

  // Clear all
  Future<void> clear() async {
    await _prefs.clear();
  }
}
