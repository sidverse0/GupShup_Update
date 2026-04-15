import 'package:flutter/material.dart';

class PrimaryButton extends StatelessWidget {
  final String btnName;
  final IconData icon;
  final VoidCallback ontap;
  const PrimaryButton({
    super.key,
    required this.btnName,
    required this.icon,
    required this.ontap,
  });

  @override
  Widget build(BuildContext context) {
    // Logo colors for the gradient
    const Color logoGreen = Color(0xFF68B984);
    const Color logoBlue = Color(0xFF3D85C6);

    return InkWell(
      splashColor: Colors.transparent,
      highlightColor: Colors.transparent,
      onTap: ontap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 15),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(15),
          // --- Yeh raha magic: Gradient ---
          gradient: const LinearGradient(
            colors: [logoGreen, logoBlue],
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
          ),
          // --- Button Shadow (Premium Look) ---
          boxShadow: [
            BoxShadow(
              color: logoBlue.withOpacity(0.3),
              blurRadius: 12,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              color: Colors.white, // Icon white hi accha lagega gradient par
              size: 20,
            ),
            const SizedBox(width: 10),
            Text(
              btnName,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.white, // Text color white for contrast
                letterSpacing: 1.2,
              ),
            ),
          ],
        ),
      ),
    );
  }
}