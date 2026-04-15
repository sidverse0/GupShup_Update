import 'package:flutter/material.dart';
import '../../../Config/Strings.dart';

class WelcomeHeading extends StatelessWidget {
  const WelcomeHeading({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // 🔥 Logo ka size 100 se 70 kar diya
            Image.asset(
              "assets/logo.png",
              width: 70, 
            ),
          ],
        ),
        const SizedBox(height: 15), // 🔥 Beech ka gap thoda adjust kiya
        Text(
          AppString.appName,
          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
            fontWeight: FontWeight.w800, // Thoda extra bold kiya
            letterSpacing: 1.5, // 🔥 Premium brand feel ke liye spacing
            color: Theme.of(context).colorScheme.primary, // App ke theme color mein
          ),
        ),
      ],
    );
  }
}