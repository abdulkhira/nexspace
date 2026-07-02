// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'notification_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_NotificationResponse _$NotificationResponseFromJson(
  Map<String, dynamic> json,
) => _NotificationResponse(
  notifications:
      (json['Notifications'] as List<dynamic>?)
          ?.map((e) => NotificationItem.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const [],
  responseCode: json['ResponseCode'] as String?,
  result: json['Result'] as String?,
  responseMsg: json['ResponseMsg'] as String?,
);

Map<String, dynamic> _$NotificationResponseToJson(
  _NotificationResponse instance,
) => <String, dynamic>{
  'Notifications': instance.notifications,
  'ResponseCode': instance.responseCode,
  'Result': instance.result,
  'ResponseMsg': instance.responseMsg,
};

_NotificationItem _$NotificationItemFromJson(Map<String, dynamic> json) =>
    _NotificationItem(
      id: const _IntConverter().fromJson(json['id']),
      uid: json['uid'] as String?,
      datetime: const _DateTimeConverter().fromJson(json['datetime']),
      title: json['title'] as String?,
      description: json['description'] as String?,
      referenceId: const _IntConverter().fromJson(json['reference_id']),
      isRead: json['is_read'] as bool? ?? false,
    );

Map<String, dynamic> _$NotificationItemToJson(_NotificationItem instance) =>
    <String, dynamic>{
      'id': const _IntConverter().toJson(instance.id),
      'uid': instance.uid,
      'datetime': const _DateTimeConverter().toJson(instance.datetime),
      'title': instance.title,
      'description': instance.description,
      'reference_id': const _IntConverter().toJson(instance.referenceId),
      'is_read': instance.isRead,
    };
