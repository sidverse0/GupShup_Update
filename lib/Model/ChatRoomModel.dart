import 'package:sampark/Model/ChatModel.dart';
import 'package:sampark/Model/UserMode.dart';

class ChatRoomModel {
  String? id;
  UserModel? sender;
  UserModel? receiver;
  List<ChatModel>? messages;
  int? unReadMessNo;
  String? toUnreadCount;
  String? fromUnreadCount;
  String? lastMessage;
  String? lastMessageTimestamp;
  String? timestamp;
  
  // 🔥 SENIOR DEV FIX: Added missing fields for Tick Logic
  String? lastMessageBy;
  String? lastMessageStatus;

  ChatRoomModel(
      {this.id,
      this.sender,
      this.receiver,
      this.messages,
      this.unReadMessNo,
      this.toUnreadCount,
      this.fromUnreadCount,
      this.lastMessage,
      this.lastMessageTimestamp,
      this.timestamp,
      this.lastMessageBy, // 🔥 Added
      this.lastMessageStatus}); // 🔥 Added

  ChatRoomModel.fromJson(Map<String, dynamic> json) {
    if (json["id"] is String) {
      id = json["id"];
    }
    if (json["sender"] is Map) {
      sender =
          json["sender"] == null ? null : UserModel.fromJson(json["sender"]);
    }
    if (json["receiver"] is Map) {
      receiver = json["receiver"] == null
          ? null
          : UserModel.fromJson(json["receiver"]);
    }
    if (json["messages"] is List) {
      messages = json["messages"] ?? [];
    }
    if (json["unReadMessNo"] is int) {
      unReadMessNo = json["unReadMessNo"];
    }
    if (json["toUnreadCount"] is String) {
      toUnreadCount = json["toUnreadCount"];
    }
    if (json["fromUnreadCount"] is String) {
      fromUnreadCount = json["fromUnreadCount"];
    }
    if (json["lastMessage"] is String) {
      lastMessage = json["lastMessage"];
    }
    if (json["lastMessageTimestamp"] is String) {
      lastMessageTimestamp = json["lastMessageTimestamp"];
    }
    if (json["timestamp"] is String) {
      timestamp = json["timestamp"];
    }
    // 🔥 SENIOR DEV FIX: JSON extraction for new fields
    if (json["lastMessageBy"] is String) {
      lastMessageBy = json["lastMessageBy"];
    }
    if (json["lastMessageStatus"] is String) {
      lastMessageStatus = json["lastMessageStatus"];
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> _data = <String, dynamic>{};
    _data["id"] = id;
    if (sender != null) {
      _data["sender"] = sender?.toJson();
    }
    if (receiver != null) {
      _data["receiver"] = receiver?.toJson();
    }
    if (messages != null) {
      _data["messages"] = messages;
    }
    _data["unReadMessNo"] = unReadMessNo;
    _data["toUnreadCount"] = toUnreadCount;
    _data["fromUnreadCount"] = fromUnreadCount;
    _data["lastMessage"] = lastMessage;
    _data["lastMessageTimestamp"] = lastMessageTimestamp;
    _data["timestamp"] = timestamp;
    
    // 🔥 SENIOR DEV FIX: JSON insertion for new fields
    _data["lastMessageBy"] = lastMessageBy;
    _data["lastMessageStatus"] = lastMessageStatus;
    
    return _data;
  }
}