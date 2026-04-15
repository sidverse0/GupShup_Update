import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter/services.dart';
import 'package:googleapis_auth/auth_io.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:sampark/Controller/ContactController.dart';
import 'package:sampark/Controller/ProfileController.dart';
import 'package:sampark/Model/AudioCall.dart'; 
import 'package:sampark/Model/UserMode.dart';
import 'package:uuid/uuid.dart';
import '../Model/ChatModel.dart';

class ChatController extends GetxController {
  final auth = FirebaseAuth.instance;
  final db = FirebaseFirestore.instance;
  RxBool isLoading = false.obs;
  var uuid = const Uuid(); 
  RxString selectedImagePath = "".obs;

  ProfileController profileController = Get.put(ProfileController());
  ContactController contactController = Get.put(ContactController());

  @override
  void onInit() {
    super.onInit();
    setUserStatus("Online");
  }

  Future<void> setUserStatus(String status) async {
    try {
      if (auth.currentUser == null) return;
      await db.collection("users").doc(auth.currentUser!.uid).update({
        "status": status,
        "lastSeen": DateTime.now().toString(),
      });
    } catch (e) {
      print("User Status Update Error: $e");
    }
  }

  Future<void> setTypingStatus(String targetUserId, bool typing) async {
    try {
      String roomId = getRoomId(targetUserId);
      await db.collection("chats").doc(roomId).set({
        auth.currentUser!.uid: typing,
      }, SetOptions(merge: true));
    } catch (e) {
      print("Typing Status Error: $e");
    }
  }

  Stream<bool> getTypingStatus(String targetUserId) {
    String roomId = getRoomId(targetUserId);
    return db.collection("chats").doc(roomId).snapshots().map((snapshot) {
      if (snapshot.exists && snapshot.data() != null) {
        return snapshot.data()![targetUserId] ?? false;
      }
      return false;
    });
  }

  String getRoomId(String targetUserId) {
    String currentUserId = auth.currentUser!.uid;
    if (currentUserId.compareTo(targetUserId) > 0) {
      return currentUserId + targetUserId;
    } else {
      return targetUserId + currentUserId;
    }
  }

  UserModel getSender(UserModel currentUser, UserModel targetUser) {
    if (currentUser.id!.compareTo(targetUser.id!) > 0) {
      return currentUser;
    } else {
      return targetUser;
    }
  }

  UserModel getReciver(UserModel currentUser, UserModel targetUser) {
    if (currentUser.id!.compareTo(targetUser.id!) > 0) {
      return targetUser;
    } else {
      return currentUser;
    }
  }

  Future<String> getAccessToken() async {
    try {
      final jsonString = await rootBundle.loadString('assets/firebase_key.json');
      final accountCredentials = ServiceAccountCredentials.fromJson(jsonString);
      final scopes = ['https://www.googleapis.com/auth/firebase.messaging'];
      final client = await clientViaServiceAccount(accountCredentials, scopes);
      final accessToken = client.credentials.accessToken.data;
      client.close();
      return accessToken;
    } catch (e) {
      print("Access Token Error: $e");
      return "";
    }
  }

  Future<void> sendPushNotification(String targetUserId, String msgTitle, String msgBody, {String? groupName, String? roomId}) async {
    try {
      var userDoc = await db.collection("users").doc(targetUserId).get();
      String? targetToken = userDoc.data()?['fcmToken'];
      if (targetToken == null || targetToken.isEmpty) return;
      
      String serverToken = await getAccessToken();
      if (serverToken.isEmpty) return;

      String projectId = "sampark-c44fc"; 
      String endpoint = "https://fcm.googleapis.com/v1/projects/$projectId/messages:send";

      String finalTitle = groupName ?? (profileController.currentUser.value.name ?? "GupShup");

      var body = {
        "message": {
          "token": targetToken, 
          "notification": {
            "title": finalTitle,
            "body": msgBody,
          },
          "data": {
            "click_action": "FLUTTER_NOTIFICATION_CLICK",
            "type": "chat",
            "roomId": roomId ?? "", 
            "title": finalTitle, 
            "body": msgBody,
            "senderName": profileController.currentUser.value.name ?? "User",
          },
          "android": {
            "priority": "high", 
            "notification": {
              "channel_id": "gupshup_high_importance",
              "sound": "default",
              "click_action": "FLUTTER_NOTIFICATION_CLICK"
            }
          }
        }
      };

      await http.post(
        Uri.parse(endpoint), 
        headers: {
          "Content-Type": "application/json", 
          "Authorization": "Bearer $serverToken"
        }, 
        body: jsonEncode(body)
      );
    } catch (e) { 
      print("FCM Send Error: $e"); 
    }
  }

  Future<String?> uploadToCloudinary(String filePath, String resourceType) async {
    try {
      String cloudName = "dhx4btio3"; 
      String uploadPreset = "GUPSHUP"; 
      var uri = Uri.parse('https://api.cloudinary.com/v1_1/$cloudName/$resourceType/upload'); 
      var request = http.MultipartRequest('POST', uri);
      
      request.fields['upload_preset'] = uploadPreset;
      request.files.add(await http.MultipartFile.fromPath('file', filePath));

      var response = await request.send();
      var responseData = await response.stream.bytesToString();
      var jsonResponse = jsonDecode(responseData);

      if (response.statusCode == 200) {
        return jsonResponse['secure_url']; 
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  bool _isVideoFile(String path) {
    final lowerPath = path.toLowerCase();
    return lowerPath.endsWith('.mp4') || 
           lowerPath.endsWith('.mov') || 
           lowerPath.endsWith('.avi') || 
           lowerPath.endsWith('.mkv');
  }

  String _getNotificationBody(String message, String localImagePath) {
    if (localImagePath.isNotEmpty) {
      return _isVideoFile(localImagePath) ? "🎥 Video" : "📷 Photo";
    } else if (message.startsWith("[AUDIO]") || message.startsWith("[AUDIO_UPLOADING]")) {
      return "🎤 Voice Message";
    } else if (message.startsWith("[VIDEO]") || message.startsWith("[VIDEO_UPLOADING]")) {
      return "🎥 Video";
    } else {
      return message;
    }
  }

  Future<void> sendMessage(String targetUserId, String message, UserModel targetUser, {Map<String, dynamic>? replyingTo}) async {
    setTypingStatus(targetUserId, false);
    
    String chatId = uuid.v6();
    String roomId = getRoomId(targetUserId);
    String nowTime = DateFormat('hh:mm a').format(DateTime.now());
    
    UserModel sender = getSender(profileController.currentUser.value, targetUser);
    UserModel receiver = getReciver(profileController.currentUser.value, targetUser);

    String localImagePath = selectedImagePath.value;
    selectedImagePath.value = ""; 

    bool isVideo = _isVideoFile(localImagePath);
    String originalCaption = message; 

    try {
      String notificationBody = _getNotificationBody(message, localImagePath);

      var newChat = ChatModel(
        id: chatId, 
        message: isVideo ? "[VIDEO_UPLOADING] $originalCaption" : message, 
        imageUrl: localImagePath, 
        senderId: auth.currentUser!.uid, 
        receiverId: targetUserId,
        senderName: profileController.currentUser.value.name,
        timestamp: DateTime.now().toString(), 
        readStatus: "unread",
        replyToText: replyingTo != null ? replyingTo["text"] : null,
        replyToSender: replyingTo != null ? replyingTo["sender"] : null,
        reaction: "", 
      );

      await db.collection("chats").doc(roomId).collection("messages").doc(chatId).set(newChat.toJson());
      
      await db.collection("chats").doc(roomId).set({
        "id": roomId,
        "lastMessage": notificationBody,
        "lastMessageTimestamp": nowTime,
        "sender": sender.toJson(),
        "receiver": receiver.toJson(),
        "timestamp": DateTime.now().toString(),
        "lastMessageBy": auth.currentUser!.uid, 
        "lastMessageStatus": "unread", 
      }, SetOptions(merge: true));

      sendPushNotification(targetUserId, sender.name ?? "New Message", notificationBody, roomId: roomId);

      if (localImagePath.isNotEmpty) {
        if (isVideo) {
           String? uploadedUrl = await uploadToCloudinary(localImagePath, "video");
           if (uploadedUrl != null) {
              await db.collection("chats").doc(roomId).collection("messages").doc(chatId).update({
                "message": "[VIDEO] $originalCaption", 
                "imageUrl": uploadedUrl 
              });
           } else {
              // 🔥 SENIOR DEV FIX: Using smart delete fallback
              await deleteMessageForEveryone(targetUserId, chatId, "video");
           }
        } else {
           String uploadedNetworkUrl = await profileController.uploadFileToFirebase(localImagePath);
           await db.collection("chats").doc(roomId).collection("messages").doc(chatId).update({
             "imageUrl": uploadedNetworkUrl
           });
        }
      }
      
    } catch (e) { 
      print("Send Message Error: $e"); 
    }
  }

  Future<String> sendAudioPlaceholder(String targetUserId, UserModel targetUser, {Map<String, dynamic>? replyingTo}) async {
    String chatId = uuid.v6();
    String roomId = getRoomId(targetUserId);
    String nowTime = DateFormat('hh:mm a').format(DateTime.now());
    UserModel sender = getSender(profileController.currentUser.value, targetUser);
    UserModel receiver = getReciver(profileController.currentUser.value, targetUser);

    try {
      var placeholderChat = ChatModel(
        id: chatId, 
        message: "[AUDIO_UPLOADING]", 
        imageUrl: "", 
        senderId: auth.currentUser!.uid, 
        receiverId: targetUserId,
        senderName: profileController.currentUser.value.name,
        timestamp: DateTime.now().toString(), 
        readStatus: "unread",
        replyToText: replyingTo != null ? replyingTo["text"] : null,
        replyToSender: replyingTo != null ? replyingTo["sender"] : null,
        reaction: "", 
      );

      await db.collection("chats").doc(roomId).collection("messages").doc(chatId).set(placeholderChat.toJson());
      
      await db.collection("chats").doc(roomId).set({
        "id": roomId,
        "lastMessage": "🎤 Voice Message", 
        "lastMessageTimestamp": nowTime,
        "sender": sender.toJson(),
        "receiver": receiver.toJson(),
        "timestamp": DateTime.now().toString(),
        "lastMessageBy": auth.currentUser!.uid, 
        "lastMessageStatus": "unread", 
      }, SetOptions(merge: true));

      return chatId; 
    } catch (e) {
      print("Placeholder Error: $e");
      return "";
    }
  }

  Future<String> sendVideoPlaceholder(String targetUserId, UserModel targetUser, {Map<String, dynamic>? replyingTo, required String localPath}) async {
    String chatId = uuid.v6();
    String roomId = getRoomId(targetUserId);
    String nowTime = DateFormat('hh:mm a').format(DateTime.now());
    UserModel sender = getSender(profileController.currentUser.value, targetUser);
    UserModel receiver = getReciver(profileController.currentUser.value, targetUser);

    try {
      var placeholderChat = ChatModel(
        id: chatId, 
        message: "[VIDEO_UPLOADING]", 
        imageUrl: localPath, 
        senderId: auth.currentUser!.uid, 
        receiverId: targetUserId,
        senderName: profileController.currentUser.value.name,
        timestamp: DateTime.now().toString(), 
        readStatus: "unread",
        replyToText: replyingTo != null ? replyingTo["text"] : null,
        replyToSender: replyingTo != null ? replyingTo["sender"] : null,
        reaction: "", 
      );

      await db.collection("chats").doc(roomId).collection("messages").doc(chatId).set(placeholderChat.toJson());
      
      await db.collection("chats").doc(roomId).set({
        "id": roomId,
        "lastMessage": "🎥 Video", 
        "lastMessageTimestamp": nowTime,
        "sender": sender.toJson(),
        "receiver": receiver.toJson(),
        "timestamp": DateTime.now().toString(),
        "lastMessageBy": auth.currentUser!.uid, 
        "lastMessageStatus": "unread", 
      }, SetOptions(merge: true));

      return chatId; 
    } catch (e) {
      print("Video Placeholder Error: $e");
      return "";
    }
  }

  Future<void> updateMessageContent(String targetUserId, String messageId, String newContent, UserModel targetUser, {String? clearImageUrl}) async {
    try {
      String roomId = getRoomId(targetUserId);
      Map<String, dynamic> updates = {"message": newContent};
      
      if (clearImageUrl != null) {
         updates["imageUrl"] = clearImageUrl;
      }

      await db.collection("chats").doc(roomId).collection("messages").doc(messageId).update(updates);
      
      String notificationBody = _getNotificationBody(newContent, "");
      sendPushNotification(targetUserId, profileController.currentUser.value.name ?? "New Message", notificationBody, roomId: roomId);
    } catch (e) {
      print("Update Message Error: $e");
    }
  }

  // 🔥 SENIOR DEV FIX: Smart Delete Function handles message, image, audio, and video!
  Future<void> deleteMessageForEveryone(String targetUserId, String messageId, String messageType) async {
    try {
      String roomId = getRoomId(targetUserId);
      String deletedPlaceholder = "🚫 This message was deleted"; // Default

      if (messageType == "image") {
        deletedPlaceholder = "🚫 This image was deleted";
      } else if (messageType == "video") {
        deletedPlaceholder = "🚫 This video was deleted";
      } else if (messageType == "audio") {
        deletedPlaceholder = "🚫 This audio was deleted";
      }
      
      await db.collection("chats").doc(roomId).collection("messages").doc(messageId).update({
        "message": deletedPlaceholder,
        "imageUrl": "", 
        "reaction": "", 
        "replyToText": null, 
        "replyToSender": null,
      });

      await db.collection("chats").doc(roomId).update({
        "lastMessage": deletedPlaceholder,
      });

    } catch (e) {
      print("Delete Message Error: $e");
    }
  }

  Future<void> reactToMessage(String targetUserId, String messageId, String emoji) async {
    try {
      String roomId = getRoomId(targetUserId);
      await db.collection("chats").doc(roomId).collection("messages").doc(messageId).update({
         "reaction": emoji
      });
    } catch (e) {
      print("Reaction Error: $e");
    }
  }

  Stream<List<ChatModel>> getMessages(String targetUserId) {
    String roomId = getRoomId(targetUserId);
    return db.collection("chats").doc(roomId).collection("messages")
        .orderBy("timestamp", descending: true)
        .snapshots().map(
          (snapshot) => snapshot.docs.map((doc) => ChatModel.fromJson(doc.data())).toList(),
        );
  }

  Stream<UserModel> getStatus(String uid) {
    return db.collection('users').doc(uid).snapshots().map((event) => UserModel.fromJson(event.data()!));
  }

  Future<String> callAction(UserModel targetUser, UserModel sender, String type) async {
    String id = uuid.v4();
    var newCall = CallModel(
      id: id,
      callerName: sender.name,
      callerPic: sender.profileImage,
      callerUid: sender.id,
      callerEmail: sender.email,
      receiverName: targetUser.name,
      receiverPic: targetUser.profileImage,
      receiverUid: targetUser.id,
      receiverEmail: targetUser.email,
      status: "dialing", 
      type: type,
      time: DateFormat('hh:mm a').format(DateTime.now()),
      timestamp: DateTime.now().toString(),
    );
    
    try {
      await db.collection("users").doc(sender.id).collection("calls").doc(id).set(newCall.toJson());
      await db.collection("users").doc(targetUser.id).collection("calls").doc(id).set(newCall.toJson());
      return id; 
    } catch (e) {
      print("Call Action Error: $e");
      return "";
    }
  }

  Stream<List<CallModel>> getCalls() {
    return db.collection("users").doc(auth.currentUser!.uid).collection("calls")
        .orderBy("timestamp", descending: true)
        .snapshots().map(
          (snapshot) => snapshot.docs.map((doc) => CallModel.fromJson(doc.data())).toList(),
        );
  }

  Stream<int> getUnreadMessageCount(String roomId) {
    return db.collection("chats").doc(roomId).collection("messages")
        .where("readStatus", isEqualTo: "unread")
        .snapshots().map((snapshot) {
      int count = 0;
      for (var doc in snapshot.docs) {
        if (doc.data()["senderId"] != auth.currentUser!.uid) count++;
      }
      return count;
    });
  }

  Future<void> markMessagesAsRead(String roomId) async {
    try {
      var messages = await db.collection("chats").doc(roomId).collection("messages")
          .where("readStatus", isEqualTo: "unread").get();
      
      WriteBatch batch = db.batch();
      for (var doc in messages.docs) {
        if (doc.data()["senderId"] != auth.currentUser!.uid) {
          batch.update(doc.reference, {"readStatus": "read"});
        }
      }
      await batch.commit();

      if (messages.docs.isNotEmpty) {
        await db.collection("chats").doc(roomId).update({
          "lastMessageStatus": "read"
        });
      }
    } catch (e) {
      print("Mark Read Batch Error: $e");
    }
  }

  Future<void> markMessageAsRead(String targetUserId, String messageId) async {
    try {
      String roomId = getRoomId(targetUserId);
      await db.collection("chats").doc(roomId).collection("messages").doc(messageId).update({
        "readStatus": "read"
      });

      await db.collection("chats").doc(roomId).update({
        "lastMessageStatus": "read"
      });

    } catch (e) {
      print("Mark Single Read Error: $e");
    }
  }
}