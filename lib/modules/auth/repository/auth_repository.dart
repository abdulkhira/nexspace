import 'package:dio/dio.dart';
import 'package:nexspace/core/config.dart';
import 'package:nexspace/core/network/dio_client.dart';

class AuthRepository {
  final DioClient _api = DioClient();

  /// Social login (Google / Apple) — checks if user exists or needs onboarding.
  /// Returns the raw response map.
  Future<Map<String, dynamic>> socialLogin({required String email}) async {
    final Response response = await _api.post(
      "${Config.baseUrlApi}${Config.socialLogin}",
      data: {"email": email},
    );
    return Map<String, dynamic>.from(response.data);
  }

  /// Standard email + password login.
  Future<Map<String, dynamic>> emailLogin({
    required String email,
    required String password,
    required String ccode,
    required String mobile,
  }) async {
    final Response response = await _api.post(
      "${Config.baseUrlApi}${Config.userLogin}",
      data: {
        "email": email,
        "password": password,
        "ccode": ccode,
        "mobile": mobile,
      },
    );
    return Map<String, dynamic>.from(response.data);
  }

  /// Mobile/OTP check — returns response map.
  Future<Map<String, dynamic>> mobileCheck({required String mobile, required String ccode}) async {
    final Response response = await _api.post(
      "${Config.baseUrlApi}${Config.mobileCheck}",
      data: {"mobile": mobile, "ccode": ccode},
    );
    return Map<String, dynamic>.from(response.data);
  }

  /// Generate OTP.
  Future<Map<String, dynamic>> generateOtp({required String mobile}) async {
    final Response response = await _api.post(
      "${Config.baseUrlApi}${Config.generateOtp}",
      data: {"mobile": mobile},
    );
    return Map<String, dynamic>.from(response.data);
  }

  /// Verify OTP.
  Future<Map<String, dynamic>> verifyOtp({
    required String mobile,
    required String otp,
  }) async {
    final Response response = await _api.post(
      "${Config.baseUrlApi}${Config.verifyOtp}",
      data: {"mobile": mobile, "otp": otp},
    );
    return Map<String, dynamic>.from(response.data);
  }

  /// Forget password.
  Future<Map<String, dynamic>> forgotPassword({required String email}) async {
    final Response response = await _api.post(
      "${Config.baseUrlApi}${Config.forgetPassword}",
      data: {"email": email},
    );
    return Map<String, dynamic>.from(response.data);
  }

  /// Delete account.
  Future<Map<String, dynamic>> deleteAccount({required String uid}) async {
    final Response response = await _api.post(
      "${Config.baseUrlApi}${Config.accDelete}",
      data: {"uid": uid},
    );
    return Map<String, dynamic>.from(response.data);
  }
}
