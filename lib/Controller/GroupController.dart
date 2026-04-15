import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:flutter/services.dart';
import 'package:googleapis_auth/auth_io.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sampark/Config/CustomMessage.dart';
import 'package:sampark/Controller/ProfileController.dart';
import 'package:sampark/Model/GroupModel.dart';
import 'package:sampark/Model/UserMode.dart';
import 'package:sampark/Pages/Home/HomePage.dart';
import 'package:uuid/uuid.dart';
import '../Model/ChatModel.dart';

class GroupController extends GetxController {
  final db = FirebaseFirestore.instance;
  final auth = FirebaseAuth.instance;
  RxList<UserModel> groupMembers = <UserModel>[].obs;
  var uuid = const Uuid();
  RxBool isLoading = false.obs;
  RxString selectedImagePath = "".obs;
  RxList<GroupModel> groupList = <GroupModel>[].obs;
  ProfileController profileController = Get.find<ProfileController>();

  RxList<ChatModel> localMessages = <ChatModel>[].obs;
  RxMap<String, dynamic> replyingTo = <String, dynamic>{}.obs;

  @override
  void onInit() {
    super.onInit();
    // Fetching initial data silently
    getGroups();
  }

  void selectMember(UserModel user) {
    if (groupMembers.any((element) => element.id == user.id)) {
      groupMembers.removeWhere((element) => element.id == user.id);
    } else {
      groupMembers.add(user);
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

  // 🔥 SENIOR DEV FIX: Restructured FCM Payload for consistent Group Display
  Future<void> sendGroupPushNotification(String groupId, String groupName, String messageBody, List<dynamic> memberIds) async {
    try {
      String serverToken = await getAccessToken();
      if (serverToken.isEmpty) return;

      String projectId = "sampark-c44fc"; 
      String endpoint = "https://fcm.googleapis.com/v1/projects/$projectId/messages:send";
      String myId = auth.currentUser!.uid;
      String myName = profileController.currentUser.value.name ?? "User";

      for (String targetUserId in memberIds) {
        if (targetUserId == myId) continue;

        var userDoc = await db.collection("users").doc(targetUserId).get();
        String? targetToken = userDoc.data()?['fcmToken'];
        
        if (targetToken != null && targetToken.isNotEmpty) {
          var body = {
            "message": {
              "token": targetToken, 
              // 🔥 CRITICAL: Force OS to use Group Name as Title
              "notification": {
                "title": groupName, 
                "body": "$myName: $messageBody", 
              },
              "data": {
                "click_action": "FLUTTER_NOTIFICATION_CLICK",
                "roomId": groupId,
                "type": "group_chat",
                "title": groupName, 
                "body": "$myName: $messageBody",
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

          http.post(
            Uri.parse(endpoint), 
            headers: {
              "Content-Type": "application/json", 
              "Authorization": "Bearer $serverToken"
            }, 
            body: jsonEncode(body)
          );
        }
      }
    } catch (e) { print("Group FCM Send Error: $e"); }
  }

  Stream<List<GroupModel>> getGroupss() {
    return db.collection('groups')
        .where("memberIds", arrayContains: auth.currentUser!.uid)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) => GroupModel.fromJson(doc.data())).toList()
        ..sort((a, b) => (b.timeStamp ?? "").compareTo(a.timeStamp ?? "")); 
    });
  }

  Future<void> getGroups() async {
    try {
      var snapshot = await db.collection('groups')
          .where("memberIds", arrayContains: auth.currentUser!.uid)
          .get();
      groupList.value = snapshot.docs.map((doc) => GroupModel.fromJson(doc.data())).toList();
    } catch (e) { print("Get Groups Error: $e"); }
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

  // 🔥 SENIOR DEV FIX: Optimistic UI for Group Images/Videos + Cloudinary
  Future<void> sendGroupMessage(String message, String groupId, String imagePath) async {
    var chatId = uuid.v6();
    String currentTime = DateTime.now().toIso8601String();
    String localPath = selectedImagePath.value.isNotEmpty ? selectedImagePath.value : imagePath;
    String myId = auth.currentUser!.uid;
    String myName = profileController.currentUser.value.name ?? "User";

    bool isVideo = _isVideoFile(localPath);
    String originalCaption = message; 

    try {
      String notificationBody = _getNotificationBody(message, localPath);

      // 1. SAVE INSTANTLY (User sees local path in bubble)
      await db.collection("groups").doc(groupId).collection("messages").doc(chatId).set({
        "id": chatId,
        "message": isVideo ? "[VIDEO_UPLOADING] $originalCaption" : message,
        "imageUrl": localPath, 
        "senderId": myId,
        "senderName": myName,
        "timestamp": currentTime,
        "readStatus": "unread",
        "replyToSender": replyingTo['sender'],
        "replyToText": replyingTo['text'],
        "reaction": "",
      });
          
      await db.collection("groups").doc(groupId).update({
        "lastMessage": notificationBody,
        "lastMessageBy": myId, 
        "lastMessageByName": myName, 
        "timeStamp": currentTime,
      });

      selectedImagePath.value = "";
      replyingTo.clear();

      // Trigger Notification
      var groupDoc = await db.collection("groups").doc(groupId).get();
      if(groupDoc.exists) {
        String groupName = groupDoc.data()?['name'] ?? "Group";
        List<dynamic> memberIds = groupDoc.data()?['memberIds'] ?? [];
        sendGroupPushNotification(groupId, groupName, notificationBody, memberIds);
      }

      // 2. BACKGROUND UPLOAD (Seamless network URL swap)
      if (localPath.isNotEmpty) {
        if (isVideo) {
           String? uploadedUrl = await uploadToCloudinary(localPath, "video");
           if (uploadedUrl != null) {
              await db.collection("groups").doc(groupId).collection("messages").doc(chatId).update({
                "message": "[VIDEO] $originalCaption", 
                "imageUrl": uploadedUrl 
              });
           } else {
              await deleteGroupMessageForEveryone(groupId, chatId, "video");
           }
        } else {
           String uploadedNetworkUrl = await profileController.uploadFileToFirebase(localPath);
           await db.collection("groups").doc(groupId).collection("messages").doc(chatId).update({
             "imageUrl": uploadedNetworkUrl
           });
        }
      }

    } catch (e) { print("Send Group Message Error: $e"); }
  }

  // 🔥 SENIOR DEV FIX: Added placeholder logic for Group Audio (Voice Notes)
  Future<String> sendGroupAudioPlaceholder(String groupId) async {
    String chatId = uuid.v6();
    String currentTime = DateTime.now().toIso8601String();
    String myId = auth.currentUser!.uid;
    String myName = profileController.currentUser.value.name ?? "User";

    try {
      await db.collection("groups").doc(groupId).collection("messages").doc(chatId).set({
        "id": chatId, 
        "message": "[AUDIO_UPLOADING]", 
        "imageUrl": "", 
        "senderId": myId, 
        "senderName": myName,
        "timestamp": currentTime, 
        "readStatus": "unread",
        "replyToSender": replyingTo['sender'],
        "replyToText": replyingTo['text'],
        "reaction": "", 
      });
      
      await db.collection("groups").doc(groupId).update({
        "lastMessage": "🎤 Voice Message",
        "lastMessageBy": myId, 
        "lastMessageByName": myName, 
        "timeStamp": currentTime,
      });

      return chatId; 
    } catch (e) {
      print("Group Audio Placeholder Error: $e");
      return "";
    }
  }

  // 🔥 SENIOR DEV FIX: Added Group Message Content Updater (For after audio uploads)
  Future<void> updateGroupMessageContent(String groupId, String messageId, String newContent, {String? clearImageUrl}) async {
    try {
      Map<String, dynamic> updates = {"message": newContent};
      
      if (clearImageUrl != null) {
         updates["imageUrl"] = clearImageUrl;
      }

      await db.collection("groups").doc(groupId).collection("messages").doc(messageId).update(updates);
      
      String notificationBody = _getNotificationBody(newContent, "");
      
      var groupDoc = await db.collection("groups").doc(groupId).get();
      if(groupDoc.exists) {
        String groupName = groupDoc.data()?['name'] ?? "Group";
        List<dynamic> memberIds = groupDoc.data()?['memberIds'] ?? [];
        sendGroupPushNotification(groupId, groupName, notificationBody, memberIds);
      }
    } catch (e) {
      print("Update Group Message Error: $e");
    }
  }

  Future<void> updateGroupInfo(String groupId, String newName, String newImagePath) async {
    isLoading.value = true;
    try {
      Map<String, dynamic> updateData = {"name": newName};

      if (newImagePath.isNotEmpty && !newImagePath.contains("http")) {
        String imageUrl = await profileController.uploadFileToFirebase(newImagePath);
        updateData["profileUrl"] = imageUrl;
      }

      await db.collection("groups").doc(groupId).update(updateData);
      successMessage("Group updated successfully");
    } catch (e) {
      print("Group Update Error: $e");
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> createGroup(String groupName, String imagePath) async {
    if (groupName.trim().isEmpty) return;
    isLoading.value = true;
    String groupId = uuid.v6();
    String myId = auth.currentUser!.uid;
    try {
      String imageUrl = "";
      if (imagePath.isNotEmpty) imageUrl = await profileController.uploadFileToFirebase(imagePath);
      List<String> memberIds = groupMembers.map((e) => e.id!).toList();
      if (!memberIds.contains(myId)) memberIds.add(myId);

      await db.collection("groups").doc(groupId).set({
          "id": groupId,
          "name": groupName,
          "profileUrl": imageUrl,
          "members": groupMembers.map((e) => e.toJson()).toList(),
          "memberIds": memberIds, 
          "createdAt": DateTime.now().toIso8601String(),
          "createdBy": myId,
          "lastMessage": "Group Created",
          "timeStamp": DateTime.now().toIso8601String(),
      });
      Get.offAll(() => const HomePage());
    } finally { isLoading.value = false; }
  }

  Stream<int> getUnreadGroupMessageCount(String groupId) {
    String myId = auth.currentUser?.uid ?? "";
    return db.collection("groups").doc(groupId).collection("messages")
        .where("readStatus", isEqualTo: "unread") 
        .snapshots().map((snapshot) => snapshot.docs.where((doc) => doc['senderId'] != myId).length);
  }

  Future<void> markGroupMessagesAsRead(String groupId) async {
    String myId = auth.currentUser?.uid ?? "";
    var messages = await db.collection("groups").doc(groupId).collection("messages").where("readStatus", isEqualTo: "unread").get();
    if (messages.docs.isEmpty) return;
    
    WriteBatch batch = db.batch();
    for (var doc in messages.docs) {
      if (doc['senderId'] != myId) batch.update(doc.reference, {"readStatus": "read"});
    }
    await batch.commit();
  }

  Stream<List<ChatModel>> getGroupMessages(String groupId) {
    return db.collection("groups").doc(groupId).collection("messages").orderBy("timestamp", descending: true)
        .snapshots().map((snapshot) => snapshot.docs.map((doc) => ChatModel.fromJson(doc.data())).toList());
  }

  Future<void> reactToGroupMessage(String groupId, String messageId, String emoji) async {
    try {
      await db.collection("groups").doc(groupId).collection("messages").doc(messageId).update({
        "reaction": emoji
      });
    } catch (e) { print("Reaction Error: $e"); }
  }

  // 🔥 SENIOR DEV FIX: Smart Delete Function handles message, image, audio, and video!
  Future<void> deleteGroupMessageForEveryone(String groupId, String messageId, String messageType) async {
    String deletedPlaceholder = "🚫 This message was deleted";

    if (messageType == "image") {
      deletedPlaceholder = "🚫 This image was deleted";
    } else if (messageType == "video") {
      deletedPlaceholder = "🚫 This video was deleted";
    } else if (messageType == "audio") {
      deletedPlaceholder = "🚫 This audio was deleted";
    }

    await db.collection("groups").doc(groupId).collection("messages").doc(messageId).update({
      "message": deletedPlaceholder, 
      "imageUrl": "",
      "replyToText": null,
      "replyToSender": null,
      "reaction": "",
    });
  }

  void cancelReply() => replyingTo.clear();
}