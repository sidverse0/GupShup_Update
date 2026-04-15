import 'dart:math'; 
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart'; // 🔥 PHASE 3 FIX: Imported to kill Ghost Tokens
import 'package:flutter/material.dart'; 
import 'package:get/get.dart';
import 'package:lottie/lottie.dart'; // 🔥 Lottie imported for error animation
import 'package:sampark/Model/UserMode.dart';
import 'package:sampark/Pages/Welcome/WelcomePage.dart'; 
import 'package:zego_uikit_prebuilt_call/zego_uikit_prebuilt_call.dart';
import 'package:zego_uikit_signaling_plugin/zego_uikit_signaling_plugin.dart';

class AuthController extends GetxController {
  final auth = FirebaseAuth.instance;
  final db = FirebaseFirestore.instance;
  RxBool isLoading = false.obs;

  void initZego(String uid, String name) {
    ZegoUIKitPrebuiltCallInvitationService().init(
      appID: 1259477981, 
      appSign: "feb7f385d54db1c82afd132af10a82b7d60de562804a18078619b8bba253a2b6", 
      userID: uid,
      userName: name,
      plugins: [ZegoUIKitSignalingPlugin()],
    );
  }

  Future<String> _generateUniqueGupshupId() async {
    String newId = "";
    bool isUnique = false;
    var rng = Random();
    while (!isUnique) {
      int randomNum = rng.nextInt(90000000) + 10000000;
      newId = randomNum.toString();
      var snapshot = await db.collection("users").where("gupshupId", isEqualTo: newId).get();
      if (snapshot.docs.isEmpty) {
        isUnique = true; 
      }
    }
    return newId;
  }

  Future<void> login(String email, String password) async {
    isLoading.value = true;
    try {
      UserCredential userCredential = await auth.signInWithEmailAndPassword(
        email: email, 
        password: password
      );
      DocumentSnapshot userDoc = await db.collection("users").doc(userCredential.user!.uid).get();
      if (userDoc.exists) {
        String userName = userDoc['name'] ?? "User";
        Map<String, dynamic> data = userDoc.data() as Map<String, dynamic>;
        if (!data.containsKey('gupshupId') || data['gupshupId'] == null || data['gupshupId'] == "") {
          String newId = await _generateUniqueGupshupId();
          await db.collection("users").doc(userCredential.user!.uid).update({
            'gupshupId': newId
          });
        }
        initZego(userCredential.user!.uid, userName); 
      }
      Get.offAllNamed("/homePage");
    } catch (e) {
      Get.snackbar("Login Error", e.toString());
    }
    isLoading.value = false;
  }

  Future<void> createUser(String email, String password, String name) async {
    isLoading.value = true;
    try {
      UserCredential userCredential = await auth.createUserWithEmailAndPassword(
        email: email, 
        password: password
      );
      await initUser(email, name);
      initZego(userCredential.user!.uid, name); 
      Get.offAllNamed("/homePage");
    } catch (e) {
      Get.snackbar("Signup Error", e.toString());
    }
    isLoading.value = false;
  }

  // ==========================================
  // 🔥 PHASE 3: BULLETPROOF LOGOUT & CLEANUP ENGINE
  // ==========================================
  Future<void> logoutUser() async {
    try {
      String? uid = auth.currentUser?.uid;
      
      // UX Feel: Loading Indicator
      Get.dialog(
        const Center(child: CircularProgressIndicator(color: Color(0xFF68B984))),
        barrierDismissible: false,
      );

      if (uid != null) {
        // Step 1: Wipe token from database & mark officially offline
        await db.collection("users").doc(uid).update({
          'fcmToken': "", // Empty string works best to prevent null crashes
          'status': 'Offline',
          'lastSeen': DateTime.now().toString(),
        });

        // Step 2: The Ghost Killer! Delete the token physically from the device service
        await FirebaseMessaging.instance.deleteToken();
      }
      
      // Step 3: Shutdown Calling Service smoothly
      ZegoUIKitPrebuiltCallInvitationService().uninit();
      
      // Step 4: Sign out from Firebase Core
      await auth.signOut();
      
      // Step 5: Master Reset - Destroy all cached Controllers
      Get.deleteAll(force: true);
      
      // Navigate out and clear stack
      Get.offAll(() => const WelcomePage());
      
    } catch (e) {
      if (Get.isDialogOpen ?? false) Get.back(); // close loading dialog
      print("Logout Error: $e");
      Get.snackbar("Error", "Logout failed. Please try again.");
    }
  }

  Future<void> initUser(String email, String name) async {
    String uniqueGupshupId = await _generateUniqueGupshupId();
    var newUser = UserModel(
      email: email,
      name: name,
      id: auth.currentUser!.uid,
      profileImage: "https://cdn-icons-png.flaticon.com/512/149/149071.png",
      gupshupId: uniqueGupshupId, 
    );
    try {
      await db.collection("users").doc(auth.currentUser!.uid).set(newUser.toJson());
    } catch (ex) {
      print("Firestore Error: $ex");
    }
  }

  // 🔥 SENIOR DEV FIX: Smart Anti-Spam Reset Logic with Premium Lottie Dialog
  Future<bool> resetPassword(String email) async {
    isLoading.value = true;
    try {
      // 1. Spam Protection: Check if email exists in our database
      var userCheck = await db.collection("users").where("email", isEqualTo: email).get();

      if (userCheck.docs.isEmpty) {
        // 🔥 Premium Animated Error Dialog
        Get.dialog(
          AlertDialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            contentPadding: const EdgeInsets.all(20),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.error_outline_rounded,
                  color: Colors.redAccent,
                  size: 80,
                ),
                const Text(
                  "Account Not Found",
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.redAccent),
                ),
                const SizedBox(height: 10),
                Text(
                  "The email $email is not registered with GupShup. Please sign up first.",
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.grey, fontSize: 13, height: 1.4),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF68B984),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      elevation: 0,
                    ),
                    onPressed: () => Get.back(),
                    child: const Text("OK", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                  ),
                ),
              ],
            ),
          )
        );
        return false;
      }

      // 2. If exists, send Firebase Reset Email
      await auth.sendPasswordResetEmail(email: email);
      return true; // Success trigger for UI

    } catch (ex) {
      Get.snackbar(
        "Reset Failed", 
        ex.toString(),
        backgroundColor: Colors.redAccent.withOpacity(0.1),
        colorText: Colors.red,
        snackPosition: SnackPosition.BOTTOM,
      );
      return false;
    } finally {
      isLoading.value = false;
    }
  }
}