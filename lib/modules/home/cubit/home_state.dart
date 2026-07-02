import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:nexspace/modules/home/model/home_data.dart';

part 'home_state.freezed.dart';

@freezed
class HomeState with _$HomeState {
  const factory HomeState.initial()                           = HomeInitial;
  const factory HomeState.loading()                          = HomeLoading;
  const factory HomeState.complete({required HomeData data}) = HomeComplete;
  const factory HomeState.error({required String message})   = HomeError;
}
