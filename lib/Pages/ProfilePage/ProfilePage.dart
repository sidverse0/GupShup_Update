import 'dart:io';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:cloud_firestore/cloud_firestore.dart'; // 🔥 IMPLANTED FOR LIVE SYNC
import 'package:firebase_auth/firebase_auth.dart'; // 🔥 IMPLANTED FOR CURRENT UID
import 'package:flutter/material.dart';
import 'package:flutter/services.dart'; 
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:sampark/Controller/AuthController.dart';
import 'package:sampark/Controller/ImagePicker.dart';
import 'package:sampark/Controller/ProfileController.dart';
import '../../Config/Images.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    RxBool isEdit = false.obs;
    ProfileController profileController = Get.put(ProfileController());
    
    // Temporary variables for holding data during edit mode
    RxString tempAbout = "".obs;
    RxString imagePath = "".obs;
    
    ImagePickerController imagePickerController = Get.put(ImagePickerController());
    AuthController authController = Get.put(AuthController());

    // 🔥 DESI QUOTES LIST
    final List<String> desiQuotes = [
      "GupShup Mode ON! 💬",
      "Busy hu bhai, baad me aana. ✋",
      "Life is too short to argue, just GupShup. 😎",
      "Desi by Heart, Digital by App. 🇮🇳",
      "Shanti banaye rakhein. 🧘‍♂️",
      "Sarkari kaam nahi hai, thoda wait karo! ⏳",
    ];

    // 🔥 MODERN BOTTOM SHEET FOR ABOUT SELECTION
    void showAboutSelectionSheet() {
      Get.bottomSheet(
        Container(
          padding: const EdgeInsets.all(25),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(30),
              topRight: Radius.circular(30),
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(10)),
              ),
              const SizedBox(height: 25),
              const Text("Select Your Status", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 20),
              Flexible(
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: desiQuotes.length,
                  itemBuilder: (context, index) {
                    return ListTile(
                      contentPadding: const EdgeInsets.symmetric(vertical: 5, horizontal: 10),
                      leading: const Icon(Icons.format_quote_rounded, color: Colors.green),
                      title: Text(desiQuotes[index], style: const TextStyle(fontWeight: FontWeight.w600)),
                      onTap: () {
                        // Only update the temporary preview variable. Don't hit backend yet!
                        tempAbout.value = desiQuotes[index];
                        Get.back();
                      },
                    );
                  },
                ),
              ),
              const SizedBox(height: 10),
            ],
          ),
        ),
      );
    }

    void showLogoutDialog() {
      Get.dialog(
        AlertDialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
          title: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(15),
                decoration: BoxDecoration(color: Colors.redAccent.withOpacity(0.1), shape: BoxShape.circle),
                child: const Icon(Icons.logout_rounded, size: 40, color: Colors.redAccent),
              ),
              const SizedBox(height: 15),
              const Text("Logout", style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF111B21))),
            ],
          ),
          content: const Text("Are you sure you want to logout?", textAlign: TextAlign.center, style: TextStyle(color: Colors.grey, fontSize: 14)),
          actionsAlignment: MainAxisAlignment.spaceEvenly,
          actions: [
            TextButton(onPressed: () => Get.back(), child: const Text("Cancel", style: TextStyle(color: Colors.grey, fontWeight: FontWeight.bold))),
            ElevatedButton(
              onPressed: () { Get.back(); authController.logoutUser(); },
              style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent, elevation: 0, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
              child: const Text("Logout", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF7F8FA), 
      appBar: AppBar(
        title: const Text("Profile", style: TextStyle(fontWeight: FontWeight.w800, letterSpacing: 0.5)),
        elevation: 0,
        backgroundColor: Colors.transparent,
        centerTitle: true,
        actions: [
          Obx(() => IconButton(
            onPressed: () {
              if (isEdit.value) {
                isEdit.value = false;
                
                // Decide the final about text
                String finalAbout = tempAbout.value.isNotEmpty 
                    ? tempAbout.value 
                    : (profileController.currentUser.value.about ?? "");

                // Update Backend
                profileController.updateProfile(
                  imagePath.value,
                  profileController.currentUser.value.name ?? "",
                  finalAbout, 
                  profileController.currentUser.value.phoneNumber ?? "",
                );

                // Clear temp states
                imagePath.value = ""; 
                tempAbout.value = "";
              } else {
                isEdit.value = true;
              }
            },
            // 🔥 FIXED: Changed the edit icon to the modern square one
            icon: Icon(
              isEdit.value ? Icons.check_circle_rounded : Icons.edit_square, 
              color: isEdit.value ? Colors.green : Colors.grey.shade700,
              size: 28,
            ),
          )),
          IconButton(onPressed: () => showLogoutDialog(), icon: const Icon(Icons.power_settings_new_rounded, color: Colors.redAccent, size: 26)),
        ],
      ),
      body: Stack(
        children: [
          // ==========================================
          // 🔥 REAL-TIME DB SYNC ENGINE APPLIED HERE
          // ==========================================
          StreamBuilder<DocumentSnapshot>(
            stream: FirebaseFirestore.instance.collection("users").doc(FirebaseAuth.instance.currentUser!.uid).snapshots(),
            builder: (context, snapshot) {
              
              // 1. Fallback to local controller values
              String liveName = profileController.currentUser.value.name ?? "User";
              String liveAbout = profileController.currentUser.value.about ?? "";
              String liveGupshupId = profileController.currentUser.value.gupshupId ?? "Generating...";
              String liveEmail = profileController.currentUser.value.email ?? "";
              String liveProfileImage = profileController.currentUser.value.profileImage ?? "";

              // 2. Overwrite with fresh LIVE data from Firestore if available
              if (snapshot.hasData && snapshot.data!.exists) {
                var data = snapshot.data!.data() as Map<String, dynamic>?;
                if (data != null) {
                  if (data['name'] != null && data['name'].toString().isNotEmpty) liveName = data['name'];
                  if (data['about'] != null && data['about'].toString().isNotEmpty) liveAbout = data['about'];
                  if (data['gupshupId'] != null && data['gupshupId'].toString().isNotEmpty) liveGupshupId = data['gupshupId'];
                  if (data['email'] != null && data['email'].toString().isNotEmpty) liveEmail = data['email'];
                  if (data['profileImage'] != null && data['profileImage'].toString().isNotEmpty) liveProfileImage = data['profileImage'];
                }
              }

              // Handle empty status naturally
              if (liveAbout.isEmpty) liveAbout = "Tap to select status";

              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: ListView(
                  physics: const BouncingScrollPhysics(),
                  children: [
                    const SizedBox(height: 20),
                    
                    // --- PROFILE IMAGE (LIVE SYNC) ---
                    Center(
                      child: Obx(() => InkWell(
                        onTap: isEdit.value ? () async {
                          imagePath.value = await imagePickerController.pickImage(ImageSource.gallery);
                        } : null,
                        child: SizedBox(
                          height: 160, width: 160,
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              Container(
                                decoration: BoxDecoration(shape: BoxShape.circle, boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 20, offset: const Offset(0, 10))], border: Border.all(color: Colors.white, width: 5)),
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(100),
                                  child: imagePath.value != ""
                                      ? Image.file(File(imagePath.value), fit: BoxFit.cover, width: 150, height: 150)
                                      : liveProfileImage.isEmpty
                                          ? Image.asset(AssetsImage.defaultProfileUrl, fit: BoxFit.cover, width: 150, height: 150)
                                          : CachedNetworkImage(
                                              imageUrl: liveProfileImage,
                                              fit: BoxFit.cover, width: 150, height: 150,
                                              cacheKey: liveProfileImage,
                                              fadeInDuration: Duration.zero,
                                              fadeOutDuration: Duration.zero,
                                              placeholder: (context, url) => Container(color: Colors.grey[200]),
                                              errorWidget: (context, url, error) => const Icon(Icons.person, size: 50, color: Colors.grey),
                                            ),
                                ),
                              ),
                              if (isEdit.value)
                                Positioned(
                                  bottom: 5, right: 5,
                                  child: Container(
                                    padding: const EdgeInsets.all(10),
                                    decoration: BoxDecoration(color: Theme.of(context).colorScheme.primary, shape: BoxShape.circle, border: Border.all(color: Colors.white, width: 3)),
                                    child: const Icon(Icons.camera_enhance_rounded, color: Colors.white, size: 20),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      )),
                    ),
                    const SizedBox(height: 40),

                    // --- 1. NAME FIELD ---
                    _buildStaticField(context, "Name", Icons.person_outline_rounded, liveName),

                    // --- 2. ABOUT FIELD (LIVE + PREVIEW SYNC) ---
                    Obx(() {
                      // Show preview if we are editing and have selected something temporarily
                      String displayAbout = (isEdit.value && tempAbout.value.isNotEmpty) 
                          ? tempAbout.value 
                          : liveAbout;

                      return InkWell(
                        onTap: isEdit.value ? () => showAboutSelectionSheet() : null,
                        child: Padding(
                          padding: const EdgeInsets.only(bottom: 20, left: 10),
                          child: Row(
                            children: [
                              Icon(Icons.info_outline_rounded, color: isEdit.value ? Colors.green : Colors.grey.shade400, size: 24),
                              const SizedBox(width: 20),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text("About", style: TextStyle(fontSize: 13, color: Colors.grey.shade500, fontWeight: FontWeight.w600)),
                                    const SizedBox(height: 4),
                                    Text(
                                      displayAbout,
                                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.black87),
                                    ),
                                  ],
                                ),
                              ),
                              if (isEdit.value) const Icon(Icons.arrow_drop_down_circle_outlined, color: Colors.green, size: 20),
                            ],
                          ),
                        ),
                      );
                    }),

                    // --- 3. GUPSHUP ID FIELD ---
                    _buildGupshupIdField(context, liveGupshupId),

                    // --- 4. EMAIL FIELD ---
                    _buildStaticField(context, "Email", Icons.alternate_email_rounded, liveEmail),
                    
                    const SizedBox(height: 40), // Adjusted bottom padding since footer is gone
                  ],
                ),
              );
            }
          ),
          
          // 🔥 FIXED: Bottom Footer "Built by Sid" has been completely removed.
        ],
      ),
    );
  }

  Widget _buildStaticField(BuildContext context, String label, IconData icon, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20, left: 10),
      child: Row(
        children: [
          Icon(icon, color: Colors.grey.shade400, size: 24),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: TextStyle(fontSize: 13, color: Colors.grey.shade500, fontWeight: FontWeight.w600)),
                const SizedBox(height: 4),
                Text(value, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.black87)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGupshupIdField(BuildContext context, String id) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20, left: 10),
      child: Row(
        children: [
          Icon(Icons.vpn_key_outlined, color: Theme.of(context).colorScheme.primary, size: 24),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("GupShup ID", style: TextStyle(fontSize: 13, color: Colors.grey.shade500, fontWeight: FontWeight.w600)),
                const SizedBox(height: 4),
                Text(id, style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, letterSpacing: 1.5, color: Theme.of(context).colorScheme.primary)),
              ],
            ),
          ),
          IconButton(
            onPressed: () {
              Clipboard.setData(ClipboardData(text: id));
              Get.snackbar("Copied!", "ID copied to clipboard", snackPosition: SnackPosition.BOTTOM, backgroundColor: Colors.black87, colorText: Colors.white, margin: const EdgeInsets.all(15));
            },
            icon: Icon(Icons.copy_all_rounded, size: 22, color: Colors.grey.shade400),
          )
        ],
      ),
    );
  }
}