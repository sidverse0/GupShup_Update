import 'dart:io';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:firebase_database/firebase_database.dart'; 
import 'package:cloud_firestore/cloud_firestore.dart'; 
import 'package:flutter/material.dart';
import 'package:flutter/services.dart'; 
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:sampark/Config/Images.dart';
import 'package:sampark/Controller/AuthController.dart';
import 'package:sampark/Controller/ChatController.dart';
import 'package:sampark/Controller/ContactController.dart'; 
import 'package:sampark/Controller/ProfileController.dart';
import 'package:sampark/Model/UserMode.dart';

import 'package:zego_uikit_prebuilt_call/zego_uikit_prebuilt_call.dart';
import 'package:zego_uikit/zego_uikit.dart'; 

class UserProfilePage extends StatelessWidget {
  final UserModel userModel;
  const UserProfilePage({super.key, required this.userModel});

  // --- MASKING LOGIC FOR EMAIL ---
  String getMaskedEmail(String? email) {
    if (email == null || email.isEmpty || !email.contains('@')) return "Not provided";
    var parts = email.split('@');
    if (parts[0].length <= 2) return "${parts[0].substring(0, 1)}***@${parts[1]}";
    return "${parts[0].substring(0, 2)}***${parts[0].substring(parts[0].length - 1)}@${parts[1]}";
  }

  // --- MASKING LOGIC FOR PHONE ---
  String getMaskedPhone(String? phone) {
    if (phone == null || phone.isEmpty) return "Not provided";
    if (phone.length < 6) return phone;
    return "${phone.substring(0, 2)}******${phone.substring(phone.length - 2)}";
  }

  // --- LAST SEEN FORMATTER ---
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

      if (difference.inMinutes < 1) return "Online just now";
      if (difference.inMinutes < 60) return "Last seen ${difference.inMinutes} min ago";
      if (difference.inHours < 24 && now.day == lastSeen.day) {
        return "Last seen today at ${DateFormat('hh:mm a').format(lastSeen)}";
      }
      return "Last seen on ${DateFormat('dd MMM, hh:mm a').format(lastSeen)}";
    } catch (e) {
      return "Offline";
    }
  }

  // --- REUSABLE INFO CARD WIDGET ---
  Widget _buildInfoCard({
    required String title, 
    required String subtitle, 
    required IconData icon, 
    required Color iconColor, 
    bool isCopyable = false 
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(bottom: BorderSide(color: Colors.grey.shade100, width: 1)),
      ),
      child: Row(
        children: [
          Icon(icon, color: iconColor, size: 24),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: TextStyle(fontSize: 13, color: Colors.grey.shade500, fontWeight: FontWeight.w500)),
                const SizedBox(height: 4),
                Text(subtitle, style: TextStyle(
                  fontSize: isCopyable ? 18 : 16, 
                  fontWeight: isCopyable ? FontWeight.w800 : FontWeight.w600, 
                  letterSpacing: isCopyable ? 1.5 : 0,
                  color: isCopyable ? iconColor : Colors.black87
                )),
              ],
            ),
          ),
          if (isCopyable)
            IconButton(
              onPressed: () {
                Clipboard.setData(ClipboardData(text: subtitle));
                Get.snackbar("Copied!", "ID copied to clipboard", snackPosition: SnackPosition.BOTTOM, backgroundColor: Colors.black87, colorText: Colors.white, margin: const EdgeInsets.all(15));
              },
              icon: Icon(Icons.copy_all_rounded, size: 22, color: Colors.grey.shade400),
            )
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    AuthController authController = Get.put(AuthController());
    ProfileController profileController = Get.put(ProfileController());
    ChatController chatController = Get.put(ChatController());
    ContactController contactController = Get.put(ContactController());

    const Color logoGreen = Color(0xFF68B984);
    const Color logoBlue = Color(0xFF3D85C6);
    const Color bgGrey = Color(0xFFF0F2F5);

    bool isMe = profileController.currentUser.value.id == userModel.id;

    String? phone;
    try { phone = (userModel as dynamic).phoneNumber; } catch (_) {
      try { phone = (userModel as dynamic).phone; } catch (_) {}
    }

    String? joinedDateStr;
    try { joinedDateStr = (userModel as dynamic).createdAt; } catch (_) {}

    String formattedJoinedDate = "Recently";
    if (joinedDateStr != null && joinedDateStr.isNotEmpty) {
      try {
        formattedJoinedDate = DateFormat('dd MMM yyyy').format(DateTime.parse(joinedDateStr));
      } catch (e) {
        formattedJoinedDate = "Recently";
      }
    }

    return Scaffold(
      backgroundColor: bgGrey,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black87),
        title: Text(isMe ? "My Profile" : "Contact Info", style: const TextStyle(color: Colors.black87, fontWeight: FontWeight.w600)),
        actions: [
          if (isMe)
            IconButton(
              onPressed: () => Get.toNamed("/updateProfilePage"),
              icon: const Icon(Icons.edit, color: logoBlue),
            )
        ],
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Column(
          children: [
            // --- TOP HEADER CARD ---
            Container(
              width: double.infinity,
              color: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 25),
              child: Column(
                children: [
                  ClipOval(
                    child: Container(
                      width: 140, 
                      height: 140, 
                      color: Colors.grey[200], 
                      child: StreamBuilder<DocumentSnapshot>( // 🔥 REALTIME DP SYNC
                        stream: FirebaseFirestore.instance.collection("users").doc(userModel.id).snapshots(),
                        builder: (context, snapshot) {
                          String imageUrl = userModel.profileImage ?? AssetsImage.defaultProfileUrl;
                          
                          if (snapshot.hasData && snapshot.data!.exists) {
                            var data = snapshot.data!.data() as Map<String, dynamic>?;
                            if (data != null && data['profileImage'] != null) {
                              imageUrl = data['profileImage'];
                            }
                          }

                          return CachedNetworkImage(
                            imageUrl: imageUrl,
                            fit: BoxFit.cover,
                            cacheKey: imageUrl, // Zero Blink Setup
                            fadeInDuration: Duration.zero,
                            fadeOutDuration: Duration.zero,
                            placeholder: (context, url) => const Padding(
                              padding: EdgeInsets.all(40.0),
                              child: CircularProgressIndicator(strokeWidth: 3),
                            ),
                            errorWidget: (context, url, error) => const Icon(Icons.person, color: Colors.grey, size: 70),
                          );
                        }
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  
                  // 🔥 REALTIME NAME SYNC
                  StreamBuilder<DocumentSnapshot>(
                    stream: FirebaseFirestore.instance.collection("users").doc(userModel.id).snapshots(),
                    builder: (context, snapshot) {
                      String liveName = userModel.name ?? "Unknown User";
                      if (snapshot.hasData && snapshot.data!.exists) {
                        var data = snapshot.data!.data() as Map<String, dynamic>?;
                        if (data != null && data['name'] != null) {
                          liveName = data['name'];
                        }
                      }
                      return Text(
                        liveName,
                        style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.black87),
                      );
                    }
                  ),
                  const SizedBox(height: 6),
                  
                  if (!isMe)
                    StreamBuilder<bool>(
                      stream: contactController.isBlockedStream(userModel.id!),
                      builder: (context, blockSnapshot) {
                        bool isBlockedByMe = blockSnapshot.data ?? false;
                        
                        if (isBlockedByMe) {
                          return const Text("Blocked", style: TextStyle(fontSize: 14, color: Colors.redAccent, fontWeight: FontWeight.bold));
                        }

                        return StreamBuilder<DatabaseEvent>(
                          stream: FirebaseDatabase.instance.ref("status/${userModel.id!}").onValue,
                          builder: (context, statusSnapshot) {
                            if (!statusSnapshot.hasData || statusSnapshot.data?.snapshot.value == null) {
                              return const Text("Connecting...", style: TextStyle(fontSize: 14, color: Colors.grey));
                            }
                            var userData = statusSnapshot.data!.snapshot.value as Map<dynamic, dynamic>?;
                            String status = userData?['status'] ?? "Offline";
                            dynamic lastSeenData = userData?['lastSeen'];
                            
                            return Text(
                              status == "Online" ? "Online" : formatLastSeen(lastSeenData),
                              style: TextStyle(
                                fontSize: 14, 
                                fontWeight: FontWeight.w500,
                                color: status == "Online" ? logoGreen : Colors.grey.shade600
                              ),
                            );
                          },
                        );
                      }
                    ),

                  const SizedBox(height: 30),

                  // --- ACTION BUTTONS ROW ---
                  if (!isMe)
                    StreamBuilder<bool>(
                      stream: contactController.isBlockedStream(userModel.id!),
                      builder: (context, blockSnapshot) {
                        bool isBlockedByMe = blockSnapshot.data ?? false;
                        
                        return Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                isBlockedByMe 
                                ? Container(width: 52, height: 52, decoration: BoxDecoration(color: Colors.grey[100], shape: BoxShape.circle), child: const Icon(Icons.call_end, color: Colors.grey))
                                : ZegoSendCallInvitationButton(
                                    isVideoCall: false,
                                    resourceID: "zego_data", 
                                    invitees: [ZegoUIKitUser(id: userModel.id!, name: userModel.name ?? "User")],
                                    iconSize: const Size(26, 26),
                                    buttonSize: const Size(52, 52),
                                    onPressed: (String code, String message, List<String> errorInvitees) async {
                                      await chatController.callAction(userModel, profileController.currentUser.value, "audio");
                                    },
                                  ),
                                const SizedBox(height: 8),
                                Text("Audio", style: TextStyle(color: isBlockedByMe ? Colors.grey : Colors.black87, fontSize: 13, fontWeight: FontWeight.w600)),
                              ],
                            ),
                            const SizedBox(width: 40),
                            
                            Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                isBlockedByMe 
                                ? Container(width: 52, height: 52, decoration: BoxDecoration(color: Colors.grey[100], shape: BoxShape.circle), child: const Icon(Icons.videocam_off, color: Colors.grey))
                                : ZegoSendCallInvitationButton(
                                    isVideoCall: true,
                                    resourceID: "zego_data", 
                                    invitees: [ZegoUIKitUser(id: userModel.id!, name: userModel.name ?? "User")],
                                    iconSize: const Size(26, 26),
                                    buttonSize: const Size(52, 52),
                                    onPressed: (String code, String message, List<String> errorInvitees) async {
                                      await chatController.callAction(userModel, profileController.currentUser.value, "video");
                                    },
                                  ),
                                const SizedBox(height: 8),
                                Text("Video", style: TextStyle(color: isBlockedByMe ? Colors.grey : Colors.black87, fontSize: 13, fontWeight: FontWeight.w600)),
                              ],
                            ),
                            const SizedBox(width: 40),

                            Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                InkWell(
                                  onTap: () => Get.back(), // Typically takes back to chat
                                  child: Container(
                                    width: 52,
                                    height: 52,
                                    decoration: BoxDecoration(
                                      color: logoBlue.withOpacity(0.1),
                                      shape: BoxShape.circle,
                                    ),
                                    child: const Icon(Icons.chat_bubble_outline, color: logoBlue, size: 26),
                                  ),
                                ),
                                const SizedBox(height: 8),
                                const Text("Chat", style: TextStyle(color: Colors.black87, fontSize: 13, fontWeight: FontWeight.w600)),
                              ],
                            ),
                          ],
                        );
                      }
                    )
                ],
              ),
            ),

            const SizedBox(height: 12),

            // --- 🔥 DETAILS SECTION (REALTIME SYNC ADDED) ---
            Container(
              color: Colors.white,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Padding(
                    padding: EdgeInsets.only(left: 20, top: 15, bottom: 5),
                    child: Text("About Info", style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: logoGreen)),
                  ),
                  
                  // 🔥 REALTIME STREAM BUILDER FOR ABOUT, EMAIL MASK & ID
                  StreamBuilder<DocumentSnapshot>(
                    stream: FirebaseFirestore.instance.collection("users").doc(userModel.id).snapshots(),
                    builder: (context, snapshot) {
                      String aboutText = userModel.about ?? "Hey there! I am using GupShup";
                      String gupshupId = userModel.gupshupId ?? "Not Generated";
                      String userEmail = userModel.email ?? "";
                      
                      // Check realtime data
                      if (snapshot.hasData && snapshot.data!.exists) {
                        var data = snapshot.data!.data() as Map<String, dynamic>?;
                        if (data != null) {
                          if (data['about'] != null && data['about'].toString().isNotEmpty) {
                            aboutText = data['about'];
                          }
                          if (data['gupshupId'] != null) {
                            gupshupId = data['gupshupId'];
                          }
                          if (data['email'] != null) {
                            userEmail = data['email'];
                          }
                        }
                      }

                      return Column(
                        children: [
                          _buildInfoCard(
                            title: "About", 
                            subtitle: aboutText, 
                            icon: Icons.info_outline_rounded, 
                            iconColor: logoGreen
                          ),
                          
                          _buildInfoCard(
                            title: "GupShup ID", 
                            subtitle: gupshupId, 
                            icon: Icons.vpn_key_outlined, 
                            iconColor: logoGreen,
                            isCopyable: true
                          ),
                          
                          // 🔥 Masking applied here inside the stream to ensure it masks even if email updates
                          _buildInfoCard(
                            title: "Email", 
                            subtitle: getMaskedEmail(userEmail), 
                            icon: Icons.email_outlined, 
                            iconColor: Colors.orangeAccent
                          ),
                        ],
                      );
                    }
                  ),
                  
                  if (phone != null && phone.isNotEmpty)
                    _buildInfoCard(
                      title: "Phone", 
                      subtitle: getMaskedPhone(phone), 
                      icon: Icons.phone_outlined, 
                      iconColor: logoGreen
                    ),

                  _buildInfoCard(
                    title: "Joined", 
                    subtitle: formattedJoinedDate, 
                    icon: Icons.calendar_today_outlined, 
                    iconColor: logoBlue
                  ),
                ],
              ),
            ),

            const SizedBox(height: 12),

            // --- DYNAMIC BLOCK ACTIONS ---
            if (!isMe)
              StreamBuilder<bool>(
                stream: contactController.isBlockedStream(userModel.id!),
                builder: (context, blockSnapshot) {
                  bool isBlocked = blockSnapshot.data ?? false;

                  return Container(
                    color: Colors.white,
                    child: Column(
                      children: [
                        InkWell(
                          onTap: () {
                            if (isBlocked) {
                              contactController.unblockUser(userModel.id!);
                            } else {
                              contactController.blockUser(userModel.id!);
                            }
                          },
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
                            child: Row(
                              children: [
                                Icon(
                                  isBlocked ? Icons.check_circle_outline : Icons.block, 
                                  color: isBlocked ? Colors.green : Colors.redAccent, 
                                  size: 26
                                ),
                                const SizedBox(width: 20),
                                Text(
                                  isBlocked ? "Unblock Contact" : "Block Contact", 
                                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: isBlocked ? Colors.green : Colors.redAccent)
                                ),
                              ],
                            ),
                          ),
                        ),
                        Divider(height: 1, color: Colors.grey.shade100),
                        InkWell(
                          onTap: () {
                            Get.snackbar("Report User", "This user has been reported.", 
                              backgroundColor: Colors.black87, colorText: Colors.white, snackPosition: SnackPosition.BOTTOM);
                          },
                          child: const Padding(
                            padding: EdgeInsets.symmetric(horizontal: 20, vertical: 18),
                            child: Row(
                              children: [
                                Icon(Icons.thumb_down_alt_outlined, color: Colors.redAccent, size: 26),
                                SizedBox(width: 20),
                                Text("Report Contact", style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.redAccent)),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                }
              )
            else
              Container(
                color: Colors.white,
                child: InkWell(
                  onTap: () => authController.logoutUser(),
                  child: const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 20, vertical: 18),
                    child: Row(
                      children: [
                        Icon(Icons.logout, color: Colors.redAccent, size: 26),
                        SizedBox(width: 20),
                        Text("Logout", style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.redAccent)),
                      ],
                    ),
                  ),
                ),
              ),

            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }
}