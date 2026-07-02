// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'chat_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ChatMeta _$ChatMetaFromJson(Map<String, dynamic> json) => _ChatMeta(
  chatId: json['chat_id'] as String,
  uid: json['uid'] as String,
  name: json['name'] as String? ?? '',
  image: json['image'] as String? ?? '',
  lastMessage: json['last_message'] as String? ?? '',
  lastMessageType: json['last_message_type'] as String? ?? 'text',
  time: const _DateTimeConverter().fromJson(json['time']),
  unreadCount: json['unread_count'] == null
      ? 0
      : const _IntConverter().fromJson(json['unread_count']),
  isOnline: json['is_online'] as bool? ?? false,
);

Map<String, dynamic> _$ChatMetaToJson(_ChatMeta instance) => <String, dynamic>{
  'chat_id': instance.chatId,
  'uid': instance.uid,
  'name': instance.name,
  'image': instance.image,
  'last_message': instance.lastMessage,
  'last_message_type': instance.lastMessageType,
  'time': const _DateTimeConverter().toJson(instance.time),
  'unread_count': const _IntConverter().toJson(instance.unreadCount),
  'is_online': instance.isOnline,
};
