import 'dart:io';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_database/firebase_database.dart'; 
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:sampark/Config/Images.dart';
import 'package:sampark/Controller/ChatController.dart';
import 'package:sampark/Controller/ContactController.dart'; 
import 'package:sampark/Controller/ProfileController.dart';
import 'package:sampark/Model/UserMode.dart';

import 'package:zego_uikit_prebuilt_call/zego_uikit_prebuilt_call.dart';
import 'package:zego_uikit/zego_uikit.dart'; 

import 'package:sampark/Pages/Chat/Widgets/ChatBubble.dart';
import 'package:sampark/Pages/Chat/Widgets/TypeMessage.dart';
import 'package:sampark/Pages/UserProfile/ProfilePage.dart';
// 🔥 IMPORT FOR TRACKER
import 'package:sampark/main.dart'; 

class ChatPage extends StatefulWidget {
  final UserModel userModel;
  const ChatPage({super.key, required this.userModel});

  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {
  Map<String, dynamic>? replyingToMessage; 
  final ChatController chatController = Get.put(ChatController());

  @override
  void initState() {
    super.initState();
    // ==========================================
    // 🔥 SMART MUTE LOGIC: TURN ON TRACKER
    // ==========================================
    String currentRoomId = chatController.getRoomId(widget.userModel.id!);
    ActiveChatTracker.activeRoomId = currentRoomId;
    debugPrint("✅ Smart Tracker ON: Active Room is $currentRoomId");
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

  void cancelReply() {
    setState(() {
      replyingToMessage = null;
    });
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
                          chatController.reactToMessage(widget.userModel.id!, messageId, emoji);
                          Get.back(); 
                        },
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          child: Text(
                            emoji, 
                            style: const TextStyle(fontSize: 28),
                          ),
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

  String formatLastSeen(dynamic lastSeenData) {
    if (lastSeenData == null) return "Offline";
    try {
      DateTime lastSeen;
      if (lastSeenData is int) {
        lastSeen = DateTime.fromMillisecondsSinceEpoch(lastSeenData).toLocal();
      } 
      else if (lastSeenData is String && lastSeenData.isNotEmpty) {
        lastSeen = DateTime.parse(lastSeenData).toLocal();
      } else {
        return "Offline";
      }

      DateTime now = DateTime.now();
      Duration difference = now.difference(lastSeen);

      if (difference.inMinutes < 1) return "last seen just now";
      if (difference.inMinutes < 60) return "last seen ${difference.inMinutes} min ago";
      if (difference.inHours < 24 && now.day == lastSeen.day) {
        return "last seen today at ${DateFormat('hh:mm a').format(lastSeen)}";
      }
      return "last seen on ${DateFormat('dd MMM, hh:mm a').format(lastSeen)}";
    } catch (e) {
      return "Offline";
    }
  }

  String _getDateSeparatorText(DateTime messageDate) {
    DateTime now = DateTime.now();
    DateTime today = DateTime(now.year, now.month, now.day);
    DateTime yesterday = today.subtract(const Duration(days: 1));
    DateTime msgDateOnly = DateTime(messageDate.year, messageDate.month, messageDate.day);

    if (msgDateOnly == today) {
      return "Today";
    } else if (msgDateOnly == yesterday) {
      return "Yesterday";
    } else {
      return DateFormat('MMM dd, yyyy').format(messageDate);
    }
  }

  Widget _buildSkeletonChat() {
    return ListView.builder(
      reverse: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.only(top: 15, bottom: 15),
      itemCount: 6,
      itemBuilder: (context, index) {
        bool isMe = index % 2 != 0; 
        return Align(
          alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
          child: Container(
            margin: EdgeInsets.only(
              bottom: 15,
              left: isMe ? 50 : 10,
              right: isMe ? 10 : 50,
            ),
            height: index == 2 ? 80 : 45, 
            width: index == 0 ? 120 : (index == 1 ? 200 : 160),
            decoration: BoxDecoration(
              color: isMe ? const Color(0xFFE3F5EB).withOpacity(0.5) : Colors.white.withOpacity(0.6),
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(isMe ? 15 : 0),
                topRight: Radius.circular(isMe ? 0 : 15),
                bottomLeft: const Radius.circular(15),
                bottomRight: const Radius.circular(15),
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    ProfileController profileController = Get.put(ProfileController());
    ContactController contactController = Get.put(ContactController());

    const Color logoGreen = Color(0xFF68B984);
    const Color logoBlue = Color(0xFF3D85C6);

    return StreamBuilder<bool>(
      stream: contactController.isBlockedStream(widget.userModel.id!),
      builder: (context, iBlockedSnapshot) {
        bool iHaveBlocked = iBlockedSnapshot.data ?? false;

        return StreamBuilder<bool>(
          stream: contactController.amIBlockedStream(widget.userModel.id!),
          builder: (context, amIBlockedSnapshot) {
            bool amIBlocked = amIBlockedSnapshot.data ?? false;
            bool isBlockActive = iHaveBlocked || amIBlocked;

            return Scaffold(
              backgroundColor: const Color(0xFFF9F5F0), 
              appBar: AppBar(
                backgroundColor: Colors.white,
                elevation: 0, 
                titleSpacing: 0, 
                toolbarHeight: 65, 
                automaticallyImplyLeading: false, 
                title: InkWell(
                  onTap: () => Get.to(() => UserProfilePage(userModel: widget.userModel)),
                  child: Padding(
                    padding: const EdgeInsets.only(left: 15), 
                    child: Row(
                      children: [
                        ClipOval(
                          child: Container(
                            width: 44, 
                            height: 44, 
                            color: Colors.grey[200], 
                            child: StreamBuilder<DocumentSnapshot>(
                              stream: FirebaseFirestore.instance.collection("users").doc(widget.userModel.id).snapshots(),
                              builder: (context, snapshot) {
                                String imageUrl = widget.userModel.profileImage ?? AssetsImage.defaultProfileUrl;
                                
                                if (snapshot.hasData && snapshot.data!.exists) {
                                  var data = snapshot.data!.data() as Map<String, dynamic>?;
                                  if (data != null && data['profileImage'] != null && data['profileImage'].toString().isNotEmpty) {
                                    imageUrl = data['profileImage'];
                                  }
                                }

                                return CachedNetworkImage(
                                  imageUrl: imageUrl.isEmpty ? AssetsImage.defaultProfileUrl : imageUrl,
                                  fit: BoxFit.cover,
                                  cacheKey: imageUrl.isEmpty ? AssetsImage.defaultProfileUrl : imageUrl,
                                  fadeInDuration: Duration.zero,
                                  fadeOutDuration: Duration.zero,
                                  placeholder: (context, url) => Container(color: Colors.transparent),
                                  errorWidget: (context, url, error) => const Icon(Icons.person, color: Colors.grey, size: 28),
                                );
                              }
                            ),
                          ),
                        ),
                        const SizedBox(width: 14), 
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              StreamBuilder<DocumentSnapshot>(
                                stream: FirebaseFirestore.instance.collection("users").doc(widget.userModel.id).snapshots(),
                                builder: (context, snapshot) {
                                  String currentName = widget.userModel.name ?? "User";
                                  if (snapshot.hasData && snapshot.data!.exists) {
                                    var data = snapshot.data!.data() as Map<String, dynamic>?;
                                    if (data != null && data['name'] != null && data['name'].toString().isNotEmpty) {
                                      currentName = data['name'];
                                    }
                                  }
                                  return Text(
                                    currentName, 
                                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black87),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  );
                                }
                              ),
                              const SizedBox(height: 2),
                              if (!isBlockActive)
                                StreamBuilder<bool>(
                                  stream: chatController.getTypingStatus(widget.userModel.id!),
                                  builder: (context, typingSnapshot) {
                                    if (typingSnapshot.data == true) {
                                      return const Text("typing...", style: TextStyle(fontSize: 12, color: logoGreen, fontWeight: FontWeight.bold));
                                    }
                                    
                                    return StreamBuilder<DatabaseEvent>(
                                      stream: FirebaseDatabase.instance.ref("status/${widget.userModel.id!}").onValue,
                                      builder: (context, statusSnapshot) {
                                        if (!statusSnapshot.hasData || statusSnapshot.data?.snapshot.value == null) {
                                          return const SizedBox(); 
                                        }
                                        
                                        var userData = statusSnapshot.data!.snapshot.value as Map<dynamic, dynamic>?;
                                        String status = userData?['status'] ?? "Offline";
                                        dynamic lastSeenData = userData?['lastSeen'];
                                        
                                        return Text(
                                          status == "Online" ? "Online" : formatLastSeen(lastSeenData),
                                          style: TextStyle(
                                            fontSize: 12, 
                                            color: status == "Online" ? logoGreen : Colors.grey.shade600
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        );
                                      },
                                    );
                                  },
                                )
                              else
                                const Text("Privacy Protected", style: TextStyle(fontSize: 11, color: Colors.grey)),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                actions: [
                  if (!isBlockActive) ...[
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 5),
                      child: ZegoSendCallInvitationButton(
                        isVideoCall: false,
                        resourceID: "zego_data", 
                        invitees: [ZegoUIKitUser(id: widget.userModel.id!, name: widget.userModel.name ?? "User")],
                        iconSize: const Size(30, 30), 
                        buttonSize: const Size(50, 50), 
                        onPressed: (String code, String message, List<String> errorInvitees) async {
                          await chatController.callAction(widget.userModel, profileController.currentUser.value, "audio");
                        },
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(right: 10),
                      child: ZegoSendCallInvitationButton(
                        isVideoCall: true,
                        resourceID: "zego_data", 
                        invitees: [ZegoUIKitUser(id: widget.userModel.id!, name: widget.userModel.name ?? "User")],
                        iconSize: const Size(30, 30), 
                        buttonSize: const Size(50, 50), 
                        onPressed: (String code, String message, List<String> errorInvitees) async {
                          await chatController.callAction(widget.userModel, profileController.currentUser.value, "video");
                        },
                      ),
                    ),
                  ]
                ],
                bottom: PreferredSize(
                  preferredSize: const Size.fromHeight(1.0),
                  child: Container(
                    color: Colors.grey.shade300,
                    height: 1.0,
                  ),
                ),
              ),
              body: SafeArea(
                bottom: true,
                child: Column(
                  children: [
                    Expanded(
                      child: StreamBuilder(
                        stream: chatController.getMessages(widget.userModel.id!),
                        builder: (context, snapshot) {
                          if (!snapshot.hasData) return _buildSkeletonChat(); 
                          
                          return ListView.builder(
                            reverse: true,
                            padding: const EdgeInsets.only(top: 15, bottom: 15),
                            itemCount: snapshot.data!.length,
                            itemBuilder: (context, index) {
                              var msg = snapshot.data![index];
                              DateTime msgDate = DateTime.parse(msg.timestamp!);
                              String time = DateFormat('hh:mm a').format(msgDate);
                              bool isComing = msg.receiverId == profileController.currentUser.value.id;

                              if (isComing && msg.readStatus != "read") {
                                WidgetsBinding.instance.addPostFrameCallback((_) {
                                  chatController.markMessageAsRead(widget.userModel.id!, msg.id!);
                                });
                              }

                              bool showDateSeparator = false;
                              if (index == snapshot.data!.length - 1) {
                                showDateSeparator = true; 
                              } else {
                                var prevMsg = snapshot.data![index + 1]; 
                                DateTime prevMsgDate = DateTime.parse(prevMsg.timestamp!);
                                if (msgDate.year != prevMsgDate.year || 
                                    msgDate.month != prevMsgDate.month || 
                                    msgDate.day != prevMsgDate.day) {
                                  showDateSeparator = true;
                                }
                              }

                              return Column(
                                children: [
                                  if (showDateSeparator)
                                    Container(
                                      margin: const EdgeInsets.symmetric(vertical: 12),
                                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                                      decoration: BoxDecoration(
                                        color: Colors.white,
                                        borderRadius: BorderRadius.circular(15),
                                        boxShadow: [
                                          BoxShadow(
                                            color: Colors.black.withOpacity(0.04),
                                            blurRadius: 3,
                                            offset: const Offset(0, 1),
                                          )
                                        ]
                                      ),
                                      child: Text(
                                        _getDateSeparatorText(msgDate),
                                        style: TextStyle(
                                          fontSize: 12, 
                                          color: Colors.grey.shade600, 
                                          fontWeight: FontWeight.w600
                                        ),
                                      ),
                                    ),
                                  
                                  Builder(
                                    builder: (context) {
                                      Offset? lastTapPosition;
                                      return Listener(
                                        onPointerDown: (event) {
                                          lastTapPosition = event.position;
                                        },
                                        child: ChatBubble(
                                          message: msg.message ?? "",
                                          imageUrl: msg.imageUrl ?? "",
                                          isComming: isComing,
                                          status: msg.readStatus ?? "",
                                          time: time,
                                          replyToSender: msg.replyToSender,
                                          replyToText: msg.replyToText,
                                          reaction: msg.reaction,
                                          messageId: msg.id!, 
                                          
                                          onReactionTap: () {
                                            if (!isBlockActive && lastTapPosition != null) {
                                              showReactionPopup(context, msg.id!, lastTapPosition!);
                                            }
                                          },
                                          
                                          onReplyDoubleTap: () {
                                            if (!isBlockActive) {
                                              setState(() {
                                                // 🔥 SENIOR DEV FIX: Smart Reply Text Formatter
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

                                                replyingToMessage = {
                                                  "messageId": msg.id,
                                                  "sender": isComing ? (widget.userModel.name ?? "User") : "You",
                                                  "text": replyText,
                                                };
                                              });
                                            }
                                          },
                                          
                                          onDeleteLongPress: (mid, msgType) {
                                            chatController.deleteMessageForEveryone(widget.userModel.id!, mid, msgType);
                                          },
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
                    
                    if (isBlockActive)
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 25),
                        margin: const EdgeInsets.all(15),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [
                            BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)
                          ]
                        ),
                        child: Column(
                          children: [
                            Icon(Icons.block_flipped, color: Colors.red.shade300, size: 30),
                            const SizedBox(height: 10),
                            Text(
                              iHaveBlocked 
                                  ? "You blocked this contact." 
                                  : "You have been blocked by this user.",
                              textAlign: TextAlign.center,
                              style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.black87),
                            ),
                            const SizedBox(height: 4),
                            const Text(
                              "Tap to learn more about privacy settings.",
                              style: TextStyle(fontSize: 12, color: Colors.grey),
                            ),
                            if (iHaveBlocked)
                              TextButton(
                                  onPressed: () => contactController.unblockUser(widget.userModel.id!),
                                  child: const Text("UNBLOCK", style: TextStyle(color: logoBlue, fontWeight: FontWeight.bold)),
                              )
                          ],
                        ),
                      )
                    else ...[
                      TypeMessage(
                        userModel: widget.userModel, 
                        replyingTo: replyingToMessage,
                        onCancelReply: cancelReply,
                      ),
                    ],
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}