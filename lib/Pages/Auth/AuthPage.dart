import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sampark/Pages/Auth/Widgets/LoginForm.dart';
import 'package:sampark/Pages/Auth/Widgets/SignupForm.dart';
import 'package:sampark/Pages/Welcome/Widgets/WelcomeHeading.dart';
import 'package:package_info_plus/package_info_plus.dart'; // 🔥 IMPLANTED FOR DYNAMIC VERSION

class AuthPage extends StatelessWidget {
  const AuthPage({super.key});

  // 🔥 THE MASTER FIX: Native Android Bottom Sheet Logic
  void _showAuthSheet(BuildContext context, Widget formWidget, String title) {
    Get.bottomSheet(
      Container(
        padding: EdgeInsets.only(
          left: 25, 
          right: 25, 
          top: 15,
          bottom: MediaQuery.of(context).viewInsets.bottom + 20, 
        ),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(30), 
            topRight: Radius.circular(30)
          ),
        ),
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 50, 
                height: 5, 
                decoration: BoxDecoration(
                  color: Colors.grey.shade300, 
                  borderRadius: BorderRadius.circular(10)
                )
              ),
              const SizedBox(height: 25),
              Text(
                title, 
                style: const TextStyle(
                  fontSize: 24, 
                  fontWeight: FontWeight.w900, 
                  color: Color(0xFF111B21),
                  letterSpacing: 0.5,
                )
              ),
              formWidget,
            ],
          ),
        ),
      ),
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      enterBottomSheetDuration: const Duration(milliseconds: 300),
      exitBottomSheetDuration: const Duration(milliseconds: 200),
    );
  }

  @override
  Widget build(BuildContext context) {
    const Color logoGreen = Color(0xFF68B984);
    const Color logoBlue = Color(0xFF3D85C6);

    return Scaffold(
      backgroundColor: const Color(0xFFF7F8FA),
      resizeToAvoidBottomInset: false, 
      body: Stack(
        children: [
          // ==========================================
          // 🎨 BACKGROUND WATERMARK
          // ==========================================
          Positioned(
            top: MediaQuery.of(context).size.height * 0.2,
            right: -50,
            child: Opacity(
              opacity: 0.05, 
              child: Image.asset(
                "assets/logo.png", 
                width: 300,
                color: Colors.black,
              ),
            ),
          ),

          // ==========================================
          // 🚀 MAIN CONTENT
          // ==========================================
          SafeArea(
            child: SingleChildScrollView( 
              physics: const NeverScrollableScrollPhysics(),
              child: SizedBox(
                height: MediaQuery.of(context).size.height - MediaQuery.of(context).padding.top,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Spacer(flex: 2),
                    
                    // 1. PINNED LOGO
                    const Center(child: WelcomeHeading()),
                    
                    const Spacer(flex: 3),
                    
                    // 2. OWNER CREDIT & VERSION (Animated Smoothly)
                    TweenAnimationBuilder(
                      tween: Tween<double>(begin: 0, end: 1),
                      duration: const Duration(milliseconds: 800),
                      builder: (context, value, child) {
                        return Opacity(
                          opacity: value,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 35),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  "#GupShup",
                                  style: TextStyle(
                                    fontSize: 40,
                                    fontWeight: FontWeight.w900,
                                    fontStyle: FontStyle.italic,
                                    color: Colors.grey.shade300,
                                    letterSpacing: -1.0,
                                  ),
                                ),
                                const SizedBox(height: 10),
                                Row(
                                  children: [
                                    const Text("🇮🇳", style: TextStyle(fontSize: 16)),
                                    const SizedBox(width: 8),
                                    Text("Made for India", style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: Colors.grey.shade600)),
                                  ],
                                ),
                                const SizedBox(height: 5),
                                Row(
                                  children: [
                                    const Text("❤️", style: TextStyle(fontSize: 16)),
                                    const SizedBox(width: 8),
                                    Text("Crafted by Sid", style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: Colors.grey.shade600)),
                                  ],
                                ),
                                
                                // ==========================================
                                // 🔥 THE NEW DYNAMIC VERSION DISPLAY
                                // ==========================================
                                const SizedBox(height: 8),
                                FutureBuilder<PackageInfo>(
                                  future: PackageInfo.fromPlatform(),
                                  builder: (context, snapshot) {
                                    String version = snapshot.hasData ? snapshot.data!.version : "Loading...";
                                    return Row(
                                      children: [
                                        Icon(Icons.verified_rounded, size: 15, color: logoBlue.withOpacity(0.7)),
                                        const SizedBox(width: 8),
                                        Text(
                                          "v$version Stable Build", 
                                          style: TextStyle(
                                            fontSize: 12, 
                                            fontWeight: FontWeight.w800, 
                                            color: Colors.grey.shade500,
                                            letterSpacing: 0.5,
                                          )
                                        ),
                                      ],
                                    );
                                  },
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),

                    const SizedBox(height: 40),
                    
                    // 3. BOTTOM BUTTONS
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 30),
                      child: Column(
                        children: [
                          // LOGIN BUTTON
                          InkWell(
                            onTap: () => _showAuthSheet(context, const LoginForm(), "Welcome Back!"),
                            borderRadius: BorderRadius.circular(50),
                            child: Container(
                              width: double.infinity,
                              padding: const EdgeInsets.symmetric(vertical: 18),
                              decoration: BoxDecoration(
                                color: logoBlue,
                                borderRadius: BorderRadius.circular(50),
                                boxShadow: [
                                  BoxShadow(
                                    color: logoBlue.withOpacity(0.3),
                                    blurRadius: 15,
                                    offset: const Offset(0, 8),
                                  )
                                ]
                              ),
                              child: const Center(
                                child: Text(
                                  "LOGIN", 
                                  style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold, letterSpacing: 1.5)
                                )
                              ),
                            ),
                          ),
                          
                          const SizedBox(height: 20),
                          
                          // SIGNUP BUTTON
                          InkWell(
                            onTap: () => _showAuthSheet(context, const SignupForm(), "Create Account"),
                            borderRadius: BorderRadius.circular(50),
                            child: Container(
                              width: double.infinity,
                              padding: const EdgeInsets.symmetric(vertical: 18),
                              decoration: BoxDecoration(
                                color: Colors.transparent,
                                borderRadius: BorderRadius.circular(50),
                                border: Border.all(color: logoGreen, width: 2),
                              ),
                              child: const Center(
                                child: Text(
                                  "SIGNUP", 
                                  style: TextStyle(color: logoGreen, fontSize: 16, fontWeight: FontWeight.bold, letterSpacing: 1.5)
                                )
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 50),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}