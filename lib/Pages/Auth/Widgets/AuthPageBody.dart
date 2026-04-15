import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sampark/Pages/Auth/Widgets/LoginForm.dart';
import 'package:sampark/Pages/Auth/Widgets/SignupForm.dart';

class AuthPageBody extends StatelessWidget {
  const AuthPageBody({super.key});

  @override
  Widget build(BuildContext context) {
    RxBool isLogin = true.obs;
    
    // Logo se matching colors
    const Color logoBlue = Color(0xFF3D85C6);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 30),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(30), // Zyada rounded = zyada modern
        color: Colors.white, // Pure white for a clean look
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 20,
            spreadRadius: 5,
            offset: const Offset(0, 10), // Niche ki taraf soft shadow
          ),
        ],
      ),
      child: Column( // Row hata kar Column kiya taaki content sahi dikhe
        mainAxisSize: MainAxisSize.min,
        children: [
          Obx(
            () => Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                // --- Login Tab ---
                InkWell(
                  splashColor: Colors.transparent,
                  highlightColor: Colors.transparent,
                  onTap: () => isLogin.value = true,
                  child: Column(
                    children: [
                      Text(
                        "Login",
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: isLogin.value ? FontWeight.bold : FontWeight.w500,
                          color: isLogin.value ? logoBlue : Colors.grey,
                        ),
                      ),
                      const SizedBox(height: 8),
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        width: isLogin.value ? 40 : 0,
                        height: 4,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(10),
                          gradient: const LinearGradient(
                            colors: [Color(0xFF68B984), logoBlue], // Logo Gradient
                          ),
                        ),
                      )
                    ],
                  ),
                ),

                // --- Signup Tab ---
                InkWell(
                  splashColor: Colors.transparent,
                  highlightColor: Colors.transparent,
                  onTap: () => isLogin.value = false,
                  child: Column(
                    children: [
                      Text(
                        "Signup",
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: !isLogin.value ? FontWeight.bold : FontWeight.w500,
                          color: !isLogin.value ? logoBlue : Colors.grey,
                        ),
                      ),
                      const SizedBox(height: 8),
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        width: !isLogin.value ? 40 : 0,
                        height: 4,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(10),
                          gradient: const LinearGradient(
                            colors: [Color(0xFF68B984), logoBlue],
                          ),
                        ),
                      )
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Obx(
            () => isLogin.value ? const LoginForm() : const SignupForm(),
          )
        ],
      ),
    );
  }
}