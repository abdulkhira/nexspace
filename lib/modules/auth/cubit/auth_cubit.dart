import 'dart:convert';
import 'dart:math';
import 'package:crypto/crypto.dart';
import 'package:nexspace/modules/auth/cubit/auth_state_old.dart';
import 'package:nexspace/core/network/api_cache.dart';
import 'package:nexspace/core/network/dio_client.dart';
import 'package:nexspace/core/config.dart';
import 'package:nexspace/main.dart';
import 'package:dio/dio.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:provider/provider.dart';
import 'package:nexspace/data/localdatabase.dart';

import 'package:stream_chat_flutter/stream_chat_flutter.dart' hide User;

class AuthCubit extends Cubit<AuthStates> {
  AuthCubit() : super(AuthInitState());
  final DioClient _api = DioClient();
  final GoogleSignIn _googleSignIn = GoogleSignIn(scopes: ['email', 'profile']);

  Future<void> signInWithGoogle(context) async {
    try {
      emit(AuthLoading());
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
      if (googleUser == null) {
        emit(AuthInitState());
        return;
      }
      final GoogleSignInAuthentication googleAuth = await googleUser.authentication;
      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );
      UserCredential userCredential = await FirebaseAuth.instance.signInWithCredential(credential);
      if (userCredential.user != null) {
        await checkUserisValide(user: userCredential.user!, context: context);
      }
    } catch (e) {
      await _googleSignIn.signOut();
      emit(AuthErrorState(e.toString()));
    }
  }

  Future checkUserisValide({required User user, required context}) async {
    try {
      Map body = {"email": user.email};
      Response response = await _api.post("${Config.baseUrlApi}${Config.socialLogin}", data: body);
      if (response.statusCode == 200 && response.data["Result"] == true) {
        emit(AuthUserHomeState(response.data.toString()));
        preferences.uid = response.data["UserLogin"]["id"].toString();
        Preferences.saveUserDetails(response.data);
      } else if (response.data["ResponseCode"] == "201") {
        emit(AuthLoggedInState(user));
      } else {
        emit(AuthErrorState(response.data["ResponseMsg"]));
      }
    } catch (e) {
      emit(AuthErrorState(e.toString()));
      rethrow;
    }
  }

  void signOut() async {
    try {
      await streamChatClient.disconnectUser();
    } catch (e) {
      print('Error disconnecting Stream user: $e');
    }
    await Preferences.clear();
    await ApiCache.clear();
    emit(AuthLogOut());
  }

  String generateNonce([int length = 32]) {
    const charset = '0123456789ABCDEFGHIJKLMNOPQRSTUVXYZabcdefghijklmnopqrstuvwxyz-._';
    final random = Random.secure();
    return List.generate(length, (_) => charset[random.nextInt(charset.length)]).join();
  }

  String sha256ofString(String input) {
    final bytes = utf8.encode(input);
    final digest = sha256.convert(bytes);
    return digest.toString();
  }
}
