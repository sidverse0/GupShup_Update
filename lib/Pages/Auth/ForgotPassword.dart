import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lottie/lottie.dart';
import 'package:sampark/Controller/AuthController.dart';
import 'package:sampark/Widget/PrimaryButton.dart';

class ForgotPassword extends StatelessWidget {
  const ForgotPassword({super.key});

  @override
  Widget build(BuildContext context) {
    TextEditingController email = TextEditingController();
    AuthController authController = Get.put(AuthController());

    const Color logoGreen = Color(0xFF68B984);
    const Color logoBlue = Color(0xFF3D85C6);
    const Color darkText = Color(0xFF111B21);

    void _showSuccessDialog() {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Lottie.network(
                'https://assets9.lottiefiles.com/packages/lf20_pqnfmone.json', 
                width: 120,
                height: 120,
                repeat: false,
              ),
              const Text(
                "Link Sent!",
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: logoGreen),
              ),
              const SizedBox(height: 10),
              const Text(
                "Please check your email inbox or spam folder to reset your password.",
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey, fontSize: 13, height: 1.4),
              ),
              const SizedBox(height: 15),
            ],
          ),
        ),
      );
      
      Future.delayed(const Duration(milliseconds: 5000), () {
        Get.back(); // Close Dialog
        Get.back(); // Close Bottom Sheet, return to AuthPage
      });
    }

    return Column(
      // 🔥 MAGIC FIX: Shrinks to fit the bottom sheet perfectly
      mainAxisSize: MainAxisSize.min,
      children: [
        const SizedBox(height: 10),
        
        Text(
          "Enter your registered email address and we will send you a secure link to reset your password.",
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 14, 
            color: Colors.grey.shade600,
            fontWeight: FontWeight.w500,
            height: 1.4,
          ),
        ),
        
        const SizedBox(height: 25),
        
        // --- Email Field (Exactly like Login Form) ---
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
        
        const SizedBox(height: 30),
        
        // --- Reset Button Section ---
        Obx(
          () => authController.isLoading.value
              ? const CircularProgressIndicator(color: logoBlue)
              : Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Expanded( 
                      child: PrimaryButton(
                        ontap: () async {
                          if (email.text.trim().isNotEmpty) {
                            bool success = await authController.resetPassword(email.text.trim());
                            if (success) {
                              _showSuccessDialog();
                            }
                          } else {
                            Get.snackbar(
                              "Required", 
                              "Please enter your email address first.", 
                              snackPosition: SnackPosition.TOP,
                              backgroundColor: Colors.black87, 
                              colorText: Colors.white,
                            );
                          }
                        },
                        btnName: "SEND RESET LINK",
                        icon: Icons.mark_email_read_outlined,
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