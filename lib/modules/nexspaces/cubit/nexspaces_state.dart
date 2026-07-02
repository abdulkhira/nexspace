import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:nexspace/modules/nexspaces/model/browse_user.dart';

part 'nexspaces_state.freezed.dart';

@freezed
class NexSpacesState with _$NexSpacesState {
  const factory NexSpacesState.initial()                                       = NexSpacesInitial;
  const factory NexSpacesState.loading()                                       = NexSpacesLoading;
  const factory NexSpacesState.complete({required BrowseUsersModel data})      = NexSpacesComplete;
  const factory NexSpacesState.error({required String message})                = NexSpacesError;
}
