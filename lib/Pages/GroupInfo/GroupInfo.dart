import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:sampark/Config/Images.dart';
import 'package:sampark/Controller/GroupController.dart';
import 'package:sampark/Model/GroupModel.dart';
import 'package:sampark/Pages/Home/Widget/ChatTile.dart';
import 'package:sampark/Controller/ProfileController.dart';
import 'package:sampark/Controller/ImagePicker.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'GroupMemberInfo.dart';

class GroupInfo extends StatelessWidget {
  final GroupModel groupModel;
  const GroupInfo({super.key, required this.groupModel});

  @override
  Widget build(BuildContext context) {
    ProfileController profileController = Get.find<ProfileController>();
    GroupController groupController = Get.find<GroupController>();
    ImagePickerController imagePickerController = Get.put(ImagePickerController());
    
    const Color logoBlue = Color(0xFF3D85C6);
    const Color logoGreen = Color(0xFF68B984);

    // 🔥 STATE MANAGEMENT FOR MASTER EDIT MODE
    RxBool isEditMode = false.obs;
    RxString tempImagePath = "".obs;
    TextEditingController nameController = TextEditingController();

    return Scaffold(
      // 🔥 FIX 1: Ye line screen ko upar khisakne (jump hone) se rokegi. UI ekdum fixed rahegi!
      resizeToAvoidBottomInset: false, 
      backgroundColor: const Color(0xFFF7F8FA), 
      appBar: AppBar(
        title: const Text("Group Info", style: TextStyle(fontWeight: FontWeight.w900, color: Color(0xFF111B21))),
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.white,
        iconTheme: const IconThemeData(color: Color(0xFF111B21)),
        actions: [
          // ==========================================
          // 🔥 MASTER EDIT TOGGLE BUTTON
          // ==========================================
          StreamBuilder<DocumentSnapshot>(
            stream: FirebaseFirestore.instance.collection("groups").doc(groupModel.id).snapshots(),
            builder: (context, snapshot) {
              if (!snapshot.hasData || snapshot.data == null) return const SizedBox();
              
              var data = snapshot.data!.data() as Map<String, dynamic>?;
              List membersData = data?['members'] ?? groupModel.members?.map((e) => e.toJson()).toList() ?? [];
              
              bool amIAdmin = membersData.any(
                  (m) => m['id'] == profileController.currentUser.value.id && m['role'] == "admin"
              );

              if (!amIAdmin) return const SizedBox();

              return Obx(() => IconButton(
                onPressed: () {
                  if (isEditMode.value) {
                    // SAVE TRIGGERED
                    String updatedName = nameController.text.trim();
                    String currentLiveName = data?['name'] ?? groupModel.name ?? "Group";
                    
                    if (updatedName.isEmpty) updatedName = currentLiveName; // Fallback

                    // Backend Update
                    if (tempImagePath.value.isNotEmpty || updatedName != currentLiveName) {
                      groupController.updateGroupInfo(groupModel.id!, updatedName, tempImagePath.value);
                    }

                    // Reset States
                    isEditMode.value = false;
                    tempImagePath.value = "";
                    
                    // Unfocus keyboard when saving
                    FocusScope.of(context).unfocus(); 
                  } else {
                    // EDIT TRIGGERED
                    nameController.text = data?['name'] ?? groupModel.name ?? "Group";
                    isEditMode.value = true;
                  }
                },
                icon: Icon(
                  isEditMode.value ? Icons.check_circle_rounded : Icons.edit_square, 
                  color: isEditMode.value ? Colors.green : Colors.grey.shade700,
                  size: 26,
                ),
                padding: const EdgeInsets.only(right: 15),
              ));
            }
          ),
        ],
      ),
      body: StreamBuilder<DocumentSnapshot>(
        stream: FirebaseFirestore.instance.collection("groups").doc(groupModel.id).snapshots(),
        builder: (context, snapshot) {
          
          if (snapshot.connectionState == ConnectionState.waiting && !snapshot.hasData) {
            return const Center(child: CircularProgressIndicator(color: logoBlue));
          }

          var data = snapshot.hasData ? snapshot.data!.data() as Map<String, dynamic>? : null;
          String liveName = data?['name'] ?? groupModel.name ?? "Group";
          String liveImage = data?['profileUrl'] ?? groupModel.profileUrl ?? "";
          List membersData = data?['members'] ?? groupModel.members?.map((e) => e.toJson()).toList() ?? [];
          
          bool amIAdmin = membersData.any(
              (m) => m['id'] == profileController.currentUser.value.id && m['role'] == "admin"
          );

          return ListView(
            physics: const BouncingScrollPhysics(),
            children: [
              // ==========================================
              // 🔥 PREMIUM HEADER SECTION
              // ==========================================
              Container(
                width: double.infinity,
                padding: const EdgeInsets.only(top: 10, bottom: 35),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: const BorderRadius.only(bottomLeft: Radius.circular(40), bottomRight: Radius.circular(40)),
                  boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 15, offset: const Offset(0, 5))]
                ),
                child: Column(
                  children: [
                    
                    // --- 1. SMART IMAGE AVATAR ---
                    Obx(() => Stack(
                      alignment: Alignment.bottomRight,
                      children: [
                        Hero(
                          tag: groupModel.id!,
                          child: InkWell(
                            onTap: (isEditMode.value && amIAdmin) ? () async {
                              String path = await imagePickerController.pickImage(ImageSource.gallery);
                              if (path.isNotEmpty) {
                                tempImagePath.value = path;
                              }
                            } : null,
                            child: Container(
                              width: 140, height: 140,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(color: Colors.white, width: 5),
                                boxShadow: [BoxShadow(color: logoBlue.withOpacity(0.15), blurRadius: 20, offset: const Offset(0, 10))]
                              ),
                              child: ClipOval(
                                child: tempImagePath.value.isNotEmpty
                                    ? Image.file(File(tempImagePath.value), fit: BoxFit.cover)
                                    : CachedNetworkImage(
                                        imageUrl: liveImage.isEmpty ? AssetsImage.defaultProfileUrl : liveImage,
                                        fit: BoxFit.cover,
                                        cacheKey: liveImage,
                                        fadeInDuration: Duration.zero,
                                        fadeOutDuration: Duration.zero,
                                        placeholder: (context, url) => Container(color: Colors.grey[200]),
                                        errorWidget: (context, url, error) => const Icon(Icons.group_rounded, size: 60, color: Colors.grey),
                                      ),
                              ),
                            ),
                          ),
                        ),
                        if (isEditMode.value && amIAdmin)
                          Positioned(
                            bottom: 5, right: 5,
                            child: Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(color: logoBlue, shape: BoxShape.circle, border: Border.all(color: Colors.white, width: 3)),
                              child: const Icon(Icons.camera_enhance_rounded, color: Colors.white, size: 20),
                            ),
                          ),
                      ],
                    )),
                    
                    const SizedBox(height: 25),
                    
                    // --- 2. CAPSULE GROUP NAME DESIGN ---
                    Obx(() => Container(
                      margin: const EdgeInsets.symmetric(horizontal: 40),
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 5),
                      decoration: BoxDecoration(
                        color: isEditMode.value ? Colors.blue.shade50 : Colors.transparent,
                        borderRadius: BorderRadius.circular(50), 
                        // 🔥 FIX 2: Border poori tarah hata diya taaki outline na aaye
                        border: null, 
                      ),
                      child: isEditMode.value
                          // Editable State
                          ? TextField(
                              controller: nameController,
                              textAlign: TextAlign.center,
                              autofocus: true, // Opens keyboard instantly
                              cursorColor: logoBlue, // Matches theme perfectly
                              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: logoBlue, letterSpacing: 0.5),
                              decoration: InputDecoration(
                                // 🔥 Absolute removal of any default borders
                                border: InputBorder.none,
                                focusedBorder: InputBorder.none,
                                enabledBorder: InputBorder.none,
                                hintText: "Group Name",
                                hintStyle: TextStyle(color: Colors.blue.withOpacity(0.3)),
                                isDense: true,
                              ),
                            )
                          // Read-Only State
                          : Text(
                              liveName, 
                              textAlign: TextAlign.center,
                              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: Color(0xFF111B21), letterSpacing: 0.5)
                            ),
                    )),

                    const SizedBox(height: 15),
                    
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
                      decoration: BoxDecoration(color: logoGreen.withOpacity(0.1), borderRadius: BorderRadius.circular(30)),
                      child: Text("${membersData.length} Members", style: const TextStyle(fontSize: 14, color: logoGreen, fontWeight: FontWeight.w900)),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 25),

              // ==========================================
              // 🔥 MEMBERS LIST SECTION 
              // ==========================================
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 10),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text("GROUP MEMBERS", style: TextStyle(fontSize: 12, fontWeight: FontWeight.w900, color: Colors.grey, letterSpacing: 1.2)),
                    Icon(Icons.security_rounded, size: 18, color: Colors.grey.shade400),
                  ],
                ),
              ),

              Container(
                margin: const EdgeInsets.symmetric(horizontal: 15),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(25), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10, offset: const Offset(0, 5))]),
                child: Column(
                  children: [
                    if (amIAdmin)
                      InkWell(
                        onTap: () => Get.snackbar("Coming Soon", "Link Add Member Module"),
                        borderRadius: const BorderRadius.only(topLeft: Radius.circular(25), topRight: Radius.circular(25)),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
                          child: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(color: logoBlue.withOpacity(0.1), shape: BoxShape.circle),
                                child: const Icon(Icons.person_add_rounded, color: logoBlue, size: 22),
                              ),
                              const SizedBox(width: 15),
                              const Text("Add New Members", style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: logoBlue)),
                            ],
                          ),
                        ),
                      ),
                    
                    Divider(height: 1, thickness: 1, color: Colors.grey.shade50),

                    ...membersData.map((m) {
                      bool isMe = m['id'] == profileController.currentUser.value.id;
                      bool memberIsAdmin = m['role'] == "admin";

                      return InkWell(
                        onTap: () {
                          // Unfocus keyboard if bottom sheet is opened
                          FocusScope.of(context).unfocus();
                          
                          Get.bottomSheet(
                            StreamBuilder<DocumentSnapshot>(
                              stream: FirebaseFirestore.instance.collection("users").doc(m['id']).snapshots(),
                              builder: (context, userSnap) {
                                String uImg = m['profileImage'] ?? "";
                                String uName = m['name'] ?? "User";
                                String uEmail = m['email'] ?? "";
                                
                                if (userSnap.hasData && userSnap.data!.exists) {
                                  var uData = userSnap.data!.data() as Map<String, dynamic>;
                                  uImg = uData['profileImage'] ?? uImg;
                                  uName = uData['name'] ?? uName;
                                  uEmail = uData['email'] ?? uEmail;
                                }

                                return GroupMemberInfo(
                                  profileImage: uImg,
                                  userName: uName,
                                  userEmail: uEmail, 
                                  groupId: groupModel.id!,
                                );
                              }
                            ),
                            isScrollControlled: true,
                            backgroundColor: Colors.transparent,
                          );
                        },
                        child: ChatTile(
                          imageUrl: m['profileImage'] ?? AssetsImage.defaultProfileUrl,
                          name: isMe ? "You" : m['name'],
                          lastChat: m['email'] ?? "Member", 
                          lastTime: memberIsAdmin ? "Admin" : "",
                          targetUserId: m['id'], 
                        ),
                      );
                    }).toList(),
                    const SizedBox(height: 10),
                  ],
                ),
              ),

              const SizedBox(height: 35),

              // --- Action Buttons ---
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 15),
                child: Column(
                  children: [
                    _buildActionTile(icon: Icons.exit_to_app_rounded, title: "Exit Group", color: Colors.redAccent, onTap: () {}),
                    const SizedBox(height: 12),
                    _buildActionTile(icon: Icons.report_gmailerrorred_rounded, title: "Report Group", color: Colors.orange.shade700, onTap: () {}),
                  ],
                ),
              ),
              const SizedBox(height: 50), // Extra space for neatness
            ],
          );
        }
      ),
    );
  }

  Widget _buildActionTile({required IconData icon, required String title, required Color color, required VoidCallback onTap}) {
    return InkWell(
      onTap: onTap, borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 5, offset: const Offset(0, 2))]),
        child: Row(
          children: [
            Icon(icon, color: color, size: 26),
            const SizedBox(width: 15),
            Text(title, style: TextStyle(color: color, fontSize: 16, fontWeight: FontWeight.w800)),
            const Spacer(),
            Icon(Icons.arrow_forward_ios_rounded, color: Colors.grey.shade300, size: 16),
          ],
        ),
      ),
    );
  }
}