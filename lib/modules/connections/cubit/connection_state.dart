import 'package:freezed_annotation/freezed_annotation.dart';

part 'connection_state.freezed.dart';

@freezed
class ConnectState with _$ConnectState {
  const factory ConnectState.initial()                                      = ConnectInitial;
  const factory ConnectState.loading()                                      = ConnectLoading;
  const factory ConnectState.complete({required List<dynamic> data})        = ConnectComplete;
  const factory ConnectState.error({required String message})               = ConnectError;
}
