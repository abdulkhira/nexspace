import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:nexspace/modules/notifications/model/notification_model.dart';

part 'notifications_state.freezed.dart';

@freezed
class NotificationsState with _$NotificationsState {
  const factory NotificationsState.initial()                                           = NotificationsInitial;
  const factory NotificationsState.loading()                                           = NotificationsLoading;
  const factory NotificationsState.complete({required NotificationResponse data})      = NotificationsComplete;
  const factory NotificationsState.error({required String message})                    = NotificationsError;
}
