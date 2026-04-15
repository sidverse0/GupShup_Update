import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart'; 
import 'package:get/get.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:sampark/Controller/ContactController.dart';
import 'package:sampark/Controller/ProfileController.dart'; 

import 'package:zego_uikit_prebuilt_call/zego_uikit_prebuilt_call.dart';
import 'package:zego_uikit_signaling_plugin/zego_uikit_signaling_plugin.dart'; 
import 'package:zego_uikit/zego_uikit.dart'; 

import 'package:sampark/Config/PagePath.dart';
import 'package:sampark/Config/Themes.dart';
import 'package:sampark/Controller/AppConntroller.dart'; 
import 'package:sampark/Controller/GroupController.dart';
import 'package:sampark/Controller/NetworkController.dart'; 
import 'package:sampark/Pages/SplacePage/SplacePage.dart';
import 'package:sampark/firebase_options.dart';

// 🔥 IMPORT MODELS AND PAGES FOR ROUTING
import 'package:sampark/Model/UserMode.dart';
import 'package:sampark/Model/GroupModel.dart';
import 'package:sampark/Pages/Chat/ChatPage.dart';
import 'package:sampark/Pages/GroupChat/GroupChat.dart';

// ==========================================
// 🔥 THE MASTER TRACKER: SMART MUTE LOGIC
// ==========================================
class ActiveChatTracker {
  static String activeRoomId = "";
}

// ==========================================
// 🔥 PHASE 2: SMART DEEP LINKING ROUTER (HOT-RELOAD BULLETPROOF FIX)
// ==========================================
class NotificationRouter {
  static Future<void> handleNotificationClick(Map<String, dynamic> data) async {
    try {
      String roomId = data['roomId'] ?? "";
      if (roomId.isEmpty) return;

      // 🔥 SENIOR DEV FIX: Context Ready Checker
      // Ye tab tak wait karega jab tak GetMaterialApp puri tarah screen par load na ho jaye
      int retries = 0;
      while (Get.key.currentContext == null && retries < 50) {
        await Future.delayed(const Duration(milliseconds: 100));
        retries++;
      }

      String currentUid = FirebaseAuth.instance.currentUser?.uid ?? "";
      if (currentUid.isEmpty) return; // User logged out hai toh ignore karo

      // 1. Is it a Group Chat?
      var groupDoc = await FirebaseFirestore.instance.collection("groups").doc(roomId).get();
      if (groupDoc.exists && groupDoc.data() != null) {
        GroupModel groupModel = GroupModel.fromJson(groupDoc.data()!);
        Get.to(() => GroupChatPage(groupModel: groupModel));
        return;
      }

      // 2. If not Group, it MUST be a Single Chat
      String targetId = roomId.replaceAll(currentUid, "");
      if (targetId.isNotEmpty) {
        var userDoc = await FirebaseFirestore.instance.collection("users").doc(targetId).get();
        if (userDoc.exists && userDoc.data() != null) {
          UserModel userModel = UserModel.fromJson(userDoc.data() as Map<String, dynamic>);
          Get.to(() => ChatPage(userModel: userModel));
          return;
        }
      }
    } catch (e) {
      debugPrint("Smart Routing Error: $e");
    }
  }
}

final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin = FlutterLocalNotificationsPlugin();

// 🔥 THE GHOST KILLER: Pure Native Navigator Key
final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  
  bool isZegoCall = message.data.containsKey('zego'); 
  
  if (!isZegoCall && message.notification == null && message.data.isNotEmpty) {
    const AndroidInitializationSettings initializationSettingsAndroid = AndroidInitializationSettings('ic_stat_name');
    
    await flutterLocalNotificationsPlugin.initialize(
      settings: const InitializationSettings(android: initializationSettingsAndroid),
    );

    String title = message.data['title'] ?? message.data['senderName'] ?? "GupShup";
    String body = message.data['body'] ?? "New message";

    AndroidNotificationDetails androidNotificationDetails = const AndroidNotificationDetails(
      'gupshup_high_importance', 
      'GupShup Notifications', 
      importance: Importance.max,
      priority: Priority.high,
      icon: 'ic_stat_name', 
      color: Color(0xFF4A3298), 
      category: AndroidNotificationCategory.message, 
    );

    NotificationDetails notificationDetails = NotificationDetails(android: androidNotificationDetails);

    await flutterLocalNotificationsPlugin.show(
      id: message.hashCode,
      title: title, 
      body: body, 
      notificationDetails: notificationDetails,
      // 🔥 SENIOR DEV FIX: Routing ke liye real data bhej rahe hain ab
      payload: jsonEncode(message.data), 
    );
  }
}

void main() async {
  WidgetsBinding widgetsBinding = WidgetsFlutterBinding.ensureInitialized();
  FlutterNativeSplash.preserve(widgetsBinding: widgetsBinding);
  
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  ZegoUIKitPrebuiltCallInvitationService().setNavigatorKey(navigatorKey);
  
  ZegoUIKit().initLog().then((value) {
    ZegoUIKitPrebuiltCallInvitationService().useSystemCallingUI(
      [ZegoUIKitSignalingPlugin()],
    );
  });

  const AndroidInitializationSettings initializationSettingsAndroid = AndroidInitializationSettings('ic_stat_name');
  await flutterLocalNotificationsPlugin.initialize(
    settings: const InitializationSettings(android: initializationSettingsAndroid),
    onDidReceiveNotificationResponse: (NotificationResponse response) {
      // 🔥 STATE 1: App is Foreground & Local Notification is clicked
      if (response.payload != null && response.payload != 'home') {
        try {
          Map<String, dynamic> data = jsonDecode(response.payload!);
          NotificationRouter.handleNotificationClick(data);
        } catch (e) {
          Get.toNamed('/homePage'); 
        }
      } else {
        Get.toNamed('/homePage');
      }
    },
  );

  FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

  FirebaseMessaging.onMessage.listen((RemoteMessage message) async {
    bool isZegoCall = message.data.containsKey('zego');
    if (!isZegoCall && (message.data.isNotEmpty || message.notification != null)) {
      
      String incomingRoomId = message.data['roomId'] ?? "";
      
      if (incomingRoomId.isNotEmpty && incomingRoomId == ActiveChatTracker.activeRoomId) {
        debugPrint("🚫 Smart Muted: User is currently active in room $incomingRoomId");
        return; 
      }

      String title = message.data['title'] ?? message.notification?.title ?? message.data['senderName'] ?? "GupShup";
      String body = message.data['body'] ?? message.notification?.body ?? "New message";

      AndroidNotificationDetails androidNotificationDetails = const AndroidNotificationDetails(
        'gupshup_high_importance',
        'GupShup Notifications',
        importance: Importance.max,
        priority: Priority.high,
        icon: 'ic_stat_name', 
        color: Color(0xFF4A3298),
        category: AndroidNotificationCategory.message,
      );

      flutterLocalNotificationsPlugin.show(
        id: message.hashCode,
        title: title,
        body: body,
        notificationDetails: NotificationDetails(android: androidNotificationDetails),
        // 🔥 SENIOR DEV FIX: Routing payload updated
        payload: jsonEncode(message.data), 
      );
    }
  });

  // 🔥 STATE 2: App is Background & Notification tapped
  FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
    NotificationRouter.handleNotificationClick(message.data);
  });

  // 🔥 STATE 3: App is Terminated (Killed) & Notification tapped
  FirebaseMessaging.instance.getInitialMessage().then((RemoteMessage? message) {
    if (message != null) {
      // Smart Buffer: 3.5 sec delay taaki Splash Animation khatam ho aur HomePage load ho jaye
      Future.delayed(const Duration(milliseconds: 3500), () {
        NotificationRouter.handleNotificationClick(message.data);
      });
    }
  });

  // Terminated State for Local Notifications fallback
  final NotificationAppLaunchDetails? launchDetails = await flutterLocalNotificationsPlugin.getNotificationAppLaunchDetails();
  if (launchDetails?.didNotificationLaunchApp ?? false) {
    String? payload = launchDetails?.notificationResponse?.payload;
    if (payload != null && payload != 'home') {
      Future.delayed(const Duration(milliseconds: 3500), () {
        try {
          Map<String, dynamic> data = jsonDecode(payload);
          NotificationRouter.handleNotificationClick(data);
        } catch(e) {}
      });
    }
  }

  await FirebaseMessaging.instance.setForegroundNotificationPresentationOptions(
    alert: true, badge: true, sound: true,
  );

  Get.put(AppController(), permanent: true);
  Get.put(NetworkController(), permanent: true); 
  
  // 🔥 THE FIX: Engine Starting Sequence (Pehle Profile, Fir Contact, Fir Group)
  Get.put(ProfileController(), permanent: true);
  Get.put(ContactController(), permanent: true);
  Get.put(GroupController(), permanent: true);

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      navigatorKey: navigatorKey, 
      title: 'GupShup',
      debugShowCheckedModeBanner: false,
      theme: lightTheme,
      getPages: pagePath,
      darkTheme: darkTheme,
      themeMode: ThemeMode.light,
      builder: (BuildContext context, Widget? child) {
        return Stack(
          children: [
            child!,
            ZegoUIKitPrebuiltCallMiniOverlayPage(
              contextQuery: () => navigatorKey.currentState?.context ?? context, 
            ),
          ],
        );
      },
      home: const SplacePage(), 
    );
  }
}