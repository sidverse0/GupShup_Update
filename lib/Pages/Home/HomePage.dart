import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:permission_handler/permission_handler.dart'; 
import 'package:firebase_messaging/firebase_messaging.dart'; 
import 'package:cloud_firestore/cloud_firestore.dart'; 
import 'package:firebase_auth/firebase_auth.dart'; 
import 'package:flutter_rating_bar/flutter_rating_bar.dart'; 

import 'package:sampark/Config/Images.dart';
import 'package:sampark/Controller/AppConntroller.dart';
import 'package:sampark/Controller/ContactController.dart';
import 'package:sampark/Controller/GroupController.dart'; // Added this
import 'package:sampark/Controller/ImagePicker.dart';
import 'package:sampark/Controller/StatusController.dart';
import 'package:sampark/Pages/CallHistory/CallHistory.dart';
import 'package:sampark/Pages/Groups/GroupsPage.dart';
import 'package:sampark/Pages/Home/Widget/ChatsList.dart';
import 'package:sampark/Pages/Home/Widget/TabBar.dart';
import 'package:sampark/Pages/ProfilePage/ProfilePage.dart';
import 'package:sampark/Widget/demo.dart';

import '../../Config/Strings.dart';
import '../../Controller/CallController.dart';
import '../../Controller/ProfileController.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> with TickerProviderStateMixin {
  
  @override
  void initState() {
    super.initState();
    requestPermissions(); 
    saveFCMToken();        
  }

  Future<void> requestPermissions() async {
    Map<Permission, PermissionStatus> statuses = await [
      Permission.camera,
      Permission.microphone,
      Permission.notification,
      Permission.systemAlertWindow,
    ].request();

    if (statuses[Permission.camera]!.isDenied) {
      print("Camera permission denied");
    }
  }

  Future<void> saveFCMToken() async {
    try {
      String? token = await FirebaseMessaging.instance.getToken();
      if (token != null) {
        print("MERA FCM TOKEN: $token");
        
        String uid = FirebaseAuth.instance.currentUser!.uid;
        await FirebaseFirestore.instance.collection('users').doc(uid).update({
          'fcmToken': token,
        });
      }
    } catch (e) {
      print("Token Save Error: $e");
    }
  }

  void _showRatingDialog() {
    double userRating = 0;
    TextEditingController nameController = TextEditingController();
    TextEditingController commentController = TextEditingController();

    Get.dialog(
      AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Column(
          children: [
            const Icon(Icons.star_rounded, size: 50, color: Colors.amber),
            const SizedBox(height: 10),
            Text("Rate ${AppString.appName}", style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF111B21))),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text("How is your experience?", textAlign: TextAlign.center, style: TextStyle(color: Color(0xFF111B21))),
              const SizedBox(height: 15),
              RatingBar.builder(
                initialRating: 0,
                minRating: 1,
                direction: Axis.horizontal,
                allowHalfRating: true,
                itemCount: 5,
                itemPadding: const EdgeInsets.symmetric(horizontal: 4.0),
                itemBuilder: (context, _) => const Icon(
                  Icons.star_rounded,
                  color: Colors.amber,
                ),
                onRatingUpdate: (rating) {
                  userRating = rating;
                },
              ),
              const SizedBox(height: 20),
              TextField(
                controller: nameController,
                style: const TextStyle(color: Color(0xFF111B21)),
                decoration: InputDecoration(
                  hintText: "Your Name",
                  filled: true,
                  fillColor: const Color(0xFFF5F7FB),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: commentController,
                maxLines: 3,
                style: const TextStyle(color: Color(0xFF111B21)),
                decoration: InputDecoration(
                  hintText: "Your feedback...",
                  filled: true,
                  fillColor: const Color(0xFFF5F7FB),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text("Cancel", style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            onPressed: () {
              print("Rating: $userRating, Name: ${nameController.text}, Comment: ${commentController.text}");
              Get.back();
              Get.snackbar(
                "Thank You!", 
                "Your feedback has been submitted.",
                snackPosition: SnackPosition.BOTTOM, 
                backgroundColor: const Color(0xFF25D366).withOpacity(0.9), 
                colorText: Colors.white,
                margin: const EdgeInsets.all(15),
                borderRadius: 15
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF128C7E), 
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            child: const Text("Submit", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    TabController tabController = TabController(length: 3, vsync: this);
    ProfileController profileController = Get.put(ProfileController());
    ContactController contactController = Get.put(ContactController());
    GroupController groupController = Get.put(GroupController()); // Injecting correctly
    ImagePickerController imagePickerController = Get.put(ImagePickerController());
    StatusController statusController = Get.put(StatusController());
    CallController callController = Get.put(CallController());
    AppController appController = Get.put(AppController());

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.primaryContainer,
        elevation: 0, 
        title: Row(
          children: [
            Image.asset(
              "assets/logo.png",
              width: 35, 
              height: 35,
            ),
            const SizedBox(width: 12),
            Text(
              AppString.appName, 
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontSize: 21, 
                fontWeight: FontWeight.bold,
                letterSpacing: 1.1,
                color: Colors.white,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            onPressed: _showRatingDialog,
            icon: const Icon(Icons.star_outline_rounded, color: Colors.white), 
          ),
          IconButton(
            onPressed: () async {
              Get.to(const ProfilePage());
            },
            icon: const Icon(Icons.more_vert, color: Colors.white), 
          )
        ],
        bottom: myTabBar(tabController, context),
      ),
      floatingActionButton: InkWell(
        onTap: () {
          Get.toNamed("/contactPage");
        },
        borderRadius: BorderRadius.circular(30), 
        child: Container(
          width: 60,
          height: 60,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.2),
                blurRadius: 8,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Image.asset(
            "assets/logo.png", 
            fit: BoxFit.cover,
          ),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(10), 
        child: TabBarView(
          controller: tabController,
          children: [
            // Tab 1: Chats
            Obx(() {
                if(contactController.chatRoomList.isEmpty) {
                  return _buildEmptyState(context, Icons.chat_bubble_outline, "No Chats Found", "Start a GupShup! Tap below.");
                }
                return const ChatList();
            }),
            // Tab 2: Groups
            Obx(() {
                if(groupController.groupList.isEmpty) {
                  return _buildEmptyState(context, Icons.groups_3_outlined, "No Groups Found", "Create your tribe to stay connected!");
                }
                return const GroupPage();
            }),
            // Tab 3: Calls
            const CallHistory(),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context, IconData icon, String title, String subtitle) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(25),
            decoration: BoxDecoration(color: Colors.grey.withOpacity(0.05), shape: BoxShape.circle),
            child: Icon(icon, size: 70, color: Colors.grey.shade300),
          ),
          const SizedBox(height: 20),
          Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
          const SizedBox(height: 8),
          Text(subtitle, style: const TextStyle(color: Colors.grey), textAlign: TextAlign.center),
        ],
      ),
    );
  }
}