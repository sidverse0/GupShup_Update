import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sampark/Controller/AuthController.dart';
import 'package:sampark/Pages/Auth/ForgotPassword.dart';
import 'package:sampark/Widget/PrimaryButton.dart';

class LoginForm extends StatelessWidget {
  const LoginForm({super.key});

  @override
  Widget build(BuildContext context) {
    TextEditingController email = TextEditingController();
    TextEditingController password = TextEditingController();
    AuthController authController = Get.put(AuthController());

    const Color logoGreen = Color(0xFF68B984);
    const Color logoBlue = Color(0xFF3D85C6);
    const Color darkText = Color(0xFF111B21);

    return Column(
      // 🔥 THE MAGIC FIX: Ye form ko shrink karke rigid bana dega (No slide/scroll)
      mainAxisSize: MainAxisSize.min,
      children: [
        const SizedBox(height: 10),
        
        // --- Email Field ---
        TextField(
          controller: email,
          keyboardType: TextInputType.emailAddress,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500, color: darkText),
          decoration: InputDecoration(
            hintText: "Email Address",
            labelText: "Email",
            labelStyle: TextStyle(color: logoBlue.withOpacity(0.8), fontWeight: FontWeight.w600),
            prefixIcon: const Icon(Icons.alternate_email_rounded, color: logoGreen),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(15)),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(15),
              borderSide: BorderSide(color: Colors.grey.shade300),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(15),
              borderSide: const BorderSide(color: logoBlue, width: 2),
            ),
            filled: true,
            fillColor: Colors.white,
            contentPadding: const EdgeInsets.symmetric(vertical: 18, horizontal: 15),
          ),
        ),
        
        const SizedBox(height: 15),
        
        // --- Password Field ---
        TextField(
          controller: password,
          obscureText: true,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500, color: darkText),
          decoration: InputDecoration(
            hintText: "Enter Password",
            labelText: "Password", 
            labelStyle: TextStyle(color: logoBlue.withOpacity(0.8), fontWeight: FontWeight.w600),
            prefixIcon: const Icon(Icons.lock_outline_rounded, color: logoGreen),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(15)),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(15),
              borderSide: BorderSide(color: Colors.grey.shade300),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(15),
              borderSide: const BorderSide(color: logoBlue, width: 2),
            ),
            filled: true,
            fillColor: Colors.white,
            contentPadding: const EdgeInsets.symmetric(vertical: 18, horizontal: 15),
          ),
        ),
        
        const SizedBox(height: 10),
        
        // --- Forgot Password ---
        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            InkWell(
              // 🔥 THE MASTER FIX: Use Bottom Sheet instead of Page Navigation
              onTap: () {
                Get.back(); // Close the Login Sheet first
                Get.bottomSheet(
                  Container(
                    padding: EdgeInsets.only(
                      left: 25, 
                      right: 25, 
                      top: 15,
                      // Handling keyboard overlap perfectly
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
                          const Text(
                            "Reset Password", 
                            style: TextStyle(
                              fontSize: 24, 
                              fontWeight: FontWeight.w900, 
                              color: Color(0xFF111B21),
                              letterSpacing: 0.5,
                            )
                          ),
                          const SizedBox(height: 15),
                          const ForgotPassword(), // Calling the refactored form!
                        ],
                      ),
                    ),
                  ),
                  isScrollControlled: true,
                  backgroundColor: Colors.transparent,
                  enterBottomSheetDuration: const Duration(milliseconds: 300),
                  exitBottomSheetDuration: const Duration(milliseconds: 200),
                );
              },
              borderRadius: BorderRadius.circular(5),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 5, horizontal: 5),
                child: Text(
                  "Forgot Password?",
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: logoBlue.withOpacity(0.9),
                  ),
                ),
              ),
            )
          ],
        ),
        
        const SizedBox(height: 25),
        
        // --- Login Button Section ---
        Obx(
          () => authController.isLoading.value
              ? const CircularProgressIndicator(color: logoBlue)
              : Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Expanded( 
                      child: PrimaryButton(
                        ontap: () {
                          authController.login(
                            email.text,
                            password.text,
                          );
                        },
                        btnName: "LOGIN",
                        icon: Icons.login_rounded,
                      ),
                    ),
                  ],
                ),
        ),
        const SizedBox(height: 10),
      ],
    );
  }
}