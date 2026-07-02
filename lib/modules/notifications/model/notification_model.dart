// ignore_for_file: invalid_annotation_target

import 'package:freezed_annotation/freezed_annotation.dart';

part 'notification_model.freezed.dart';
part 'notification_model.g.dart';

class _IntConverter implements JsonConverter<int?, dynamic> {
  const _IntConverter();
  @override
  int? fromJson(dynamic v) => v == null ? null : int.tryParse(v.toString());
  @override
  dynamic toJson(int? v) => v;
}

class _DateTimeConverter implements JsonConverter<DateTime?, dynamic> {
  const _DateTimeConverter();
  @override
  DateTime? fromJson(dynamic v) {
    if (v == null) return null;
    final raw = v.toString();
    final parts = raw.split(' ');
    if (parts.length < 2) return null;
    final date = parts[0].split('-');
    final time = parts[1].split(':');
    if (date.length < 3 || time.length < 3) return null;
    return DateTime.utc(
      int.parse(date[0]),
      int.parse(date[1]),
      int.parse(date[2]),
      int.parse(time[0]),
      int.parse(time[1]),
      int.parse(time[2]),
    ).toLocal();
  }

  @override
  dynamic toJson(DateTime? v) => v?.toIso8601String();
}

@freezed
class NotificationResponse with _$NotificationResponse {
  const factory NotificationResponse({
    @JsonKey(name: 'Notifications') @Default([]) List<NotificationItem> notifications,
    @JsonKey(name: 'ResponseCode') String? responseCode,
    @JsonKey(name: 'Result') String? result,
    @JsonKey(name: 'ResponseMsg') String? responseMsg,
  }) = _NotificationResponse;

  factory NotificationResponse.fromJson(Map<String, dynamic> json) =>
      _$NotificationResponseFromJson(json);
}

@freezed
class NotificationItem with _$NotificationItem {
  const factory NotificationItem({
    @JsonKey(name: 'id') @_IntConverter() int? id,
    @JsonKey(name: 'uid') String? uid,
    @JsonKey(name: 'datetime') @_DateTimeConverter() DateTime? datetime,
    @JsonKey(name: 'title') String? title,
    @JsonKey(name: 'description') String? description,
    @JsonKey(name: 'reference_id') @_IntConverter() int? referenceId,
    @JsonKey(name: 'is_read') @Default(false) bool isRead,
  }) = _NotificationItem;

  factory NotificationItem.fromJson(Map<String, dynamic> json) =>
      _$NotificationItemFromJson(json);
}
