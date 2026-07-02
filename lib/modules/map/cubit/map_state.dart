import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:nexspace/modules/map/model/map_user.dart';

part 'map_state.freezed.dart';

@freezed
class MapState with _$MapState {
  const factory MapState.initial()                                             = MapInitial;
  const factory MapState.loading()                                             = MapLoading;
  const factory MapState.complete({required MapResponse data})                 = MapComplete;
  const factory MapState.error({required String message})                      = MapError;
}
