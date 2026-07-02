// To parse this JSON data, do
//
//     final notificationModel = notificationModelFromJson(jsonString);

import 'dart:convert';

NotificationModel notificationModelFromJson(String str) => NotificationModel.fromJson(json.decode(str));

String notificationModelToJson(NotificationModel data) => json.encode(data.toJson());

class NotificationModel {
  List<NotificationDatum>? notificationData;
  String? responseCode;
  String? result;
  String? responseMsg;

  NotificationModel({
    this.notificationData,
    this.responseCode,
    this.result,
    this.responseMsg,
  });

  factory NotificationModel.fromJson(Map<String, dynamic> json) => NotificationModel(
        notificationData: json["Notifications"] == null
            ? []
            : List<NotificationDatum>.from(json["Notifications"]!.map((x) => NotificationDatum.fromJson(x))),
        responseCode: json["ResponseCode"].toString(),
        result: json["Result"].toString(),
        responseMsg: json["ResponseMsg"],
      );

  Map<String, dynamic> toJson() => {
        "Notifications": notificationData == null ? [] : List<dynamic>.from(notificationData!.map((x) => x.toJson())),
        "ResponseCode": responseCode,
        "Result": result,
        "ResponseMsg": responseMsg,
      };
}

class NotificationDatum {
  int? id;
  String? uid;
  DateTime? datetime;
  String? title;
  String? description;
  int? referenceId;
  bool? isRead; // mutable so we can optimistically mark as read

  NotificationDatum({
    this.id,
    this.uid,
    this.datetime,
    this.title,
    this.description,
    this.referenceId,
    this.isRead,
  });

  factory NotificationDatum.fromJson(Map<String, dynamic> json) {
    DateTime parseUtcString(String raw) {
      final parts = raw.split(" ");
      final date = parts[0].split("-");
      final time = parts[1].split(":");

      return DateTime.utc(
        int.parse(date[0]),
        int.parse(date[1]),
        int.parse(date[2]),
        int.parse(time[0]),
        int.parse(time[1]),
        int.parse(time[2]),
      ).toLocal();
    }

    return NotificationDatum(
      id: json["id"] == null ? null : int.tryParse(json["id"].toString()),
      uid: json["uid"]?.toString(),
      datetime: json["datetime"] != null ? parseUtcString(json["datetime"]) : null,
      title: json["title"],
      description: json["description"],
      referenceId: json["reference_id"] == null ? null : int.tryParse(json["reference_id"].toString()),
      isRead: json["is_read"] == true || json["is_read"] == 1,
    );
  }

  Map<String, dynamic> toJson() => {
        "id": id,
        "uid": uid,
        "datetime": datetime?.toIso8601String(),
        "title": title,
        "description": description,
        "reference_id": referenceId,
        "is_read": isRead ?? false,
      };
}
