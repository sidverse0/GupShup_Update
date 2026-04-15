class ChatModel {
  String? id;
  String? message;
  String? senderName;
  String? senderId;
  String? receiverId;
  String? timestamp;
  String? readStatus;
  String? imageUrl;
  String? videoUrl;
  String? audioUrl;
  String? documentUrl;
  List<String>? reactions; // Old format
  List<dynamic>? replies;  // Old format

  // --- NAYE FEATURES KE LIYE OPTIONAL FIELDS ---
  String? replyToText;
  String? replyToSender;
  String? reaction; // Single emoji ke liye

  ChatModel({
    this.id,
    this.message,
    this.senderName,
    this.senderId,
    this.receiverId,
    this.timestamp,
    this.readStatus,
    this.imageUrl,
    this.videoUrl,
    this.audioUrl,
    this.documentUrl,
    this.reactions,
    this.replies,
    this.replyToText,
    this.replyToSender,
    this.reaction,
  });

  ChatModel.fromJson(Map<String, dynamic> json) {
    if (json["id"] is String) {
      id = json["id"];
    }
    if (json["message"] is String) {
      message = json["message"];
    }
    if (json["senderName"] is String) {
      senderName = json["senderName"];
    }
    if (json["senderId"] is String) {
      senderId = json["senderId"];
    }
    if (json["receiverId"] is String) {
      receiverId = json["receiverId"];
    }
    if (json["timestamp"] is String) {
      timestamp = json["timestamp"];
    }
    if (json["readStatus"] is String) {
      readStatus = json["readStatus"];
    }
    if (json["imageUrl"] is String) {
      imageUrl = json["imageUrl"];
    }
    if (json["videoUrl"] is String) {
      videoUrl = json["videoUrl"];
    }
    if (json["audioUrl"] is String) {
      audioUrl = json["audioUrl"];
    }
    if (json["documentUrl"] is String) {
      documentUrl = json["documentUrl"];
    }
    if (json["reactions"] is List) {
      reactions = json["reactions"] == null
          ? null
          : List<String>.from(json["reactions"]);
    }
    if (json["replies"] is List) {
      replies = json["replies"] ?? [];
    }

    // --- NAYE FIELDS JSON SE READ KARNE KE LIYE ---
    if (json["replyToText"] is String) {
      replyToText = json["replyToText"];
    }
    if (json["replyToSender"] is String) {
      replyToSender = json["replyToSender"];
    }
    if (json["reaction"] is String) {
      reaction = json["reaction"];
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    
    // Sirf wahi data add karenge jo null nahi hai (Clean Database Practice)
    if (id != null) data["id"] = id;
    if (message != null) data["message"] = message;
    if (senderName != null) data["senderName"] = senderName;
    if (senderId != null) data["senderId"] = senderId;
    if (receiverId != null) data["receiverId"] = receiverId;
    if (timestamp != null) data["timestamp"] = timestamp;
    if (readStatus != null) data["readStatus"] = readStatus;
    if (imageUrl != null) data["imageUrl"] = imageUrl;
    if (videoUrl != null) data["videoUrl"] = videoUrl;
    if (audioUrl != null) data["audioUrl"] = audioUrl;
    if (documentUrl != null) data["documentUrl"] = documentUrl;
    
    if (reactions != null) {
      data["reactions"] = reactions;
    }
    if (replies != null) {
      data["replies"] = replies;
    }

    // --- NAYE FIELDS FIREBASE MEIN WRITE KARNE KE LIYE ---
    if (replyToText != null) data["replyToText"] = replyToText;
    if (replyToSender != null) data["replyToSender"] = replyToSender;
    if (reaction != null) data["reaction"] = reaction;

    return data;
  }
}