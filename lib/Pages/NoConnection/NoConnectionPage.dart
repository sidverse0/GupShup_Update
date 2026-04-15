import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lottie/lottie.dart';
import 'package:sampark/Widget/PrimaryButton.dart';

class NoConnectionPage extends StatelessWidget {
  const NoConnectionPage({super.key});

  @override
  Widget build(BuildContext context) {
    const Color logoGreen = Color(0xFF68B984);
    
    return PopScope(
      canPop: false, // 🔥 SECURITY: User back button daba kar app me nahi jaa sakta
      child: Scaffold(
        backgroundColor: const Color(0xFFF9F5F0), // GupShup Premium Background
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 30),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Spacer(flex: 2),
                
                // 🔥 Premium Lottie Animation (No Connection)
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 20,
                        offset: const Offset(0, 10),
                      )
                    ]
                  ),
                  child: Lottie.network(
                    'https://assets9.lottiefiles.com/private_files/lf30_cgfdhxgx.json', // Network error animation
                    width: 150,
                    height: 150,
                    errorBuilder: (context, error, stackTrace) => const Icon(Icons.wifi_off_rounded, size: 100, color: Colors.redAccent),
                  ),
                ),
                
                const SizedBox(height: 40),
                
                const Text(
                  "Ooops!",
                  style: TextStyle(
                    fontSize: 32, 
                    fontWeight: FontWeight.w900, 
                    color: Color(0xFF111B21),
                    letterSpacing: 1.0,
                  ),
                ),
                
                const SizedBox(height: 15),
                
                const Text(
                  "No internet connection found.\nCheck your connection and try again.",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 15, 
                    color: Colors.grey,
                    fontWeight: FontWeight.w500,
                    height: 1.5,
                  ),
                ),
                
                const Spacer(flex: 2),
                
                // Manual Retry Button
                PrimaryButton(
                  btnName: "TRY AGAIN",
                  icon: Icons.refresh_rounded,
                  ontap: () {
                    // Logic is handled globally, but giving user a button feels interactive
                    Get.snackbar(
                      "Checking...", 
                      "Looking for internet connection", 
                      snackPosition: SnackPosition.BOTTOM,
                      backgroundColor: Colors.black87,
                      colorText: Colors.white,
                      duration: const Duration(seconds: 2),
                    );
                  },
                ),
                
                const SizedBox(height: 40),
              ],
            ),
          ),
        ),
      ),
    );
  }
}