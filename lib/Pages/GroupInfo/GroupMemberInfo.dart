import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:sampark/Config/Images.dart';
import 'package:sampark/Controller/GroupController.dart';
import 'package:sampark/Controller/ProfileController.dart';

class GroupMemberInfo extends StatelessWidget {
  final String profileImage;
  final String userName;
  final String userEmail;
  final String groupId;

  const GroupMemberInfo({
    super.key,
    required this.profileImage,
    required this.userName,
    required this.userEmail,
    required this.groupId,
  });

  @override
  Widget build(BuildContext context) {
    const Color logoBlue = Color(0xFF3D85C6);
    
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 30),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(35),
          topRight: Radius.circular(35),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min, // Takes only needed space
        children: [
          // --- Pull Handle Bar ---
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.grey.shade300,
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          const SizedBox(height: 25),

          // --- Profile Picture Section ---
          Stack(
            alignment: Alignment.center,
            children: [
              Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: logoBlue.withOpacity(0.1), width: 4),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 20,
                      offset: const Offset(0, 10),
                    )
                  ],
                ),
                child: ClipOval(
                  child: CachedNetworkImage(
                    imageUrl: profileImage.isEmpty ? AssetsImage.defaultProfileUrl : profileImage,
                    fit: BoxFit.cover,
                    placeholder: (context, url) => const CircularProgressIndicator(strokeWidth: 2),
                    errorWidget: (context, url, error) => const Icon(Icons.person, size: 50, color: Colors.grey),
                  ),
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 15),

          // --- Name & Email ---
          Text(
            userName,
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: Color(0xFF111B21)),
          ),
          const SizedBox(height: 5),
          Text(
            userEmail,
            style: TextStyle(fontSize: 14, color: Colors.grey.shade500, fontWeight: FontWeight.w500),
          ),
          
          const SizedBox(height: 30),

          // --- Action Buttons (Modern Row) ---
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _buildModernAction(
                icon: Icons.chat_bubble_rounded,
                label: "Message",
                color: logoBlue,
                onTap: () => Get.back(),
              ),
              _buildModernAction(
                icon: Icons.call_rounded,
                label: "Audio",
                color: const Color(0xff039C00),
                onTap: () => Get.snackbar("Coming Soon", "Audio call logic..."),
              ),
              _buildModernAction(
                icon: Icons.videocam_rounded,
                label: "Video",
                color: const Color(0xffFF9900),
                onTap: () => Get.snackbar("Coming Soon", "Video call logic..."),
              ),
            ],
          ),
          
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  // --- Premium Action Button Helper ---
  Widget _buildModernAction({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 28),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: color),
          ),
        ],
      ),
    );
  }
}