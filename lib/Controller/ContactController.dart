import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart'; 
import 'package:get/get.dart';
import 'package:sampark/Model/ChatRoomModel.dart';
import 'package:sampark/Model/UserMode.dart';

class ContactController extends GetxController {
  final db = FirebaseFirestore.instance;
  final auth = FirebaseAuth.instance;
  RxBool isLoading = false.obs;
  
  RxList<UserModel> userList = <UserModel>[].obs; 
  RxList<ChatRoomModel> chatRoomList = <ChatRoomModel>[].obs;
  
  RxList<UserModel> friendList = <UserModel>[].obs;
  RxList<UserModel> pendingRequests = <UserModel>[].obs;

  @override
  void onInit() {
    super.onInit();
    userList.bindStream(getAllUsers());
    friendList.bindStream(getFriends());
    chatRoomList.bindStream(getChatRoom()); 
    
    // Connection Request Listener for In-App Notifications
    getReceivedRequests().listen((requests) {
      if (requests.isNotEmpty) {
        Get.snackbar(
          "New Connection Request",
          "${requests.last.name} wants to connect with you!",
          snackPosition: SnackPosition.TOP,
          backgroundColor: Colors.orangeAccent,
          colorText: Colors.white,
          duration: const Duration(seconds: 5),
          margin: const EdgeInsets.all(15),
          icon: const Icon(Icons.person_add_alt_1_rounded, color: Colors.white),
        );
      }
    });
  }

  // ==========================================
  // 🔥 THE "LIVE PIPE" FOR UI WIDGETS
  // ==========================================
  Stream<UserModel> getUserLiveStream(String uid) {
    if (uid.isEmpty) return const Stream.empty(); // 🔥 NULL SHIELD
    return db.collection("users").doc(uid).snapshots().map((doc) => UserModel.fromJson(doc.data()!));
  }

  // --- PHASE 4: BLOCK/UNBLOCK SYSTEM ---

  Future<void> blockUser(String targetId) async {
    if (auth.currentUser == null) return; // 🔥 NULL SHIELD
    String myId = auth.currentUser!.uid;
    try {
      await db.collection("users").doc(myId).collection("blockedUsers").doc(targetId).set({
        'blockedAt': DateTime.now().toIso8601String(),
      });
      Get.snackbar("Success", "User has been blocked", 
          backgroundColor: Colors.black87, colorText: Colors.white);
    } catch (e) {
      Get.snackbar("Error", "Failed to block user");
    }
  }

  Future<void> unblockUser(String targetId) async {
    if (auth.currentUser == null) return; // 🔥 NULL SHIELD
    String myId = auth.currentUser!.uid;
    try {
      await db.collection("users").doc(myId).collection("blockedUsers").doc(targetId).delete();
      Get.snackbar("Success", "User has been unblocked", 
          backgroundColor: Colors.green, colorText: Colors.white);
    } catch (e) {
      Get.snackbar("Error", "Failed to unblock user");
    }
  }

  Stream<bool> isBlockedStream(String targetId) {
    if (auth.currentUser == null) return Stream.value(false); // 🔥 NULL SHIELD
    String myId = auth.currentUser!.uid;
    return db.collection("users").doc(myId).collection("blockedUsers").doc(targetId).snapshots().map((doc) => doc.exists);
  }

  Stream<bool> amIBlockedStream(String targetId) {
    if (auth.currentUser == null) return Stream.value(false); // 🔥 NULL SHIELD
    String myId = auth.currentUser!.uid;
    return db.collection("users").doc(targetId).collection("blockedUsers").doc(myId).snapshots().map((doc) => doc.exists);
  }

  // --- PHASE 3: THE SECURE CONNECTION SYSTEM ---

  Future<UserModel?> searchUserById(String gupshupId) async {
    isLoading.value = true;
    try {
      var result = await db.collection("users").where("gupshupId", isEqualTo: gupshupId).get();
      if (result.docs.isNotEmpty) {
        return UserModel.fromJson(result.docs.first.data());
      }
      return null;
    } catch (e) {
      if (kDebugMode) print("Search Error: $e");
      return null;
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> sendConnectionRequest(UserModel targetUser) async {
    if (auth.currentUser == null) return; // 🔥 NULL SHIELD
    String myId = auth.currentUser!.uid;
    String targetId = targetUser.id!;

    if (myId == targetId) {
      Get.snackbar("Action Denied", "You cannot send a request to yourself!",
          backgroundColor: Colors.redAccent, colorText: Colors.white);
      return;
    }

    try {
      var friendDoc = await db.collection("users").doc(myId).collection("friends").doc(targetId).get();
      if (friendDoc.exists) {
        Get.snackbar("Notice", "You are already friends with ${targetUser.name}");
        return;
      }

      var sentCheck = await db.collection("users").doc(myId).collection("sentRequests").doc(targetId).get();
      if (sentCheck.exists) {
        Get.snackbar("Pending", "Request is already pending for approval.");
        return;
      }

      var receivedCheck = await db.collection("users").doc(myId).collection("receivedRequests").doc(targetId).get();
      
      if (receivedCheck.exists) {
        await acceptRequest(targetUser); 
      } else {
        await db.collection("users").doc(myId).collection("sentRequests").doc(targetId).set(targetUser.toJson());
        UserModel currentUserData = await _getCurrentUserInfo();
        await db.collection("users").doc(targetId).collection("receivedRequests").doc(myId).set(currentUserData.toJson());
        Get.snackbar("Success", "Request sent to ${targetUser.name}");
      }
    } catch (e) {
      Get.snackbar("Error", "Could not process request");
    }
  }

  Future<void> acceptRequest(UserModel requesterUser) async {
    if (auth.currentUser == null) return; // 🔥 NULL SHIELD
    String myId = auth.currentUser!.uid;
    String requesterId = requesterUser.id!;
    try {
      await db.collection("users").doc(myId).collection("friends").doc(requesterId).set(requesterUser.toJson());
      UserModel currentUserData = await _getCurrentUserInfo();
      await db.collection("users").doc(requesterId).collection("friends").doc(myId).set(currentUserData.toJson());
      await db.collection("users").doc(myId).collection("receivedRequests").doc(requesterId).delete();
      await db.collection("users").doc(requesterId).collection("sentRequests").doc(myId).delete();
      Get.snackbar("Connected!", "You are now friends with ${requesterUser.name}");
    } catch (e) {
      Get.snackbar("Error", "Failed to accept request");
    }
  }

  Future<void> saveContact(UserModel user) async {
    if (auth.currentUser == null || user.id == auth.currentUser?.uid) return; // 🔥 NULL SHIELD
    try {
      await db.collection("users").doc(auth.currentUser!.uid).collection("friends").doc(user.id).set(user.toJson());
    } catch (ex) {
      if (kDebugMode) print("Error: $ex");
    }
  }

  Stream<List<UserModel>> getContacts() {
    return getFriends(); 
  }

  Future<void> getUserList() async {
    return;
  }

  Future<UserModel> _getCurrentUserInfo() async {
    if (auth.currentUser == null) return UserModel(); // 🔥 NULL SHIELD
    var doc = await db.collection("users").doc(auth.currentUser!.uid).get();
    return UserModel.fromJson(doc.data()!);
  }

  // ==========================================
  // 🔥 PARALLEL LIVE FETCHING STREAMS (WITH NULL SHIELDS)
  // ==========================================

  Stream<List<UserModel>> getFriends() {
    if (auth.currentUser == null) return Stream.value([]); // 🔥 NULL SHIELD
    return db.collection("users").doc(auth.currentUser!.uid).collection("friends").snapshots().asyncMap((snapshot) async {
      var futures = snapshot.docs.map((doc) => db.collection("users").doc(doc.id).get());
      var liveDocs = await Future.wait(futures);
      return liveDocs.where((d) => d.exists).map((d) => UserModel.fromJson(d.data()!)).toList();
    });
  }

  Stream<List<UserModel>> getReceivedRequests() {
    if (auth.currentUser == null) return Stream.value([]); // 🔥 NULL SHIELD
    return db.collection("users").doc(auth.currentUser!.uid).collection("receivedRequests").snapshots().asyncMap((snapshot) async {
      var futures = snapshot.docs.map((doc) => db.collection("users").doc(doc.id).get());
      var liveDocs = await Future.wait(futures);
      return liveDocs.where((d) => d.exists).map((d) => UserModel.fromJson(d.data()!)).toList();
    });
  }

  Stream<List<UserModel>> getAllUsers() {
    if (auth.currentUser == null) return Stream.value([]); // 🔥 NULL SHIELD
    return db.collection("users").snapshots().map((snapshot) {
      return snapshot.docs
          .map((doc) => UserModel.fromJson(doc.data()))
          .where((user) => user.id != auth.currentUser?.uid)
          .toList();
    });
  }

  Stream<List<ChatRoomModel>> getChatRoom() {
    if (auth.currentUser == null) return Stream.value([]); // 🔥 NULL SHIELD
    return db
        .collection('chats')
        .orderBy("timestamp", descending: true)
        .snapshots()
        .map((snapshot) {
          return snapshot.docs
            .map((doc) => ChatRoomModel.fromJson(doc.data()))
            .where((chatRoom) => chatRoom.id != null && chatRoom.id!.contains(auth.currentUser!.uid))
            .toList();
        });
  }
}