import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lottie/lottie.dart';
import 'package:sampark/Controller/SplaceController.dart';

class SplacePage extends StatefulWidget {
  const SplacePage({super.key});

  @override
  State<SplacePage> createState() => _SplacePageState();
}

class _SplacePageState extends State<SplacePage> {
  @override
  void initState() {
    super.initState();
    // SplashController ko initialize kar rahe hain
    // Ye controller 2-3 seconds baad auto-navigate kar dega
    Get.put(SplaceController());
  }

  @override
  Widget build(BuildContext context) {
    // Brand Colors
    const Color logoBlue = Color(0xFF3D85C6);

    return Scaffold(
      // Background color theme se pick ho raha hai
      backgroundColor: Theme.of(context).colorScheme.surface, 
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // --- 🚀 LOTTIE ANIMATION ---
            // 'assets/animations/splash_anim.json' folder mein file honi chahiye
            Lottie.asset(
              'assets/animations/splash_anim.json',
              width: 200, // Thoda bada rakhte hain taaki clear dikhe
              height: 200,
              fit: BoxFit.contain,
              repeat: true, // Animation chalti rahegi jab tak navigate na ho
            ),
            
            const SizedBox(height: 20),
            
            // --- 📱 APP NAME ---
            const Text(
              "GupShup",
              style: TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.bold,
                color: logoBlue,
                letterSpacing: 1.5,
                fontFamily: "Poppins",
              ),
            ),
            
            const SizedBox(height: 10),
            
            // --- ✨ TAGLINE ---
            Text(
              "Karte Raho GupShup...",
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey.shade600,
                fontWeight: FontWeight.w400,
                fontStyle: FontStyle.italic,
              ),
            ),
          ],
        ),
      ),
    );
  }
}