import 'dart:io';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';
import 'package:sampark/Model/UserMode.dart';

class ProfileController extends GetxController {
  final auth = FirebaseAuth.instance;
  final db = FirebaseFirestore.instance;
  RxBool isLoading = false.obs;
  
  // 🔥 ASLI SYNC ENGINE: Initial empty model
  Rx<UserModel> currentUser = UserModel().obs;

  @override
  void onInit() {
    super.onInit();
    // 🔥 ZERO-GLITCH METHOD: Direct Pipe with Firestore
    // Jaise hi Firestore me koi bhi change hoga (DP, Name, etc.), 
    // ye listener usse turant catch karke pure app me reflect kar dega.
    if (auth.currentUser != null) {
      db.collection("users").doc(auth.currentUser!.uid).snapshots().listen((snapshot) {
        if (snapshot.exists) {
          currentUser.value = UserModel.fromJson(snapshot.data()!);
          print("🚀 Global Sync: Profile Data Updated Instantly");
        }
      });
    }
  }

  // 🔥 CLEAN UP: updateProfile ab sirf data bhejega, sync listener khud sambhal lega
  Future<void> updateProfile(
    String imageUrl,
    String name,
    String about,
    String number,
  ) async {
    isLoading.value = true;
    try {
      String finalImageLink = currentUser.value.profileImage ?? "";

      // Image upload logic
      if (imageUrl.isNotEmpty) {
        String uploadedUrl = await uploadFileToFirebase(imageUrl);
        if (uploadedUrl.isNotEmpty) {
          finalImageLink = uploadedUrl; 
        }
      }

      // 🔥 Firestore update trigger
      // Note: Hum yahan local variable update nahi kar rahe, 
      // kyunki onInit wala listener khud hi change detect karke UI update kar dega.
      await db.collection("users").doc(auth.currentUser!.uid).update({
        "name": name.isNotEmpty ? name : currentUser.value.name,
        "about": about.isNotEmpty ? about : currentUser.value.about,
        "phoneNumber": number.isNotEmpty ? number : currentUser.value.phoneNumber,
        "profileImage": finalImageLink,
      });

      Get.snackbar("Success", "Profile updated successfully");

    } catch (ex) {
      print("Profile Update Error: $ex");
      Get.snackbar("Update Failed", "Something went wrong.");
    } finally {
      isLoading.value = false;
    }
  }

  // --- ImgBB UPLOAD CODE (Retained exactly as provided) ---
  Future<String> uploadFileToFirebase(String imagePath) async {
    if (imagePath.isEmpty) return "";
    
    final file = File(imagePath);
    try {
      final request = http.MultipartRequest(
          'POST', Uri.parse('https://api.imgbb.com/1/upload?key=2a946ed4d1c010a234bfa9dbf3f3789a'));
      request.files.add(await http.MultipartFile.fromPath('image', file.path));
      
      final response = await request.send();
      if (response.statusCode == 200) {
        final responseData = await response.stream.bytesToString();
        final decodedData = json.decode(responseData);
        final imageUrl = decodedData['data']['url'];
        return imageUrl;
      } else {
        return "";
      }
    } catch (ex) {
      print("Error uploading to ImgBB: $ex");
      return "";
    }
  }
}