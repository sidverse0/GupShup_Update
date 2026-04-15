import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

import '../Controller/ChatController.dart';
import '../Controller/ImagePicker.dart';

Future<dynamic> ImagePickerBottomSheet(
  BuildContext context, 
  RxString imagePath,
  ImagePickerController imagePickerController
) {
  // 🔥 HELPER: Premium Attachment Button Design
  Widget buildAttachmentIcon(IconData icon, String label, List<Color> gradientColors, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            height: 60,
            width: 60,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                colors: gradientColors,
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              boxShadow: [
                BoxShadow(
                  color: gradientColors.last.withOpacity(0.3),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                )
              ]
            ),
            child: Icon(icon, color: Colors.white, size: 28),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: TextStyle(
              color: Colors.grey.shade700,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          )
        ],
      ),
    );
  }

  return Get.bottomSheet(
    Container(
      padding: const EdgeInsets.only(top: 10, bottom: 40, left: 20, right: 20),
      decoration: const BoxDecoration(
        color: Colors.white, 
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(25),
          topRight: Radius.circular(25),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // 🔥 UI: Small drag handle at the top
          Container(
            height: 5,
            width: 40,
            decoration: BoxDecoration(
              color: Colors.grey.shade300,
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          const SizedBox(height: 30),
          
          // 🔥 ICONS ROW
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              // 1. Camera Button (Pink/Red Gradient)
              buildAttachmentIcon(
                Icons.camera_alt_rounded,
                "Camera",
                [Colors.pinkAccent, Colors.redAccent],
                () async {
                  Get.back(); // 🔥 FIX: Close BottomSheet BEFORE picking image
                  String path = await imagePickerController.pickImage(ImageSource.camera);
                  if (path.isNotEmpty) {
                    imagePath.value = path; 
                  }
                }
              ),
              
              // 2. Gallery Button (Purple Gradient)
              buildAttachmentIcon(
                Icons.image_rounded,
                "Gallery",
                [Colors.purpleAccent, Colors.deepPurpleAccent],
                () async {
                  Get.back(); 
                  String path = await imagePickerController.pickImage(ImageSource.gallery);
                  if (path.isNotEmpty) {
                    imagePath.value = path; 
                  }
                }
              ),
              
              // 3. Video Button (Orange Gradient) - 🔥 NOW ACTIVATED
              buildAttachmentIcon(
                Icons.videocam_rounded,
                "Video",
                [Colors.orangeAccent, Colors.deepOrangeAccent],
                () async {
                  Get.back();
                  // 🔥 SENIOR DEV: Call the new pickVideo function!
                  String path = await imagePickerController.pickVideo(ImageSource.gallery);
                  if (path.isNotEmpty) {
                     // For now, we pass it to the same observable.
                     // The preview page will handle it!
                    imagePath.value = path; 
                  }
                }
              ),
            ],
          ),
        ],
      ),
    ),
    isScrollControlled: true, 
  );
}