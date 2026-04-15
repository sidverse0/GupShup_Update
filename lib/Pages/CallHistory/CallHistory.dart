import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:sampark/Controller/ChatController.dart';
import 'package:sampark/Controller/ProfileController.dart';

// 🔥 MISSING IMPORT ADDED FOR 'ZegoUIKitUser'
import 'package:zego_uikit_prebuilt_call/zego_uikit_prebuilt_call.dart';
import 'package:zego_uikit/zego_uikit.dart'; 

import '../../Config/Images.dart';

class CallHistory extends StatelessWidget {
  const CallHistory({super.key});

  String formatCallTime(DateTime timestamp) {
    DateTime now = DateTime.now();
    DateTime today = DateTime(now.year, now.month, now.day);
    DateTime yesterday = today.subtract(const Duration(days: 1));
    DateTime callDate = DateTime(timestamp.year, timestamp.month, timestamp.day);

    String timeString = DateFormat('hh:mm a').format(timestamp);

    if (callDate == today) {
      return "Today, $timeString";
    } else if (callDate == yesterday) {
      return "Yesterday, $timeString";
    } else {
      return "${DateFormat('dd MMMM').format(timestamp)}, $timeString";
    }
  }

  @override
  Widget build(BuildContext context) {
    ChatController chatController = Get.put(ChatController());
    ProfileController profileController = Get.put(ProfileController());
    String currentUserId = profileController.currentUser.value.id ?? "";
    
    return StreamBuilder(
        stream: chatController.getCalls(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(strokeWidth: 2),
            );
          }
          
          if (snapshot.hasData) {
            if (snapshot.data!.isEmpty) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(30),
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.primary.withOpacity(0.05),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.phone_missed_rounded,
                        size: 80,
                        color: Colors.grey.shade300,
                      ),
                    ),
                    const SizedBox(height: 25),
                    const Text(
                      "No Call History",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF111B21),
                      ),
                    ),
                    const SizedBox(height: 10),
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 40),
                      child: Text(
                        "Your call logs are empty. Time to connect with your friends via voice or video call!",
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.grey, fontSize: 13, height: 1.5),
                      ),
                    ),
                  ],
                ),
              );
            }
            
            // 🔥 UPGRADED: Changed ListView.builder to ListView.separated for premium dividers
            return ListView.separated(
              itemCount: snapshot.data!.length,
              physics: const BouncingScrollPhysics(),
              // 🔥 NEW FEATURE: Adds a subtle divider line between calls
              separatorBuilder: (context, index) {
                return Padding(
                  padding: const EdgeInsets.only(left: 80, right: 16), // Aligned with text, skipping DP
                  child: Divider(
                    height: 1, 
                    thickness: 0.8, 
                    color: Colors.grey.shade100
                  ),
                );
              },
              itemBuilder: (context, index) {
                var callData = snapshot.data![index];
                DateTime timestamp = DateTime.parse(callData.timestamp!);
                String formattedTime = formatCallTime(timestamp);
                
                bool isOutgoing = callData.callerUid == currentUserId;
                String displayPic = isOutgoing ? (callData.receiverPic ?? AssetsImage.defaultProfileUrl) : (callData.callerPic ?? AssetsImage.defaultProfileUrl);
                String displayName = isOutgoing ? (callData.receiverName ?? "User") : (callData.callerName ?? "User");
                String targetId = isOutgoing ? callData.receiverUid! : callData.callerUid!;
                
                IconData statusIcon;
                Color statusColor;
                
                if (isOutgoing) {
                  statusIcon = Icons.call_made_rounded; 
                  statusColor = Colors.green;
                } else {
                  if (callData.status == "declined" || callData.status == "missed") {
                    statusIcon = Icons.call_missed_rounded; 
                    statusColor = Colors.redAccent;
                  } else {
                    statusIcon = Icons.call_received_rounded; 
                    statusColor = Colors.green;
                  }
                }
                
                return InkWell(
                  onTap: () {},
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 10.0, horizontal: 16.0), 
                    child: Row(
                      children: [
                        SizedBox(
                          width: 55,
                          height: 55,
                          child: ClipOval(
                            child: Container(
                              color: Colors.grey[100], 
                              child: CachedNetworkImage(
                                imageUrl: displayPic.isEmpty ? AssetsImage.defaultProfileUrl : displayPic,
                                fit: BoxFit.cover,
                                placeholder: (context, url) => const Center(
                                  child: SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(strokeWidth: 2),
                                  ),
                                ),
                                errorWidget: (context, url, error) => const Icon(Icons.person, color: Colors.grey),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 15),
                        
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                displayName,
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: (statusColor == Colors.redAccent) ? Colors.redAccent : Colors.black87,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Row(
                                children: [
                                  Icon(statusIcon, color: statusColor, size: 16),
                                  const SizedBox(width: 5),
                                  Text(
                                    formattedTime,
                                    style: TextStyle(
                                      fontSize: 13,
                                      color: Colors.grey[600],
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        
                        // 🔥 BUTTON ICON ERROR FIX: Custom icon property hata diya, ab Zego apna default accurate icon automatically lagayega
                        ZegoSendCallInvitationButton(
                          isVideoCall: callData.type == "video",
                          resourceID: "zego_data",
                          invitees: [ZegoUIKitUser(id: targetId, name: displayName)],
                          iconSize: const Size(26, 26),
                          buttonSize: const Size(45, 45),
                        ),
                      ],
                    ),
                  ),
                );
              },
            );
          } else {
            return const Center(
              child: CircularProgressIndicator(strokeWidth: 2),
            );
          }
        });
  }
}