import 'package:cloud_firestore/cloud_firestore.dart'; 
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:cached_network_image/cached_network_image.dart'; 
import 'package:sampark/Config/Images.dart';
import 'package:sampark/Controller/GroupController.dart';
import 'package:sampark/Pages/GroupChat/GroupChat.dart';
import '../../Model/GroupModel.dart';
import 'package:sampark/Controller/ProfileController.dart'; 

class GroupPage extends StatelessWidget {
  const GroupPage({super.key});

  @override
  Widget build(BuildContext context) {
    GroupController groupController = Get.find<GroupController>(); 
    ProfileController profileController = Get.find<ProfileController>(); 
    const Color logoBlue = Color(0xFF3D85C6);
    
    // 🔥 THE LOGIC FIX: Sync exact ID with Chat Room Logic
    String myId = profileController.currentUser.value.id ?? "";

    return StreamBuilder<List<GroupModel>>(
      stream: groupController.getGroupss(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting && !snapshot.hasData) {
          return const Center(child: CircularProgressIndicator(color: logoBlue, strokeWidth: 3));
        }
        if (snapshot.hasError) {
          return const Center(child: Text("Error loading groups"));
        }
        if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return const Center(child: Text("No Groups Yet", style: TextStyle(color: Colors.grey, fontWeight: FontWeight.bold)));
        }

        List<GroupModel> groups = snapshot.data!;

        return ListView.builder(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.only(top: 10, bottom: 80), 
          itemCount: groups.length,
          itemBuilder: (context, index) {
            GroupModel group = groups[index];
            String groupId = group.id ?? "";

            return StreamBuilder<DocumentSnapshot>(
              stream: FirebaseFirestore.instance.collection("groups").doc(groupId).snapshots(),
              builder: (context, groupSnap) {
                
                String liveName = group.name ?? "Group";
                String liveImage = group.profileUrl ?? "";
                String liveLastMsg = group.lastMessage ?? "";
                String liveLastBy = group.lastMessageBy ?? ""; 
                String liveLastByName = ""; 
                String time = "Now";

                if (groupSnap.hasData && groupSnap.data!.exists) {
                  var data = groupSnap.data!.data() as Map<String, dynamic>;
                  liveName = data['name'] ?? liveName;
                  liveImage = data['profileUrl'] ?? data['profileImage'] ?? liveImage;
                  liveLastMsg = data['lastMessage'] ?? liveLastMsg;
                  liveLastBy = data['lastMessageBy'] ?? liveLastBy;
                  
                  if (data.containsKey('lastMessageByName')) {
                    liveLastByName = data['lastMessageByName'] ?? "";
                  }

                  if (data['timeStamp'] != null) {
                    try {
                      DateTime dt = DateTime.parse(data['timeStamp']);
                      time = DateFormat('hh:mm a').format(dt); 
                    } catch (e) { time = "Now"; }
                  }
                }

                // 🔥 ANTI-CLASH LOGIC
                String displayMessage = liveLastMsg;
                if (liveLastMsg.isNotEmpty && liveLastMsg != "Group Created") {
                  if (liveLastBy.isNotEmpty && liveLastBy == myId) {
                     displayMessage = "You: $liveLastMsg";
                  } else if (liveLastByName.isNotEmpty) {
                     String firstName = liveLastByName.split(" ").first;
                     displayMessage = "$firstName: $liveLastMsg";
                  } else {
                     displayMessage = liveLastMsg;
                  }
                }

                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
                  child: InkWell(
                    onTap: () {
                      groupController.markGroupMessagesAsRead(groupId);
                      Get.to(() => GroupChatPage(groupModel: group), transition: Transition.rightToLeft);
                    },
                    borderRadius: BorderRadius.circular(15), 
                    child: GroupChatTile(
                      name: liveName,
                      imageUrl: liveImage, // Passing raw URL, avatar logic handles it below
                      lastChat: displayMessage, 
                      lastTime: time,
                      groupId: groupId, 
                    ),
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

class GroupChatTile extends StatelessWidget {
  final String imageUrl;
  final String name;
  final String lastChat;
  final String lastTime;
  final String groupId;

  const GroupChatTile({
    super.key,
    required this.imageUrl,
    required this.name,
    required this.lastChat,
    required this.lastTime,
    required this.groupId,
  });

  // 🔥 BULLETPROOF AVATAR LOGIC (Fixes Red Screen Crash forever)
  Widget _buildAvatar() {
    String safeUrl = imageUrl.trim();
    if (safeUrl.isEmpty) {
      safeUrl = AssetsImage.defaultProfileUrl; // Fallback image path
    }

    if (safeUrl.startsWith('http') || safeUrl.startsWith('https')) {
      return CachedNetworkImage(
        imageUrl: safeUrl,
        fit: BoxFit.cover,
        placeholder: (context, url) => const Icon(Icons.group, color: Colors.grey, size: 28),
        errorWidget: (context, url, error) => const Icon(Icons.group, color: Colors.grey, size: 28),
      );
    } else {
      return Image.asset(
        safeUrl,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => const Icon(Icons.group, color: Colors.grey, size: 28),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    GroupController groupController = Get.find<GroupController>();

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        border: Border(bottom: BorderSide(color: Colors.grey.withOpacity(0.1), width: 1)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            width: 55,
            height: 55,
            decoration: const BoxDecoration(shape: BoxShape.circle, color: Color(0xFFEEEEEE)),
            child: ClipOval(
              child: _buildAvatar(), // 🔥 Replaced with new safe logic
            ),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16), maxLines: 1, overflow: TextOverflow.ellipsis),
                const SizedBox(height: 4),
                Text(lastChat, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: Colors.grey[600], fontSize: 14)),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(lastTime, style: TextStyle(fontSize: 12, color: Colors.grey[500], fontWeight: FontWeight.w500)),
              const SizedBox(height: 6),
              StreamBuilder<int>(
                stream: groupController.getUnreadGroupMessageCount(groupId),
                builder: (context, snapshot) {
                  if (snapshot.hasData && snapshot.data! > 0) {
                    return Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(borderRadius: BorderRadius.circular(20), color: Colors.green),
                      child: Text(snapshot.data.toString(), style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
                    );
                  }
                  return const SizedBox(height: 18);
                },
              ),
            ],
          ),
        ],
      ),
    );
  }
}