// ignore_for_file: invalid_annotation_target

import 'package:freezed_annotation/freezed_annotation.dart';

part 'chat_model.freezed.dart';
part 'chat_model.g.dart';

class _IntConverter implements JsonConverter<int, dynamic> {
  const _IntConverter();
  @override
  int fromJson(dynamic v) => v == null ? 0 : int.tryParse(v.toString()) ?? 0;
  @override
  dynamic toJson(int v) => v;
}

class _DateTimeConverter implements JsonConverter<DateTime, dynamic> {
  const _DateTimeConverter();
  @override
  DateTime fromJson(dynamic v) =>
      v == null ? DateTime.now() : DateTime.parse(v.toString());
  @override
  dynamic toJson(DateTime v) => v.toIso8601String();
}

@freezed
class ChatMeta with _$ChatMeta {
  const factory ChatMeta({
    @JsonKey(name: 'chat_id') required String chatId,
    @JsonKey(name: 'uid') required String uid,
    @JsonKey(name: 'name') @Default('') String name,
    @JsonKey(name: 'image') @Default('') String image,
    @JsonKey(name: 'last_message') @Default('') String lastMessage,
    @JsonKey(name: 'last_message_type') @Default('text') String lastMessageType,
    @JsonKey(name: 'time') @_DateTimeConverter() required DateTime time,
    @JsonKey(name: 'unread_count') @_IntConverter() @Default(0) int unreadCount,
    @JsonKey(name: 'is_online') @Default(false) bool isOnline,
  }) = _ChatMeta;

  factory ChatMeta.fromJson(Map<String, dynamic> json) =>
      _$ChatMetaFromJson(json);
}
