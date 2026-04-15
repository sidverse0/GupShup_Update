import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart'; 
import 'package:sampark/Controller/AppConntroller.dart'; 

import 'package:zego_uikit_prebuilt_call/zego_uikit_prebuilt_call.dart';
import 'package:zego_uikit_signaling_plugin/zego_uikit_signaling_plugin.dart';

class SplaceController extends GetxController {
  final auth = FirebaseAuth.instance;
  final db = FirebaseFirestore.instance;

  @override
  void onInit() {
    super.onInit();
    splaceHandle();
  }

  void splaceHandle() async {
    // 🔥 LOTTIE ANIMATION DELAY: 1500ms ko badhakar 3500ms (3.5 sec) kiya 
    // taaki user animation ka maza le sake
    await Future.delayed(const Duration(milliseconds: 3500));
    
    // Check if AppController is initialized
    AppController appCtrl = Get.find<AppController>();
    if (appCtrl.isUpdateRequired == true) {
      FlutterNativeSplash.remove();
      return; 
    }

    if (auth.currentUser == null) {
      // 🟢 USER NOT LOGGED IN: Welcome Page par bhejo
      FlutterNativeSplash.remove();
      Get.offAllNamed("/welcomePage"); 
    } else {
      // 🔵 USER LOGGED IN: Zego aur Profile data setup karo
      try {
        DocumentSnapshot userDoc = await db.collection("users").doc(auth.currentUser!.uid).get();
        if (userDoc.exists) {
          String userName = userDoc['name'] ?? "User"; 
          
          // Zego Initialization
          ZegoUIKitPrebuiltCallInvitationService().init(
            appID: 1259477981, 
            appSign: "feb7f385d54db1c82afd132af10a82b7d60de562804a18078619b8bba253a2b6", 
            userID: auth.currentUser!.uid,
            userName: userName,
            plugins: [ZegoUIKitSignalingPlugin()],
          );
        }
      } catch (e) {
        print("Zego Init Error on Splash: $e");
      }

      // Splash remove karke Dashboard/Home par bhejo
      FlutterNativeSplash.remove();
      // Chota sa extra delay smooth transition ke liye
      await Future.delayed(const Duration(milliseconds: 200));
      Get.offAllNamed("/homePage"); 
    }
  }

  @override
  void onClose() {
    // Cleanup if needed
    super.onClose();
  }
}