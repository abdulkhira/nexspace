class ChatModelResponse {
  final bool? status;
  final List<ChatModel> chats;

  ChatModelResponse({this.status, required this.chats});

  factory ChatModelResponse.fromJson(Map<String, dynamic> json) {
    var list = json['data'] as List;
    List<ChatModel> chatList =
        list.map((chatJson) => ChatModel.fromJson(chatJson)).toList();
    return ChatModelResponse(status: json['status'], chats: chatList);
  }
}

class ChatModel {
  String chatId;
  String uid;
  String name;
  String image;
  String lastMessage;
  String lastMessageType;
  DateTime time;
  int unreadCount;
  bool isOnline;

  ChatModel({
    required this.chatId,
    required this.uid,
    required this.name,
    required this.image,
    required this.lastMessage,
    required this.lastMessageType,
    required this.time,
    required this.unreadCount,
    required this.isOnline,
  });

  factory ChatModel.fromJson(Map<String, dynamic> json) {
    return ChatModel(
      chatId: json["chat_id"].toString(),
      uid: json["uid"].toString(),
      name: json["name"] ?? "",
      image: json["image"] ?? "",
      lastMessage: json["last_message"] ?? "",
      lastMessageType: json["last_message_type"] ?? "text",
      time: DateTime.parse(json["time"]),
      unreadCount: json["unread_count"] ?? 0,
      isOnline: json["is_online"] ?? false,
    );
  }
}
