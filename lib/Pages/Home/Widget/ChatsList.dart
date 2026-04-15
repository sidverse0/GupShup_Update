import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:firebase_auth/firebase_auth.dart'; 
import 'package:intl/intl.dart'; 
import 'package:cloud_firestore/cloud_firestore.dart'; 
import 'package:sampark/Config/Images.dart';
import 'package:sampark/Controller/ChatController.dart';
import 'package:sampark/Controller/ContactController.dart';
import 'package:sampark/Controller/ProfileController.dart';
import 'package:sampark/Pages/Chat/ChatPage.dart';
import 'package:sampark/Pages/Home/Widget/ChatTile.dart';
import '../../../Model/ChatRoomModel.dart';
import '../../../Model/UserMode.dart'; 

class ChatList extends StatelessWidget {
  const ChatList({super.key});

  @override
  Widget build(BuildContext context) {
    ContactController contactController = Get.put(ContactController());
    ProfileController profileController = Get.put(ProfileController());
    ChatController chatController = Get.put(ChatController());
    
    return StreamBuilder<List<ChatRoomModel>>(
      stream: contactController.getChatRoom(), // 🔥 Ye stream har room change par naya List<ChatRoomModel> degi
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return Center(child: Text('Error: ${snapshot.error}'));
        }
        
        List<ChatRoomModel>? chats = snapshot.data;

        final String? currentUid = FirebaseAuth.instance.currentUser?.uid;

        if (chats != null && currentUid != null) {
          chats = chats.where((chat) {
            if (chat.sender == null || chat.receiver == null) return false; 
            var targetUser = (chat.receiver!.id == currentUid) ? chat.sender! : chat.receiver!;
            return targetUser.id != currentUid;
          }).toList();
        }

        if (chats == null || chats.isEmpty) return const SizedBox(); 

        final validChats = chats;

        return ListView.builder(
          itemCount: validChats.length,
          physics: const BouncingScrollPhysics(), 
          itemBuilder: (context, index) {
            var chat = validChats[index]; 
            
            if (chat.sender == null || chat.receiver == null || currentUid == null) return const SizedBox();

            var targetUser = (chat.receiver!.id == currentUid) ? chat.sender! : chat.receiver!;

            String timeText = "";
            if (chat.lastMessageTimestamp != null && chat.lastMessageTimestamp!.isNotEmpty) {
              try {
                DateTime dt = DateTime.parse(chat.lastMessageTimestamp!);
                timeText = DateFormat('hh:mm a').format(dt);
              } catch (e) {
                timeText = chat.lastMessageTimestamp!;
              }
            }

            // 🔥 MASTER FIX: LIVE INJECTOR STREAM
            // Ye stream bas User ki online/offline status aur name/photo ke liye zaroori hai
            return StreamBuilder<DocumentSnapshot>(
              stream: FirebaseFirestore.instance.collection("users").doc(targetUser.id).snapshots(),
              builder: (context, userSnapshot) {
                
                UserModel liveUser = targetUser; // Fallback to old data
                
                if (userSnapshot.hasData && userSnapshot.data!.exists) {
                  var data = userSnapshot.data!.data() as Map<String, dynamic>;
                  liveUser = UserModel.fromJson(data); 
                }

                return InkWell(
                  onTap: () {
                    chatController.markMessagesAsRead(chat.id!);
                    Get.to(() => ChatPage(userModel: liveUser));
                  },
                  child: ChatTile(
                    imageUrl: liveUser.profileImage ?? AssetsImage.defaultProfileUrl,
                    name: liveUser.name ?? "User",
                    lastChat: chat.lastMessage ?? "",
                    lastTime: timeText,
                    roomId: chat.id,
                    targetUserId: liveUser.id, 
                    // 🔥 SENIOR DEV OPTIMIZATION: Extracting directly from the main stream's model. Fast & cheap!
                    lastMessageBy: chat.lastMessageBy,
                    lastMessageStatus: chat.lastMessageStatus,
                  ),
                );
              }
            );
          },
        );
      },
    );
  }
}