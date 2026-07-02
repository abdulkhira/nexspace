import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:nexspace/modules/profile/model/user_model.dart';

part 'edit_profile_state.freezed.dart';

@freezed
class EditProfileState with _$EditProfileState {
  const factory EditProfileState.initial()                                             = EditProfileInitial;
  const factory EditProfileState.loading()                                             = EditProfileLoading;
  const factory EditProfileState.complete({required UserDataModel data})               = EditProfileComplete;
  const factory EditProfileState.error({required String message})                      = EditProfileError;
}
