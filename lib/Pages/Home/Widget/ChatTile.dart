import 'package:cached_network_image/cached_network_image.dart';
import 'package:cloud_firestore/cloud_firestore.dart'; 
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:sampark/Controller/ChatController.dart';
import 'package:sampark/Config/Images.dart'; 

class ChatTile extends StatelessWidget {
  final String imageUrl;
  final String name;
  final String lastChat;
  final String lastTime;
  final String? roomId;
  final String? status; 
  final String? lastSeen;
  final String? targetUserId; 
  
  // 🔥 SENIOR DEV FIX: Added fields to handle ticks correctly
  final String? lastMessageBy; 
  final String? lastMessageStatus; 

  const ChatTile({
    super.key,
    required this.imageUrl,
    required this.name,
    required this.lastChat,
    required this.lastTime,
    this.roomId,
    this.status,
    this.lastSeen,
    this.targetUserId, 
    this.lastMessageBy, 
    this.lastMessageStatus,
  });

  // 🔥 MASKING LOGIC FOR CHAT TILE
  String getMaskedEmail(String? email) {
    if (email == null || email.isEmpty || !email.contains('@')) return email ?? "Available";
    var parts = email.split('@');
    if (parts[0].length <= 2) return "${parts[0].substring(0, 1)}***@${parts[1]}";
    return "${parts[0].substring(0, 2)}***${parts[0].substring(parts[0].length - 1)}@${parts[1]}";
  }

  @override
  Widget build(BuildContext context) {
    ChatController chatController = Get.put(ChatController());
    final currentUserId = FirebaseAuth.instance.currentUser?.uid ?? ""; 
    const Color logoBlue = Color(0xFF3D85C6); 
    
    bool isDeleted = lastChat.contains("🚫");
    
    // 🔥 SENIOR DEV FIX: Check if I am the sender of the last message
    bool didISendLastMessage = lastMessageBy == currentUserId;

    return Container(
      color: Colors.transparent,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // --- AVATAR SECTION ---
                Stack(
                  children: [
                    Container(
                      width: 55,
                      height: 55,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.grey[200],
                      ),
                      child: ClipOval(
                        child: targetUserId != null 
                          ? StreamBuilder<DocumentSnapshot>( 
                              stream: FirebaseFirestore.instance.collection("users").doc(targetUserId).snapshots(),
                              builder: (context, snapshot) {
                                String currentImage = imageUrl;
                                if (snapshot.hasData && snapshot.data!.exists) {
                                  var data = snapshot.data!.data() as Map<String, dynamic>?;
                                  if (data != null && data['profileImage'] != null && data['profileImage'].toString().isNotEmpty) {
                                    currentImage = data['profileImage'];
                                  }
                                }
                                return CachedNetworkImage(
                                  imageUrl: currentImage.isEmpty ? AssetsImage.defaultProfileUrl : currentImage,
                                  fit: BoxFit.cover,
                                  cacheKey: currentImage,
                                  fadeInDuration: Duration.zero,
                                  fadeOutDuration: Duration.zero,
                                  placeholder: (context, url) => Container(color: Colors.grey[300]),
                                  errorWidget: (context, url, error) => const Icon(Icons.person, color: Colors.grey, size: 30),
                                );
                              }
                            )
                          : CachedNetworkImage( 
                              imageUrl: imageUrl.isEmpty ? AssetsImage.defaultProfileUrl : imageUrl,
                              fit: BoxFit.cover,
                              cacheKey: imageUrl,
                              fadeInDuration: Duration.zero,
                              fadeOutDuration: Duration.zero,
                              placeholder: (context, url) => Container(color: Colors.grey[300]),
                              errorWidget: (context, url, error) => const Icon(Icons.group_rounded, color: Colors.grey, size: 30),
                            ),
                      ),
                    ),
                    
                    // --- ONLINE DOT INDICATOR ---
                    if (_isActuallyOnline())
                      Positioned(
                        right: 2,
                        bottom: 2,
                        child: Container(
                          width: 14,
                          height: 14,
                          decoration: BoxDecoration(
                            color: Colors.green,
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 2),
                          ),
                        ),
                      ),
                  ],
                ),
                
                const SizedBox(width: 15),

                // --- NAME & MESSAGE SECTION ---
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (targetUserId != null)
                        StreamBuilder<DocumentSnapshot>(
                          stream: FirebaseFirestore.instance.collection("users").doc(targetUserId).snapshots(),
                          builder: (context, snapshot) {
                            String currentName = name;
                            String currentSubtitle = lastChat; 

                            if (snapshot.hasData && snapshot.data!.exists) {
                              var data = snapshot.data!.data() as Map<String, dynamic>?;
                              if (data != null) {
                                if (data['name'] != null && data['name'].toString().isNotEmpty) {
                                  currentName = data['name'];
                                }
                                
                                if (roomId == null) {
                                  if (data['about'] != null && data['about'].toString().isNotEmpty) {
                                    currentSubtitle = data['about'];
                                  } else if (data['email'] != null) {
                                    currentSubtitle = getMaskedEmail(data['email']);
                                  }
                                }
                              }
                            }
                            
                            if (roomId == null && currentSubtitle.contains('@')) {
                              currentSubtitle = getMaskedEmail(currentSubtitle);
                            }

                            bool isLiveDeleted = currentSubtitle.contains("🚫");

                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  currentName,
                                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                                    fontWeight: FontWeight.w600,
                                    fontSize: 16,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 4),
                                
                                Row(
                                  children: [
                                    // 🔥 SENIOR DEV FIX: Show tick ONLY if I sent the message, and check its read status
                                    if (roomId != null && !isLiveDeleted && didISendLastMessage) ...[
                                      SvgPicture.asset(
                                        AssetsImage.chatStatusSvg,
                                        colorFilter: ColorFilter.mode(
                                          lastMessageStatus == "read" ? logoBlue : Colors.grey.shade400, 
                                          BlendMode.srcIn,
                                        ),
                                        width: 14,
                                      ),
                                      const SizedBox(width: 4),
                                    ],
                                    Expanded(
                                      child: Text(
                                        currentSubtitle,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                          color: isLiveDeleted ? Colors.grey.shade400 : Colors.grey[600],
                                          fontSize: 14,
                                          fontStyle: isLiveDeleted ? FontStyle.italic : FontStyle.normal,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            );
                          }
                        )
                      else
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              name,
                              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                                fontWeight: FontWeight.w600,
                                fontSize: 16,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 4),
                            
                            Row(
                              children: [
                                // 🔥 SENIOR DEV FIX: Same tick logic applied to groups
                                if (roomId != null && !isDeleted && didISendLastMessage) ...[
                                  SvgPicture.asset(
                                    AssetsImage.chatStatusSvg,
                                    colorFilter: ColorFilter.mode(
                                      lastMessageStatus == "read" ? logoBlue : Colors.grey.shade400, 
                                      BlendMode.srcIn,
                                    ),
                                    width: 14,
                                  ),
                                  const SizedBox(width: 4),
                                ],
                                Expanded(
                                  child: Text(
                                    (roomId == null && lastChat.contains('@')) ? getMaskedEmail(lastChat) : lastChat,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                      color: isDeleted ? Colors.grey.shade400 : Colors.grey[600],
                                      fontSize: 14,
                                      fontStyle: isDeleted ? FontStyle.italic : FontStyle.normal,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                    ],
                  ),
                ),

                const SizedBox(width: 10),

                // --- TIME & UNREAD BADGE SECTION ---
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // 🔥 SENIOR DEV UPDATE: Made unread time green (WhatsApp style)
                    StreamBuilder<int>(
                      stream: roomId != null ? chatController.getUnreadMessageCount(roomId!) : const Stream.empty(),
                      builder: (context, snapshot) {
                        bool hasUnread = snapshot.hasData && snapshot.data! > 0;
                        return Text(
                          lastTime,
                          style: TextStyle(
                            fontSize: 12,
                            color: hasUnread ? Colors.green : Colors.grey[500],
                            fontWeight: hasUnread ? FontWeight.w700 : FontWeight.w500,
                          ),
                        );
                      }
                    ),
                    const SizedBox(height: 6),
                    
                    if (roomId != null && roomId!.isNotEmpty)
                      StreamBuilder<int>(
                        stream: chatController.getUnreadMessageCount(roomId!),
                        builder: (context, snapshot) {
                          if (snapshot.hasData && snapshot.data! > 0) {
                            return Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(20),
                                color: Colors.green,
                              ),
                              child: Text(
                                snapshot.data.toString(),
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            );
                          }
                          return const SizedBox(height: 20); 
                        },
                      )
                    else
                      const SizedBox(height: 20), 
                  ],
                ),
              ],
            ),
          ),

          Divider(
            height: 1,
            thickness: 0.5,
            indent: 86, 
            endIndent: 16, 
            color: Colors.grey.withOpacity(0.2), 
          ),
        ],
      ),
    );
  }

  bool _isActuallyOnline() {
    if (status != "Online") return false;
    if (lastSeen == null || lastSeen!.isEmpty) return false;
    try {
      DateTime lastSeenTime = DateTime.parse(lastSeen!);
      return DateTime.now().difference(lastSeenTime).inMinutes < 2;
    } catch (e) {
      return false;
    }
  }
}