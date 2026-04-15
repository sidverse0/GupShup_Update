import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:slide_to_act/slide_to_act.dart';
import '../../../Config/Strings.dart';

class WelcomeFooterbutton extends StatelessWidget {
  const WelcomeFooterbutton({super.key});

  @override
  Widget build(BuildContext context) {
    return SlideAction(
      onSubmit: () {
        // 🔥 Ye line user ko Welcome page se Login page par bhej degi
        Get.offAllNamed("/authPage");
        return null; // onSubmit ko null ya future chahiye hota hai
      },
      sliderButtonIcon: Container(
        width: 25,
        height: 25,
        alignment: Alignment.center,
        child: Icon(
          Icons.arrow_forward_ios, // 🔥 SVG hata kar clean Icon laga diya
          color: Theme.of(context).colorScheme.onPrimary,
          size: 18,
        ),
      ),
      text: WelcomePageString.slideToStart,
      textStyle: Theme.of(context).textTheme.labelLarge?.copyWith(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
      submittedIcon: Icon(
        Icons.check_circle, // 🔥 Connection success icon
        color: Theme.of(context).colorScheme.onPrimary,
      ),
      innerColor: Theme.of(context).colorScheme.primary,
      outerColor: Theme.of(context).colorScheme.primaryContainer,
      elevation: 0, // Clean look ke liye
    );
  }
}