import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../Config/Images.dart';
import '../../../Config/Strings.dart';

class WelcomeBody extends StatelessWidget {
  const WelcomeBody({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const SizedBox(height: 20), // Thoda top se space
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center, // Center alignment vertical bhi
          children: [
            // Boy Image - Size control kiya
            Expanded(
              child: Image.asset(
                AssetsImage.boyPic,
                height: 180, // Height fix kar di taaki overflow na ho
                fit: BoxFit.contain,
              ),
            ),
            
            // Connect SVG - Isko chota rakha beech mein
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              child: SvgPicture.asset(
                AssetsImage.connetSVG,
                width: 40,
              ),
            ),
            
            // Girl Image - Size control kiya
            Expanded(
              child: Image.asset(
                AssetsImage.girlPic,
                height: 180, // Same height for symmetry
                fit: BoxFit.contain,
              ),
            ),
          ],
        ),
        const SizedBox(height: 50), // Image aur Text ke beech gap
        Text(
          WelcomePageString.nowYourAre,
          style: Theme.of(context).textTheme.headlineMedium,
        ),
        Text(
          WelcomePageString.connected,
          style: Theme.of(context).textTheme.headlineLarge?.copyWith(
            color: Theme.of(context).colorScheme.primary, // GupShup Blue color
          ),
        ),
        const SizedBox(height: 20),
        Padding(
          padding: const EdgeInsets.all(10.0),
          child: Text(
            WelcomePageString.discription,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.labelLarge,
          ),
        )
      ],
    );
  }
}