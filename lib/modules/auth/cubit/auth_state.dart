import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:nexspace/modules/profile/model/user_model.dart';

part 'auth_state.freezed.dart';

@freezed
class AuthState with _$AuthState {
  const factory AuthState.initial()                                            = AuthInitial;
  const factory AuthState.loading()                                            = AuthLoading;
  const factory AuthState.authenticated({required UserModel user})             = AuthAuthenticated;
  const factory AuthState.unauthenticated()                                    = AuthUnauthenticated;
  const factory AuthState.error({required String message})                     = AuthError;
}
