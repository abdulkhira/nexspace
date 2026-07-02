import 'dart:convert';
import 'dart:typed_data';
import 'package:shared_preferences/shared_preferences.dart';

/// Service for persisting onboarding progress locally
class OnboardingPersistenceService {
  static const String _keyPrefix = 'onboarding_';
  static const String _stepKey = '${_keyPrefix}current_step';
  static const String _dataKey = '${_keyPrefix}data';
  static const String _imagesKey = '${_keyPrefix}images';
  static const String _sessionKey = '${_keyPrefix}session';
  static const String _mobileKey = '${_keyPrefix}mobile';
  static const String _timestampKey = '${_keyPrefix}timestamp';

  /// Save current step
  static Future<void> saveCurrentStep(int step) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_stepKey, step);
    await prefs.setInt(_timestampKey, DateTime.now().millisecondsSinceEpoch);
  }

  /// Get saved current step
  static Future<int> getCurrentStep() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_stepKey) ?? 0;
  }

  /// Save onboarding form data
  static Future<void> saveStepData(int step, Map<String, dynamic> data) async {
    final prefs = await SharedPreferences.getInstance();
    final existingData = await getAllStepData();
    existingData['step_$step'] = data;
    await prefs.setString(_dataKey, jsonEncode(existingData));
  }

  /// Get saved form data for a specific step
  static Future<Map<String, dynamic>> getStepData(int step) async {
    final allData = await getAllStepData();
    return Map<String, dynamic>.from(allData['step_$step'] ?? {});
  }

  /// Get all saved step data
  static Future<Map<String, dynamic>> getAllStepData() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonStr = prefs.getString(_dataKey);
    if (jsonStr == null) return {};
    try {
      return Map<String, dynamic>.from(jsonDecode(jsonStr));
    } catch (e) {
      return {};
    }
  }

  /// Save profile image as base64
  static Future<void> saveProfileImage(Uint8List imageBytes) async {
    final prefs = await SharedPreferences.getInstance();
    final base64String = base64Encode(imageBytes);
    await prefs.setString(_imagesKey, base64String);
  }

  /// Get saved profile image
  static Future<Uint8List?> getProfileImage() async {
    final prefs = await SharedPreferences.getInstance();
    final base64String = prefs.getString(_imagesKey);
    if (base64String == null) return null;
    try {
      return base64Decode(base64String);
    } catch (e) {
      return null;
    }
  }

  /// Save mobile number for session tracking
  static Future<void> saveMobileNumber(String mobile) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_mobileKey, mobile);
  }

  /// Get saved mobile number
  static Future<String?> getMobileNumber() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_mobileKey);
  }

  /// Check if incomplete onboarding exists
  static Future<bool> hasIncompleteOnboarding() async {
    final prefs = await SharedPreferences.getInstance();
    final step = prefs.getInt(_stepKey);
    final mobile = prefs.getString(_mobileKey);
    // Consider incomplete if step > 0 (started) and < 9 (not completed)
    return step != null && step > 0 && step < 9 && mobile != null;
  }

  /// Get onboarding progress info
  static Future<Map<String, dynamic>> getProgressInfo() async {
    final prefs = await SharedPreferences.getInstance();
    final step = prefs.getInt(_stepKey) ?? 0;
    final mobile = prefs.getString(_mobileKey);
    final timestamp = prefs.getInt(_timestampKey);
    
    return {
      'hasIncomplete': await hasIncompleteOnboarding(),
      'currentStep': step,
      'mobile': mobile,
      'lastUpdated': timestamp != null 
          ? DateTime.fromMillisecondsSinceEpoch(timestamp)
          : null,
    };
  }

  /// Clear all onboarding data
  static Future<void> clearAllData() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_stepKey);
    await prefs.remove(_dataKey);
    await prefs.remove(_imagesKey);
    await prefs.remove(_sessionKey);
    await prefs.remove(_mobileKey);
    await prefs.remove(_timestampKey);
  }

  /// Clear only from specific step onwards (for restart)
  static Future<void> clearFromStep(int step) async {
    final prefs = await SharedPreferences.getInstance();
    final allData = await getAllStepData();
    
    // Remove data for steps >= given step
    for (int i = step; i <= 9; i++) {
      allData.remove('step_$i');
    }
    
    await prefs.setString(_dataKey, jsonEncode(allData));
    await prefs.setInt(_stepKey, step - 1);
  }
}
