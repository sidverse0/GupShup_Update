import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sampark/Controller/ContactController.dart';
import 'package:sampark/Controller/GroupController.dart';
import 'package:sampark/Model/UserMode.dart'; 
import 'package:sampark/Pages/Groups/NewGroup/GroupTitle.dart';
import 'package:sampark/Pages/Groups/NewGroup/SelectedMemberList.dart';
import 'package:sampark/Pages/Home/Widget/ChatTile.dart';
import '../../../Config/Images.dart';

class NewGroup extends StatelessWidget {
  const NewGroup({super.key});

  @override
  Widget build(BuildContext context) {
    ContactController contactController = Get.put(ContactController());
    GroupController groupController = Get.put(GroupController());

    const Color logoGreen = Color(0xFF68B984);
    const Color logoBlue = Color(0xFF3D85C6);

    return Scaffold(
      backgroundColor: const Color(0xFFF7F8FA), 
      appBar: AppBar(
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'New Group',
              style: TextStyle(fontWeight: FontWeight.w900, fontSize: 22, color: Color(0xFF111B21), letterSpacing: 0.5),
            ),
            Text(
              'Add members',
              style: TextStyle(fontWeight: FontWeight.w500, fontSize: 13, color: Colors.grey),
            ),
          ],
        ),
        elevation: 0,
        backgroundColor: Colors.white,
        iconTheme: const IconThemeData(color: Color(0xFF111B21)),
        titleSpacing: 0,
      ),
      
      floatingActionButton: Obx(
        () => AnimatedScale(
          scale: groupController.groupMembers.isEmpty ? 0.0 : 1.0,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOutBack,
          child: FloatingActionButton(
            backgroundColor: logoBlue,
            elevation: 6,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            onPressed: () {
              if (groupController.groupMembers.isEmpty) {
                Get.snackbar(
                  "Selection Required",
                  "Please select at least one friend to continue",
                  snackPosition: SnackPosition.BOTTOM,
                  backgroundColor: Colors.redAccent,
                  colorText: Colors.white,
                  margin: const EdgeInsets.all(15),
                  borderRadius: 15,
                );
              } else {
                Get.to(() => const GroupTitle(), transition: Transition.rightToLeft);
              }
            },
            child: const Icon(
              Icons.arrow_forward_rounded,
              color: Colors.white,
              size: 26,
            ),
          ),
        ),
      ),
      
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            color: Colors.white,
            child: const SelectedMembers(),
          ),
          
          const Divider(thickness: 1, height: 1, color: Color(0xFFE0E0E0)),

          // 🔥 PREMIUM UI FIX: Enhanced Header
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 10),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 12),
              decoration: BoxDecoration(
                color: logoGreen.withOpacity(0.05),
                borderRadius: BorderRadius.circular(15),
                border: Border.all(color: logoGreen.withOpacity(0.2)),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: logoGreen.withOpacity(0.2),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.group_add_rounded, size: 20, color: logoGreen),
                  ),
                  const SizedBox(width: 15),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Friends on GupShup",
                          style: TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 15,
                            letterSpacing: 0.5,
                            color: Colors.grey.shade800,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          "Select contacts to add to your new group",
                          style: TextStyle(
                            fontSize: 11,
                            color: Colors.grey.shade600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          
          Expanded(
            child: StreamBuilder<List<UserModel>>(
              stream: contactController.getContacts(), 
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(
                    child: CircularProgressIndicator(color: logoBlue, strokeWidth: 3),
                  );
                }
                
                if (snapshot.hasError) {
                  return Center(
                    child: Text("Connection Error: ${snapshot.error}", style: const TextStyle(color: Colors.red)),
                  );
                }
                
                if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(25),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(color: Colors.grey.shade200, blurRadius: 20, spreadRadius: 5)
                            ],
                          ),
                          child: Icon(Icons.person_search_rounded, size: 60, color: Colors.grey.shade400),
                        ),
                        const SizedBox(height: 25),
                        Text(
                          "No friends found",
                          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: Colors.grey.shade800),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          "Connect with friends using\nGupShup ID first!",
                          textAlign: TextAlign.center,
                          style: TextStyle(color: Colors.grey, fontSize: 14, height: 1.5, fontWeight: FontWeight.w500),
                        ),
                      ],
                    ),
                  );
                } else {
                  List<UserModel> friends = snapshot.data!;
                  
                  return ListView.builder(
                    itemCount: friends.length,
                    padding: const EdgeInsets.only(bottom: 100, top: 5), 
                    physics: const BouncingScrollPhysics(),
                    itemBuilder: (context, index) {
                      UserModel user = friends[index];
                      
                      return Obx(() {
                        bool isSelected = groupController.groupMembers.any((m) => m.id == user.id);
                        
                        return Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 6),
                          child: InkWell(
                            onTap: () => groupController.selectMember(user),
                            borderRadius: BorderRadius.circular(20), 
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 250),
                              decoration: BoxDecoration(
                                color: isSelected ? logoBlue.withOpacity(0.06) : Colors.white,
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                  color: isSelected ? logoBlue.withOpacity(0.4) : Colors.grey.shade100,
                                  width: isSelected ? 1.5 : 1,
                                ),
                                boxShadow: isSelected ? [] : [
                                  BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10, offset: const Offset(0, 4))
                                ]
                              ),
                              child: Stack(
                                alignment: Alignment.centerRight,
                                children: [
                                  ChatTile(
                                    imageUrl: user.profileImage ?? AssetsImage.defaultProfileUrl,
                                    name: user.name ?? "User",
                                    lastChat: user.about ?? "Available",
                                    lastTime: "",
                                    targetUserId: user.id, // LIVE ID INJECTED
                                  ),
                                  
                                  Positioned(
                                    right: 20,
                                    child: AnimatedScale(
                                      scale: isSelected ? 1.0 : 0.0,
                                      duration: const Duration(milliseconds: 250),
                                      curve: Curves.easeOutBack,
                                      child: Container(
                                        padding: const EdgeInsets.all(5),
                                        decoration: BoxDecoration(
                                          color: logoBlue,
                                          shape: BoxShape.circle,
                                          boxShadow: [
                                            BoxShadow(color: logoBlue.withOpacity(0.4), blurRadius: 8, offset: const Offset(0, 3))
                                          ],
                                        ),
                                        child: const Icon(Icons.check_rounded, color: Colors.white, size: 16),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      });
                    },
                  );
                }
              },
            ),
          ),
        ],
      ),
    );
  }
}