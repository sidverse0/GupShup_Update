import 'package:cached_network_image/cached_network_image.dart';
import 'package:cloud_firestore/cloud_firestore.dart'; 
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sampark/Config/Images.dart';
import 'package:sampark/Controller/GroupController.dart';

class SelectedMembers extends StatelessWidget {
  const SelectedMembers({super.key});

  @override
  Widget build(BuildContext context) {
    GroupController groupController = Get.find<GroupController>(); 

    return Obx(
      () => AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut, // 🔥 Premium native smooth animation
        height: groupController.groupMembers.isEmpty ? 0 : 105, // Perfect height for WhatsApp style
        width: double.infinity,
        decoration: const BoxDecoration(
          color: Colors.white, // 🔥 Seamless integration, no clunky shadows
        ),
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: groupController.groupMembers.map((e) {
              String firstName = e.name?.split(' ').first ?? "User";
              
              return Padding(
                padding: const EdgeInsets.only(right: 18, top: 10),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Stack(
                      clipBehavior: Clip.none,
                      children: [
                        // --- Premium Native WhatsApp Style Avatar ---
                        Container(
                          width: 54, 
                          height: 54,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.grey.shade200,
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(100),
                            child: StreamBuilder<DocumentSnapshot>(
                              stream: FirebaseFirestore.instance.collection("users").doc(e.id).snapshots(),
                              builder: (context, snapshot) {
                                String currentImage = e.profileImage ?? AssetsImage.defaultProfileUrl;
                                if (snapshot.hasData && snapshot.data!.exists) {
                                  var data = snapshot.data!.data() as Map<String, dynamic>?;
                                  if (data != null && data['profileImage'] != null && data['profileImage'].toString().isNotEmpty) {
                                    currentImage = data['profileImage'];
                                  }
                                }
                                return CachedNetworkImage(
                                  imageUrl: currentImage.isEmpty ? AssetsImage.defaultProfileUrl : currentImage,
                                  fit: BoxFit.cover,
                                  cacheKey: currentImage.isEmpty ? AssetsImage.defaultProfileUrl : currentImage,
                                  fadeInDuration: Duration.zero, 
                                  fadeOutDuration: Duration.zero,
                                  placeholder: (context, url) => const Center(
                                    child: CircularProgressIndicator(strokeWidth: 2, color: Colors.grey),
                                  ),
                                  errorWidget: (context, url, error) => const Icon(Icons.person, color: Colors.grey),
                                );
                              }
                            ),
                          ),
                        ),
                        
                        // --- Native WhatsApp Style Remove (Cross) Icon ---
                        Positioned(
                          bottom: -2,
                          right: -2,
                          child: InkWell(
                            onTap: () => groupController.groupMembers.remove(e),
                            borderRadius: BorderRadius.circular(100),
                            child: Container(
                              padding: const EdgeInsets.all(3),
                              decoration: BoxDecoration(
                                color: Colors.grey.shade600, // Native grey icon background
                                shape: BoxShape.circle,
                                border: Border.all(color: Colors.white, width: 1.5), // Seamless white cutout
                              ),
                              child: const Icon(
                                Icons.close_rounded,
                                color: Colors.white,
                                size: 14, // Subtle size
                              ),
                            ),
                          ),
                        )
                      ],
                    ),
                    
                    const SizedBox(height: 6),
                    
                    // --- First Name Label ---
                    SizedBox(
                      width: 60,
                      child: Text(
                        firstName,
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 13, 
                          fontWeight: FontWeight.w400, // Standard native text weight
                          color: Colors.black87,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ),
      ),
    );
  }
}