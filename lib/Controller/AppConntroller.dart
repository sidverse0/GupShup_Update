import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:firebase_remote_config/firebase_remote_config.dart';
import 'package:firebase_database/firebase_database.dart'; // 🔥 RTDB Package
import 'package:flutter/material.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart'; 
import 'package:get/get.dart';
import 'package:package_info_plus/package_info_plus.dart';

class AppController extends GetxController with WidgetsBindingObserver {
  final remoteConfig = FirebaseRemoteConfig.instance;
  final _fcm = FirebaseMessaging.instance;

  // 🔥 Update Lock
  bool isUpdateRequired = false;

  @override
  void onInit() {
    super.onInit();
    WidgetsBinding.instance.addObserver(this);
    
    // Background execution
    initializeAppServices();
  }

  // 🚀 Initialize Everything
  Future<void> initializeAppServices() async {
    try {
      await setupRemoteConfig();
      await initNotificationPermissions(); // Notifications ab main.dart me handled hain
      setupPresenceSystem(); // 🔥 Bhoot Bhagane Wala System (RTDB)
    } catch (e) {
      print("Init Error: $e");
    } finally {
      FlutterNativeSplash.remove();
    }
  }

  @override
  void onClose() {
    WidgetsBinding.instance.removeObserver(this);
    super.onClose();
  }

  // 🛠️ SETUP NOTIFICATION PERMISSIONS
  Future<void> initNotificationPermissions() async {
    NotificationSettings settingsFcm = await _fcm.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );

    if (settingsFcm.authorizationStatus == AuthorizationStatus.authorized) {
      print('✅ User granted permission');
      await _fcm.subscribeToTopic("all_users");
      String? token = await _fcm.getToken();
      if (token != null) {
        saveTokenToFirestore(token);
      }
    }
  }

  // 💾 SAVE TOKEN TO FIRESTORE
  Future<void> saveTokenToFirestore(String token) async {
    final auth = FirebaseAuth.instance;
    if (auth.currentUser != null) {
      await FirebaseFirestore.instance
          .collection("users")
          .doc(auth.currentUser!.uid)
          .update({
        "fcmToken": token,
      }).catchError((e) => print("Token Update Error: $e"));
    }
  }

  // 🛠️ REMOTE CONFIG
  Future<void> setupRemoteConfig() async {
    try {
      await remoteConfig.setConfigSettings(RemoteConfigSettings(
        fetchTimeout: const Duration(seconds: 5), 
        minimumFetchInterval: Duration.zero, // Fast fetching for active development
      ));

      // 🔥 Added the new release_notes parameter default
      await remoteConfig.setDefaults({
        "latest_version": "1.0.0",
        "update_url": "https://google.com",
        "release_notes": "• Bug fixes and performance improvements.",
      });

      await remoteConfig.fetchAndActivate();
      checkUpdateLogic();
    } catch (e) {
      print("Remote Config Error: $e");
    }
  }

  // 🔥 FORCE UPDATE & LOOP FIX
  void checkUpdateLogic() async {
    PackageInfo packageInfo = await PackageInfo.fromPlatform();
    String currentAppVersion = packageInfo.version; // Local app version (e.g. 1.0.0)
    
    // Fetching the 3 parameters from Remote Config
    String newVersionFromServer = remoteConfig.getString("latest_version"); 
    String updateUrl = remoteConfig.getString("update_url");
    String releaseNotes = remoteConfig.getString("release_notes");

    // 🔥 SMART VERSION COMPARISON (The Loop Breaker)
    if (_isUpdateAvailable(currentAppVersion, newVersionFromServer)) {
      isUpdateRequired = true;
      
      // 🔥 SENDING 3 PARAMETERS TO UPDATE PAGE
      Get.offAllNamed("/updatePage", arguments: {
        'updateUrl': updateUrl,
        'releaseNotes': releaseNotes,
        'latestVersion': newVersionFromServer,
      });
    }
  }

  // 🔥 HELPER: Version comparison logic to prevent loops
  // E.g., checks if "1.2.0" > "1.0.0"
  bool _isUpdateAvailable(String currentVersion, String newVersion) {
    try {
      List<String> currentV = currentVersion.split('.');
      List<String> newV = newVersion.split('.');

      for (int i = 0; i < 3; i++) {
        int cV = int.parse(currentV.length > i ? currentV[i] : "0");
        int nV = int.parse(newV.length > i ? newV[i] : "0");
        if (nV > cV) return true; // Server is higher = Update needed
        if (nV < cV) return false; // Server is lower = No update
      }
      return false; // Versions are exact same
    } catch (e) {
      print("Version parse error: $e");
      return currentVersion != newVersion; // Fallback string comparison
    }
  }

  // 👻 PRO PRESENCE SYSTEM (Realtime Database)
  void setupPresenceSystem() {
    final auth = FirebaseAuth.instance;
    if (auth.currentUser == null) return;

    final String uid = auth.currentUser!.uid;
    final rtdb = FirebaseDatabase.instance;
    
    final myStatusRef = rtdb.ref("status/$uid");
    final connectedRef = rtdb.ref(".info/connected");

    connectedRef.onValue.listen((event) {
      final isConnected = event.snapshot.value as bool? ?? false;
      
      if (isConnected) {
        myStatusRef.onDisconnect().update({
          "status": "Offline",
          "lastSeen": ServerValue.timestamp,
        }).then((_) {
          myStatusRef.update({
            "status": "Online",
            "lastSeen": ServerValue.timestamp,
          });
          
          updateUserStatusFirestore("Online");
        });
      }
    });
  }

  // 🔥 LIFECYCLE
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);
    final auth = FirebaseAuth.instance;
    if (auth.currentUser == null) return;

    final myStatusRef = FirebaseDatabase.instance.ref("status/${auth.currentUser!.uid}");

    if (state == AppLifecycleState.resumed) {
      myStatusRef.update({"status": "Online", "lastSeen": ServerValue.timestamp});
      updateUserStatusFirestore("Online");
    } else if (state == AppLifecycleState.paused || state == AppLifecycleState.detached || state == AppLifecycleState.hidden) {
      myStatusRef.update({"status": "Offline", "lastSeen": ServerValue.timestamp});
      updateUserStatusFirestore("Offline");
    }
  }

  Future<void> updateUserStatusFirestore(String status) async {
    final auth = FirebaseAuth.instance;
    final db = FirebaseFirestore.instance;
    if (auth.currentUser != null) {
      try {
        await db.collection("users").doc(auth.currentUser!.uid).update({
          "status": status,
          "lastSeen": DateTime.now().toString(),
        });
      } catch (e) {
        print("Status Update Error: $e");
      }
    }
  }
}