import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sampark/Controller/AuthController.dart';
import 'package:sampark/Widget/PrimaryButton.dart';

class SignupForm extends StatelessWidget {
  const SignupForm({super.key});

  @override
  Widget build(BuildContext context) {
    AuthController authController = Get.put(AuthController());
    TextEditingController name = TextEditingController();
    TextEditingController email = TextEditingController();
    TextEditingController password = TextEditingController();

    const Color logoGreen = Color(0xFF68B984);
    const Color logoBlue = Color(0xFF3D85C6);
    const Color darkText = Color(0xFF111B21);

    return Column(
      // 🔥 THE MAGIC FIX: Shrinks the column to exact size, preventing unnecessary scrolls
      mainAxisSize: MainAxisSize.min,
      children: [
        const SizedBox(height: 10),
        
        // --- Full Name Field ---
        TextField(
          controller: name,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500, color: darkText),
          decoration: InputDecoration(
            hintText: "Full Name",
            labelText: "Name",
            labelStyle: TextStyle(color: logoBlue.withOpacity(0.8), fontWeight: FontWeight.w600),
            prefixIcon: const Icon(Icons.person_outline_rounded, color: logoGreen),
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
            hintText: "Create Password",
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
        
        const SizedBox(height: 25),
        
        // --- Signup Button Section ---
        Obx(
          () => authController.isLoading.value
              ? const CircularProgressIndicator(color: logoBlue)
              : Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Expanded(
                      child: PrimaryButton(
                        ontap: () {
                          authController.createUser(
                            email.text,
                            password.text,
                            name.text,
                          );
                        },
                        btnName: "SIGNUP",
                        icon: Icons.how_to_reg_rounded,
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