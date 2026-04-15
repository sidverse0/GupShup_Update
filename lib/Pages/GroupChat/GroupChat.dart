import 'dart:io';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:cloud_firestore/cloud_firestore.dart'; 
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:sampark/Config/Images.dart';
import 'package:sampark/Controller/GroupController.dart';
import 'package:sampark/Controller/ProfileController.dart';
import 'package:sampark/Model/GroupModel.dart';
import 'package:sampark/Pages/Chat/Widgets/ChatBubble.dart';
import 'package:sampark/Pages/GroupChat/GroupTypeMessage.dart';
import 'package:sampark/Pages/GroupInfo/GroupInfo.dart';
// 🔥 IMPORT FOR TRACKER
import 'package:sampark/main.dart'; 

class GroupChatPage extends StatefulWidget {
  final GroupModel groupModel;
  const GroupChatPage({super.key, required this.groupModel});

  @override
  State<GroupChatPage> createState() => _GroupChatPageState();
}

class _GroupChatPageState extends State<GroupChatPage> {
  final GroupController groupController = Get.find<GroupController>();
  final ProfileController profileController = Get.find<ProfileController>();

  @override
  void initState() {
    super.initState();
    // ==========================================
    // 🔥 SMART MUTE LOGIC: TURN ON TRACKER
    // ==========================================
    ActiveChatTracker.activeRoomId = widget.groupModel.id!;
    debugPrint("✅ Smart Tracker ON: Active Group Room is ${widget.groupModel.id}");
  }

  @override
  void dispose() {
    // ==========================================
    // 🔥 SMART MUTE LOGIC: TURN OFF TRACKER
    // ==========================================
    ActiveChatTracker.activeRoomId = "";
    debugPrint("🚫 Smart Tracker OFF: Active Room Reset");
    super.dispose();
  }

  void showReactionPopup(BuildContext context, String messageId, Offset tapPosition) {
    showDialog(
      context: context,
      barrierColor: Colors.black12, 
      builder: (context) {
        return Stack(
          children: [
            Positioned(
              top: tapPosition.dy - 80, 
              left: tapPosition.dx > 200 ? null : 20, 
              right: tapPosition.dx > 200 ? 20 : null,
              child: Material(
                color: Colors.transparent,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(35),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.12),
                        blurRadius: 15,
                        spreadRadius: 2,
                        offset: const Offset(0, 5),
                      )
                    ],
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: ['❤️', '😂', '😮', '😢', '👍'].map((emoji) {
                      return GestureDetector(
                        onTap: () {
                          groupController.reactToGroupMessage(widget.groupModel.id!, messageId, emoji);
                          Get.back(); 
                        },
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          child: Text(emoji, style: const TextStyle(fontSize: 28)),
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  String _getDateSeparatorText(DateTime messageDate) {
    DateTime now = DateTime.now();
    DateTime today = DateTime(now.year, now.month, now.day);
    DateTime yesterday = today.subtract(const Duration(days: 1));
    DateTime msgDateOnly = DateTime(messageDate.year, messageDate.month, messageDate.day);

    if (msgDateOnly == today) return "Today";
    if (msgDateOnly == yesterday) return "Yesterday";
    return DateFormat('MMM dd, yyyy').format(messageDate);
  }

  String getLiveMemberNames(List membersData) {
    if (membersData.isEmpty) return "";
    List<String> names = membersData
        .map((m) => m['id'] == profileController.currentUser.value.id ? "You" : (m['name'] ?? "User"))
        .cast<String>()
        .toList();
    return names.join(", ");
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF9F5F0), 
      resizeToAvoidBottomInset: true, 
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 1, 
        shadowColor: Colors.black.withOpacity(0.1),
        titleSpacing: 0,
        leadingWidth: 40,
        leading: IconButton(
          onPressed: () => Get.back(),
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.black87, size: 20),
        ),
        title: StreamBuilder<DocumentSnapshot>(
          stream: FirebaseFirestore.instance.collection("groups").doc(widget.groupModel.id).snapshots(),
          builder: (context, snapshot) {
            String liveName = widget.groupModel.name ?? "Group";
            String liveImage = widget.groupModel.profileUrl ?? "";
            String subtitle = ""; 

            if (snapshot.hasData && snapshot.data!.exists) {
              var data = snapshot.data!.data() as Map<String, dynamic>;
              liveName = data['name'] ?? liveName;
              liveImage = data['profileUrl'] ?? liveImage;
              subtitle = getLiveMemberNames(data['members'] ?? []);
            }

            return InkWell(
              onTap: () => Get.to(() => GroupInfo(groupModel: widget.groupModel)),
              child: Row(
                children: [
                  Hero(
                    tag: widget.groupModel.id!,
                    child: ClipOval(
                      child: SizedBox(
                        width: 38, height: 38,
                        child: CachedNetworkImage(
                          imageUrl: liveImage.isEmpty ? AssetsImage.defaultProfileUrl : liveImage,
                          fit: BoxFit.cover,
                          placeholder: (context, url) => Container(color: Colors.grey[200]),
                          errorWidget: (context, url, error) => const Icon(Icons.group, color: Colors.grey),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          liveName,
                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black87),
                          overflow: TextOverflow.ellipsis,
                        ),
                        if (subtitle.isNotEmpty)
                          Text(
                            subtitle,
                            style: const TextStyle(fontSize: 11, color: Colors.grey, fontWeight: FontWeight.w400),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          }
        ),
      ),
      
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: StreamBuilder(
                stream: groupController.getGroupMessages(widget.groupModel.id!),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting && !snapshot.hasData) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (!snapshot.hasData || snapshot.data!.isEmpty) {
                    return const Center(child: Text("Start the conversation!", style: TextStyle(color: Colors.grey)));
                  }

                  var messages = snapshot.data!;
                  messages.sort((a, b) {
                    DateTime timeA = DateTime.parse(a.timestamp ?? DateTime.now().toIso8601String());
                    DateTime timeB = DateTime.parse(b.timestamp ?? DateTime.now().toIso8601String());
                    return timeB.compareTo(timeA); 
                  });

                  return ListView.builder(
                    reverse: true,
                    itemCount: messages.length,
                    padding: const EdgeInsets.symmetric(vertical: 10), 
                    physics: const BouncingScrollPhysics(),
                    itemBuilder: (context, index) {
                      var msg = messages[index];
                      DateTime msgDate = DateTime.parse(msg.timestamp!);
                      String time = DateFormat('hh:mm a').format(msgDate);
                      
                      bool isMe = msg.senderId == profileController.currentUser.value.id;
                      
                      bool showDateSeparator = false;
                      if (index == messages.length - 1) {
                        showDateSeparator = true; 
                      } else {
                        var prevMsg = messages[index + 1]; 
                        DateTime prevMsgDate = DateTime.parse(prevMsg.timestamp!);
                        if (msgDate.year != prevMsgDate.year || msgDate.month != prevMsgDate.month || msgDate.day != prevMsgDate.day) {
                          showDateSeparator = true;
                        }
                      }

                      bool isConsecutiveMessage = false;
                      if (index < messages.length - 1) {
                         var nextMsgInList = messages[index + 1]; 
                         if (nextMsgInList.senderId == msg.senderId && !showDateSeparator) {
                             isConsecutiveMessage = true;
                         }
                      }

                      return Column(
                        crossAxisAlignment: isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
                        children: [
                          if (showDateSeparator)
                            Center(
                              child: Container(
                                margin: const EdgeInsets.symmetric(vertical: 12),
                                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(15),
                                  boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 3, offset: const Offset(0, 1))]
                                ),
                                child: Text(_getDateSeparatorText(msgDate), style: TextStyle(fontSize: 12, color: Colors.grey.shade600, fontWeight: FontWeight.w600)),
                              ),
                            ),

                          if (!isMe && !isConsecutiveMessage)
                            Padding(
                              padding: const EdgeInsets.only(left: 10, bottom: 4, top: 12),
                              child: Row(
                                children: [
                                  StreamBuilder<DocumentSnapshot>(
                                    stream: FirebaseFirestore.instance.collection("users").doc(msg.senderId).snapshots(),
                                    builder: (context, userSnap) {
                                      String userImg = AssetsImage.defaultProfileUrl;
                                      if (userSnap.hasData && userSnap.data!.exists) {
                                        userImg = userSnap.data!.get('profileImage') ?? userImg;
                                      }
                                      return CircleAvatar(
                                        radius: 12,
                                        backgroundImage: CachedNetworkImageProvider(userImg),
                                      );
                                    }
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    msg.senderName ?? "User",
                                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: Color(0xFF68B984), letterSpacing: 0.3), 
                                  ),
                                ],
                              ),
                            ),
                          
                          // ==========================================
                          // 🔥 SENIOR DEV FIX: GESTURE CONFLICT RESOLVED
                          // ==========================================
                          Builder(
                            builder: (context) {
                              Offset? lastTapPosition;
                              return Listener(
                                onPointerDown: (event) {
                                  lastTapPosition = event.position; // Position track silently
                                },
                                child: Padding(
                                  padding: EdgeInsets.only(top: (!isConsecutiveMessage && isMe) ? 8.0 : 0.0),
                                  child: ChatBubble(
                                    message: msg.message ?? "",
                                    imageUrl: msg.imageUrl ?? "",
                                    isComming: !isMe,
                                    status: "read",
                                    time: time,
                                    replyToText: msg.replyToText,
                                    replyToSender: msg.replyToSender,
                                    reaction: msg.reaction,
                                    messageId: msg.id!, 
                                    
                                    // 🔥 Single Tap Fix
                                    onReactionTap: () {
                                      if (lastTapPosition != null) {
                                        showReactionPopup(context, msg.id!, lastTapPosition!);
                                      }
                                    },
                                    
                                    // 🔥 SENIOR DEV FIX: Smart Reply Text Formatter
                                    onReplyDoubleTap: () {
                                      String rawMsg = msg.message ?? "";
                                      String replyText = "Message";
                                      
                                      if (rawMsg.startsWith("[AUDIO]") || rawMsg.startsWith("[AUDIO_UPLOADING]")) {
                                        replyText = "🎙️ Voice Message";
                                      } else if (rawMsg.startsWith("[VIDEO]") || rawMsg.startsWith("[VIDEO_UPLOADING]")) {
                                        replyText = "🎥 Video";
                                      } else if (msg.imageUrl != null && msg.imageUrl!.isNotEmpty) {
                                        replyText = "📷 Image";
                                      } else {
                                        replyText = rawMsg;
                                      }

                                      groupController.replyingTo.value = {"sender": isMe ? "You" : (msg.senderName ?? "User"), "text": replyText};
                                    },
                                    
                                    // 🔥 SENIOR DEV FIX: Using String msgType instead of bool isImg
                                    onDeleteLongPress: (mid, msgType) {
                                      groupController.deleteGroupMessageForEveryone(widget.groupModel.id!, mid, msgType);
                                    },
                                  ),
                                ),
                              );
                            }
                          ),
                        ],
                      );
                    },
                  );
                },
              ),
            ),

            Obx(() => (groupController.selectedImagePath.value != "")
                ? Container(
                    margin: const EdgeInsets.all(15),
                    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 10, offset: const Offset(0, -2))]),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(20),
                      child: Stack(
                        children: [
                          Image.file(File(groupController.selectedImagePath.value), height: 250, width: double.infinity, fit: BoxFit.cover),
                          Positioned(
                            right: 10, top: 10,
                            child: CircleAvatar(
                              backgroundColor: Colors.black54,
                              child: IconButton(onPressed: () => groupController.selectedImagePath.value = "", icon: const Icon(Icons.close, color: Colors.white)),
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                : const SizedBox()),

            Obx(() => GroupTypeMessage(
              groupModel: widget.groupModel,
              replyingTo: groupController.replyingTo.isEmpty ? null : groupController.replyingTo,
              onCancelReply: () => groupController.cancelReply(),
            )),
          ],
        ),
      ),
    );
  }
}