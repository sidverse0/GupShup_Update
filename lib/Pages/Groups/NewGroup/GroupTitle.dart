import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:sampark/Controller/GroupController.dart';
import 'package:sampark/Pages/Home/Widget/ChatTile.dart';
import '../../../Config/Images.dart';
import '../../../Controller/ImagePicker.dart';

class GroupTitle extends StatelessWidget {
  const GroupTitle({super.key});

  @override
  Widget build(BuildContext context) {
    GroupController groupController = Get.find<GroupController>();
    ImagePickerController imagePickerController = Get.find<ImagePickerController>();
    
    RxString imagePath = "".obs;
    RxString groupName = "".obs;

    const Color logoBlue = Color(0xFF3D85C6);
    const Color logoGreen = Color(0xFF68B984);

    return Scaffold(
      backgroundColor: const Color(0xFFF7F8FA),
      // 🔥 NATIVE FIX: Keyboard will compress the list, but not push the header
      resizeToAvoidBottomInset: true, 
      
      floatingActionButton: Obx(
        () => AnimatedScale(
          scale: groupName.value.trim().isEmpty ? 0.0 : 1.0,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOutBack,
          child: FloatingActionButton(
            backgroundColor: logoBlue,
            elevation: 8,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(50)),
            onPressed: () {
              if (groupName.value.trim().isNotEmpty) {
                groupController.createGroup(groupName.value, imagePath.value);
              }
            },
            child: Obx(() => groupController.isLoading.value
                ? const SizedBox(
                    height: 24, width: 24,
                    child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5),
                  )
                : const Icon(Icons.check_rounded, color: Colors.white, size: 30)),
          ),
        ),
      ),
      
      // 🔥 THE MASTER FIX: Using Column directly instead of SingleChildScrollView for the whole page
      body: Column(
        children: [
          // ==========================================
          // 📌 1. STICKY HEADER (Will NOT scroll)
          // ==========================================
          SizedBox(
            height: 230, // Fits Gradient + Avatar perfectly
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                // --- Gradient Header ---
                Container(
                  height: 165,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [logoBlue, logoGreen.withOpacity(0.8)],
                      begin: Alignment.topLeft, end: Alignment.bottomRight,
                    ),
                    borderRadius: const BorderRadius.only(
                      bottomLeft: Radius.circular(40), bottomRight: Radius.circular(40),
                    ),
                  ),
                  child: SafeArea(
                    bottom: false,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          IconButton(
                            onPressed: () => Get.back(), 
                            icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 20)
                          ),
                          const Expanded(
                            child: Padding(
                              padding: EdgeInsets.only(top: 10),
                              child: Text(
                                'New Group Details',
                                textAlign: TextAlign.center,
                                style: TextStyle(fontWeight: FontWeight.w900, fontSize: 20, color: Colors.white),
                              ),
                            ),
                          ),
                          const SizedBox(width: 48), // Spacer to balance back button
                        ],
                      ),
                    ),
                  ),
                ),
                
                // --- Floating Sticky Avatar ---
                Positioned(
                  top: 100, 
                  left: 0, right: 0,
                  child: Center(
                    child: InkWell(
                      onTap: () async {
                        String path = await imagePickerController.pickImage(ImageSource.gallery);
                        if (path.isNotEmpty) imagePath.value = path;
                      },
                      borderRadius: BorderRadius.circular(100),
                      child: Stack(
                        alignment: Alignment.bottomRight,
                        children: [
                          Obx(() => Container(
                            width: 130, height: 130,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.white, width: 5),
                              boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 15, offset: const Offset(0, 8))]
                            ),
                            child: ClipOval(
                              child: imagePath.value.isEmpty
                                  ? Container(
                                      color: Colors.grey.shade100,
                                      child: const Icon(Icons.camera_alt_rounded, size: 50, color: logoBlue),
                                    )
                                  : Image.file(File(imagePath.value), fit: BoxFit.cover),
                            ),
                          )),
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: const BoxDecoration(
                              color: logoGreen, 
                              shape: BoxShape.circle, 
                              boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 5)]
                            ),
                            child: const Icon(Icons.add_a_photo_rounded, size: 18, color: Colors.white),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          
          // ==========================================
          // 📌 2. STICKY INPUT CAPSULE (Will NOT scroll)
          // ==========================================
          Padding(
            padding: const EdgeInsets.only(left: 30, right: 30, top: 10),
            child: Column(
              children: [
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(35), // Seamless Capsule Shape
                    boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 10, offset: const Offset(0, 4))]
                  ),
                  child: TextField(
                    onChanged: (value) => groupName.value = value,
                    textAlign: TextAlign.center,
                    cursorColor: logoGreen, 
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                    decoration: InputDecoration(
                      hintText: "Enter Group Name",
                      hintStyle: TextStyle(color: Colors.grey.shade400, fontWeight: FontWeight.w500),
                      
                      filled: true,
                      fillColor: Colors.transparent,
                      hoverColor: Colors.transparent,
                      
                      border: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      disabledBorder: InputBorder.none,
                      
                      contentPadding: const EdgeInsets.symmetric(vertical: 18, horizontal: 20),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  "Provide a group subject and optional icon",
                  style: TextStyle(color: Colors.grey.shade500, fontSize: 12),
                ),
              ],
            ),
          ),

          const SizedBox(height: 25),

          // ==========================================
          // 📌 3. STICKY MEMBER HEADER (Will NOT scroll)
          // ==========================================
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 10),
            child: Row(
              children: [
                const Icon(Icons.people_alt_rounded, size: 18, color: Colors.grey),
                const SizedBox(width: 8),
                const Text("Selected Members", style: TextStyle(fontWeight: FontWeight.w800, color: Colors.grey, fontSize: 14)),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  decoration: BoxDecoration(color: logoBlue, borderRadius: BorderRadius.circular(20)),
                  child: Obx(() => Text("${groupController.groupMembers.length}", style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12))),
                ),
              ],
            ),
          ),

          // ==========================================
          // 📌 4. SCROLLABLE MEMBERS LIST (Independent Scroll)
          // ==========================================
          Expanded(
            child: Container(
              margin: const EdgeInsets.only(top: 5), // Slight gap from the header
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(35), 
                  topRight: Radius.circular(35)
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.03), 
                    blurRadius: 10, 
                    offset: const Offset(0, -4)
                  )
                ]
              ),
              child: ClipRRect(
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(35), 
                  topRight: Radius.circular(35)
                ),
                child: Obx(() => ListView.builder(
                  // 🔥 Independent Scroll Logic Here
                  physics: const BouncingScrollPhysics(), 
                  itemCount: groupController.groupMembers.length,
                  padding: const EdgeInsets.only(top: 15, bottom: 100), // Buffer for the floating button
                  itemBuilder: (context, index) {
                    var user = groupController.groupMembers[index];
                    return ChatTile(
                      imageUrl: user.profileImage ?? AssetsImage.defaultProfileUrl,
                      name: user.name ?? "User",
                      lastChat: user.email ?? "Available",
                      lastTime: "",
                      targetUserId: user.id,
                    );
                  },
                )),
              ),
            ),
          ),
        ],
      ),
    );
  }
}