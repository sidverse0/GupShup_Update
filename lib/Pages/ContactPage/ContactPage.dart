import 'package:cached_network_image/cached_network_image.dart'; 
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart'; 
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:sampark/Controller/ChatController.dart';
import 'package:sampark/Controller/ContactController.dart';
import 'package:sampark/Controller/ProfileController.dart';
import 'package:sampark/Model/UserMode.dart';
import 'package:sampark/Pages/Chat/ChatPage.dart';
import 'package:sampark/Pages/Groups/NewGroup/NewGroup.dart';
import 'package:sampark/Widget/PrimaryButton.dart'; 

import '../../Config/Images.dart';
import '../Home/Widget/ChatTile.dart';

class ContactPage extends StatelessWidget {
  const ContactPage({super.key});

  @override
  Widget build(BuildContext context) {
    ContactController contactController = Get.put(ContactController());
    ProfileController profileController = Get.put(ProfileController());
    Get.put(ChatController());

    final TextEditingController searchController = TextEditingController();

    // 🔥 PREMIUM SEARCH DIALOG (Unchanged Logic)
    void showSearchByIdDialog() {
      searchController.clear(); 
      
      Get.generalDialog(
        barrierDismissible: true,
        barrierLabel: "Search",
        transitionDuration: const Duration(milliseconds: 300),
        pageBuilder: (context, anim1, anim2) => const SizedBox(),
        transitionBuilder: (context, anim1, anim2, child) {
          return Transform.scale(
            scale: anim1.value,
            child: Opacity(
              opacity: anim1.value,
              child: Dialog(
                backgroundColor: Colors.transparent, 
                elevation: 0,
                insetPadding: const EdgeInsets.symmetric(horizontal: 20), 
                child: StatefulBuilder( 
                  builder: (context, setState) {
                    return Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(25), 
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(35),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.1),
                            blurRadius: 20,
                            offset: const Offset(0, 10)
                          )
                        ]
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(18),
                            decoration: BoxDecoration(
                              color: const Color(0xFF00BFA5).withOpacity(0.1),
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: const Color(0xFF00BFA5).withOpacity(0.15),
                                  blurRadius: 15,
                                  spreadRadius: 2,
                                )
                              ]
                            ),
                            child: const Icon(
                              Icons.person_search_rounded, 
                              size: 38, 
                              color: Color(0xFF00BFA5),
                            ),
                          ),
                          const SizedBox(height: 20),
                          
                          const Text("Find Connection", 
                              style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: Color(0xFF111B21))),
                          const SizedBox(height: 8),
                          
                          const Text("Enter the 8-digit unique GupShup ID", 
                              textAlign: TextAlign.center,
                              style: TextStyle(color: Colors.grey, fontSize: 13, fontWeight: FontWeight.w500)),
                          const SizedBox(height: 30), 
                          
                          SizedBox(
                            height: 55, 
                            child: Stack(
                              alignment: Alignment.center,
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween, 
                                  children: List.generate(8, (index) {
                                    String digit = "";
                                    if (searchController.text.length > index) {
                                      digit = searchController.text[index];
                                    }
                                    
                                    bool isFocused = searchController.text.length == index || (searchController.text.length == 8 && index == 7);
                                    bool hasData = searchController.text.length > index;
                                    
                                    return AnimatedContainer(
                                      duration: const Duration(milliseconds: 200),
                                      width: 32, 
                                      height: 50,
                                      alignment: Alignment.center,
                                      decoration: BoxDecoration(
                                        color: isFocused ? Colors.white : (hasData ? const Color(0xFFE0F2F1) : Colors.grey.shade50),
                                        borderRadius: BorderRadius.circular(10), 
                                        border: Border.all(
                                          color: isFocused ? const Color(0xFF00BFA5) : (hasData ? const Color(0xFF00BFA5).withOpacity(0.5) : Colors.grey.shade300),
                                          width: isFocused ? 2.5 : 1.5, 
                                        ),
                                        boxShadow: isFocused ? [
                                          BoxShadow(color: const Color(0xFF00BFA5).withOpacity(0.2), blurRadius: 8, offset: const Offset(0, 3))
                                        ] : [],
                                      ),
                                      child: Text(
                                        digit,
                                        style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: Color(0xFF111B21)), 
                                      ),
                                    );
                                  }),
                                ),
                                
                                Positioned.fill(
                                  child: Opacity(
                                    opacity: 0.0, 
                                    child: TextField(
                                      controller: searchController,
                                      keyboardType: TextInputType.number,
                                      inputFormatters: [FilteringTextInputFormatter.digitsOnly], 
                                      maxLength: 8,
                                      autofocus: true, 
                                      showCursor: false,
                                      decoration: const InputDecoration(
                                        counterText: "",
                                        border: InputBorder.none,
                                      ),
                                      onChanged: (val) {
                                        setState(() {}); 
                                      },
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          
                          const SizedBox(height: 35), 
                          
                          Row(
                            children: [
                              Expanded(
                                child: TextButton.icon(
                                  onPressed: () => Get.back(),
                                  icon: const Icon(Icons.cancel_rounded, color: Colors.redAccent, size: 20),
                                  label: const Text("Cancel", style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold, fontSize: 15), maxLines: 1),
                                  style: TextButton.styleFrom(
                                    padding: const EdgeInsets.symmetric(vertical: 14), 
                                    backgroundColor: Colors.redAccent.withOpacity(0.08),
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: ElevatedButton.icon(
                                  onPressed: () async {
                                    String inputId = searchController.text;
                                    
                                    if (inputId == profileController.currentUser.value.gupshupId) {
                                      Get.back();
                                      Get.snackbar("Wait!", "You cannot search for your own ID",
                                          backgroundColor: Colors.orangeAccent, colorText: Colors.white);
                                      return;
                                    }

                                    if (inputId.length == 8) {
                                      UserModel? foundUser = await contactController.searchUserById(inputId);
                                      Get.back();
                                      if (foundUser != null) {
                                        _showUserFoundDialog(foundUser, contactController);
                                      } else {
                                        Get.snackbar("Not Found", "No user found with this ID",
                                            snackPosition: SnackPosition.BOTTOM,
                                            backgroundColor: Colors.redAccent, colorText: Colors.white);
                                      }
                                      searchController.clear();
                                    } else {
                                      Get.snackbar("Incomplete ID", "Please enter the full 8-digit ID.",
                                            snackPosition: SnackPosition.BOTTOM,
                                            backgroundColor: Colors.redAccent.withOpacity(0.8), colorText: Colors.white);
                                    }
                                  },
                                  icon: const Icon(Icons.person_search_rounded, color: Colors.white, size: 20),
                                  label: const Text("Search", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15), maxLines: 1),
                                  style: ElevatedButton.styleFrom(
                                    padding: const EdgeInsets.symmetric(vertical: 14), 
                                    backgroundColor: const Color(0xFF00BFA5),
                                    elevation: 6,
                                    shadowColor: const Color(0xFF00BFA5).withOpacity(0.5),
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                                  ),
                                ),
                              ),
                            ],
                          )
                        ],
                      ),
                    );
                  }
                ),
              ),
            ),
          );
        },
      );
    }

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text("Select Contact", style: TextStyle(fontWeight: FontWeight.w700, color: Colors.black87)),
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.white,
        iconTheme: const IconThemeData(color: Colors.black87),
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Colors.white, Colors.grey.shade50],
          ),
        ),
        // 🔥 THE FIX: Replaced ListView with a Column for Fixed Headers
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 10),
            
            // ==========================================
            // 🔥 HORIZONTAL CARDS ROW (Now Fixed at Top)
            // ==========================================
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildCircleAction(
                  title: "Find\nFriend",
                  icon: Icons.person_search_rounded,
                  color: const Color(0xFF00BFA5),
                  onTap: () => showSearchByIdDialog(),
                ),
                _buildCircleAction(
                  title: "New\nGroup",
                  icon: Icons.group_add_rounded,
                  color: const Color(0xFF2979FF),
                  onTap: () => Get.to(const NewGroup()),
                ),
                _buildCircleAction(
                  title: "Friend\nRequests",
                  icon: Icons.person_add_alt_1_rounded, 
                  color: Colors.orange.shade400,
                  onTap: () => Get.to(() => ConnectionRequestPage(contactController: contactController)),
                  badgeStream: contactController.getReceivedRequests().map((list) => list.length),
                ),
              ],
            ),
            
            const SizedBox(height: 25),
            Divider(color: Colors.grey.shade200, thickness: 1.5, height: 1),

            // --- FRIENDS LIST HEADER (Now Fixed) ---
            const Padding(
              padding: EdgeInsets.only(top: 20, bottom: 15, left: 20),
              child: Text("YOUR FRIENDS", 
                style: TextStyle(fontWeight: FontWeight.w800, color: Colors.grey, fontSize: 12, letterSpacing: 1.5)),
            ),

            // ==========================================
            // 🔥 SCROLLABLE FRIENDS LIST 
            // ==========================================
            Expanded(
              child: Obx(() {
                if (contactController.friendList.isEmpty) {
                  return _buildEmptyState();
                }
                return ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 5),
                  physics: const BouncingScrollPhysics(),
                  itemCount: contactController.friendList.length,
                  itemBuilder: (context, index) {
                    UserModel user = contactController.friendList[index];
                    
                    return Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: StreamBuilder<DocumentSnapshot>(
                        stream: FirebaseFirestore.instance.collection("users").doc(user.id).snapshots(),
                        builder: (context, userSnapshot) {
                          UserModel liveUser = user; 
                          
                          if (userSnapshot.hasData && userSnapshot.data!.exists) {
                            var data = userSnapshot.data!.data() as Map<String, dynamic>;
                            liveUser = UserModel.fromJson(data); 
                          }

                          return InkWell(
                            borderRadius: BorderRadius.circular(20),
                            onTap: () => Get.to(ChatPage(userModel: liveUser)),
                            child: ChatTile(
                              imageUrl: liveUser.profileImage ?? AssetsImage.defaultProfileUrl,
                              name: liveUser.name ?? "User",
                              lastChat: liveUser.about ?? "Hey there!",
                              status: liveUser.status,
                              lastSeen: liveUser.toJson()['lastSeen']?.toString() ?? "",
                              lastTime: "",
                              targetUserId: liveUser.id, 
                            ),
                          );
                        }
                      ),
                    );
                  },
                );
              }),
            ),
          ],
        ),
      ),
    );
  }

  // 🔥 HELPER: MODERN CIRCULAR ACTION 
  Widget _buildCircleAction({required String title, required IconData icon, required Color color, required VoidCallback onTap, Stream<int>? badgeStream}) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                width: 65,
                height: 65,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white,
                  boxShadow: [
                    BoxShadow(color: color.withOpacity(0.2), blurRadius: 15, offset: const Offset(0, 5)),
                  ],
                  border: Border.all(color: color.withOpacity(0.1), width: 2),
                ),
                child: Center(
                  child: Icon(icon, color: color, size: 28),
                ),
              ),
              if (badgeStream != null)
                Positioned(
                  top: -2,
                  right: -2,
                  child: StreamBuilder<int>(
                    stream: badgeStream,
                    builder: (context, snapshot) {
                      if (snapshot.hasData && snapshot.data! > 0) {
                        return Container(
                          padding: const EdgeInsets.all(6),
                          decoration: const BoxDecoration(
                            color: Colors.redAccent,
                            shape: BoxShape.circle,
                          ),
                          child: Text(
                            snapshot.data.toString(),
                            style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                          ),
                        );
                      }
                      return const SizedBox();
                    }
                  ),
                )
            ],
          ),
          const SizedBox(height: 8),
          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFF111B21), height: 1.2),
          ),
        ],
      ),
    );
  }

// 🔥 HELPER: EMPTY STATE DESIGN (Phase 1: 100% Bulletproof Centering)
  Widget _buildEmptyState() {
    return Center( // 🔥 THE ULTIMATE FIX: Ye forcibly screen ke center me set karega
      child: SingleChildScrollView( 
        physics: const BouncingScrollPhysics(),
        child: Column(
          mainAxisSize: MainAxisSize.min, // Ye ensure karega ki column sirf apni zarurat ki jagah le
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center, 
          children: [
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(35),
              decoration: BoxDecoration(color: Colors.grey.shade100, shape: BoxShape.circle),
              child: Icon(Icons.people_alt_outlined, size: 70, color: Colors.grey.shade300),
            ),
            const SizedBox(height: 20),
            const Text("No Connections Found", 
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF111B21))),
            const SizedBox(height: 8),
            const Text("Search using a GupShup ID to connect\nwith your friends securely.", 
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey, fontSize: 14, height: 1.4)),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }
  // 🔥 DIALOG: USER FOUND RESULT (Unchanged)
  void _showUserFoundDialog(UserModel user, ContactController controller) {
    Get.dialog(
      Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
        child: Padding(
          padding: const EdgeInsets.all(25),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Stack(
                alignment: Alignment.bottomRight,
                children: [
                  SizedBox(
                    width: 110,
                    height: 110,
                    child: ClipOval(
                      child: StreamBuilder<DocumentSnapshot>(
                        stream: FirebaseFirestore.instance.collection("users").doc(user.id).snapshots(),
                        builder: (context, snapshot) {
                          String liveImage = user.profileImage ?? AssetsImage.defaultProfileUrl;
                          if (snapshot.hasData && snapshot.data!.exists) {
                            var data = snapshot.data!.data() as Map<String, dynamic>?;
                            if (data != null && data['profileImage'] != null && data['profileImage'].toString().isNotEmpty) {
                              liveImage = data['profileImage'];
                            }
                          }
                          return CachedNetworkImage(
                            imageUrl: liveImage.isEmpty ? AssetsImage.defaultProfileUrl : liveImage,
                            fit: BoxFit.cover,
                            cacheKey: liveImage,
                            fadeInDuration: Duration.zero,
                            fadeOutDuration: Duration.zero,
                            placeholder: (context, url) => Container(color: Colors.grey.shade200),
                            errorWidget: (context, url, error) => const Icon(Icons.person, color: Colors.grey, size: 40),
                          );
                        }
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.all(6),
                    decoration: const BoxDecoration(color: Colors.green, shape: BoxShape.circle, border: Border.fromBorderSide(BorderSide(color: Colors.white, width: 2))),
                    child: const Icon(Icons.check, color: Colors.white, size: 16),
                  )
                ],
              ),
              const SizedBox(height: 20),
              StreamBuilder<DocumentSnapshot>(
                stream: FirebaseFirestore.instance.collection("users").doc(user.id).snapshots(),
                builder: (context, snapshot) {
                  String liveName = user.name ?? "User";
                  if (snapshot.hasData && snapshot.data!.exists) {
                    liveName = snapshot.data!.get('name') ?? liveName;
                  }
                  return Text(liveName, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold));
                }
              ),
              const SizedBox(height: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                decoration: BoxDecoration(color: Colors.blue.withOpacity(0.05), borderRadius: BorderRadius.circular(12)),
                child: Text("ID: ${user.gupshupId}", style: const TextStyle(color: Colors.blue, fontWeight: FontWeight.w800, letterSpacing: 1)),
              ),
              const SizedBox(height: 30),
              PrimaryButton(
                btnName: "Send Request",
                icon: Icons.send_rounded,
                ontap: () {
                  controller.sendConnectionRequest(user);
                  Get.back();
                },
              ),
              const SizedBox(height: 12),
              TextButton(onPressed: () => Get.back(), child: const Text("Not now", style: TextStyle(color: Colors.grey, fontWeight: FontWeight.bold))),
            ],
          ),
        ),
      ),
    );
  }
}

// ==========================================
// 🔥 NEW DEDICATED PAGE: CONNECTION REQUESTS (Unchanged)
// ==========================================
class ConnectionRequestPage extends StatelessWidget {
  final ContactController contactController;
  
  const ConnectionRequestPage({super.key, required this.contactController});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF9F5F0), 
      appBar: AppBar(
        title: const Text("Friend Requests", style: TextStyle(fontWeight: FontWeight.w700, color: Colors.black87)),
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.transparent,
        iconTheme: const IconThemeData(color: Colors.black87),
      ),
      body: StreamBuilder<List<UserModel>>(
        stream: contactController.getReceivedRequests(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.person_add_disabled_rounded, size: 80, color: Colors.grey.shade300),
                  const SizedBox(height: 16),
                  const Text("No Pending Requests", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black54)),
                  const SizedBox(height: 8),
                  const Text("You're all caught up!", style: TextStyle(color: Colors.grey)),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
            physics: const BouncingScrollPhysics(),
            itemCount: snapshot.data!.length,
            itemBuilder: (context, index) {
              UserModel user = snapshot.data![index];
              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 15, offset: const Offset(0, 5))],
                ),
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
                  leading: SizedBox(
                    width: 56,
                    height: 56,
                    child: ClipOval(
                      child: StreamBuilder<DocumentSnapshot>(
                        stream: FirebaseFirestore.instance.collection("users").doc(user.id).snapshots(),
                        builder: (context, userSnap) {
                          String liveImage = user.profileImage ?? AssetsImage.defaultProfileUrl;
                          if (userSnap.hasData && userSnap.data!.exists) {
                            var data = userSnap.data!.data() as Map<String, dynamic>?;
                            if (data != null && data['profileImage'] != null && data['profileImage'].toString().isNotEmpty) {
                              liveImage = data['profileImage'];
                            }
                          }
                          return CachedNetworkImage(
                            imageUrl: liveImage.isEmpty ? AssetsImage.defaultProfileUrl : liveImage,
                            fit: BoxFit.cover,
                            cacheKey: liveImage,
                            fadeInDuration: Duration.zero,
                            fadeOutDuration: Duration.zero,
                            placeholder: (context, url) => Container(color: Colors.grey.shade200),
                            errorWidget: (context, url, error) => const Icon(Icons.person, color: Colors.grey),
                          );
                        }
                      ),
                    ),
                  ),
                  title: Text(user.name ?? "User", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  subtitle: Text("ID: ${user.gupshupId}", style: const TextStyle(fontSize: 12, color: Colors.grey)),
                  
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Reject Button
                      InkWell(
                        onTap: () {
                          String myId = FirebaseAuth.instance.currentUser?.uid ?? "";
                          String targetId = user.id ?? "";
                          
                          if (myId.isNotEmpty && targetId.isNotEmpty) {
                            FirebaseFirestore.instance.collection("users").doc(myId)
                              .collection("receivedRequests").doc(targetId).delete();
                              
                            FirebaseFirestore.instance.collection("users").doc(targetId)
                              .collection("sentRequests").doc(myId).delete();
                          }
                        },
                        borderRadius: BorderRadius.circular(50),
                        child: Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: Colors.redAccent.withOpacity(0.1),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.close_rounded, color: Colors.redAccent, size: 22),
                        ),
                      ),
                      const SizedBox(width: 10),
                      
                      // Accept Button
                      InkWell(
                        onTap: () => contactController.acceptRequest(user),
                        borderRadius: BorderRadius.circular(50),
                        child: Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: const Color(0xFF00BFA5).withOpacity(0.1),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.check_rounded, color: Color(0xFF00BFA5), size: 22),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        }
      ),
    );
  }
}