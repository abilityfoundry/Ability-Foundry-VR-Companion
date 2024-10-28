import 'package:flutter/material.dart';

class SignInBackground extends StatelessWidget {
  const SignInBackground({super.key});

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // Blue Gradient in the top-left corner
        Container(
          decoration: const BoxDecoration(
            gradient: RadialGradient(
              colors: [
                Color.fromARGB(255, 218, 235, 252), // Blue at the top-left
                Colors.white, // Transition to white
              ],
              center: Alignment.topLeft, // Start at the top-left
              radius: 1.2, // Spread size of the blue
              stops: [0.0, 1.0], // Fully transitions from blue to white
            ),
          ),
        ),
        // Orange Gradient in the top-right corner
        Container(
          decoration: const BoxDecoration(
            gradient: RadialGradient(
              colors: [
                Color.fromARGB(255, 252, 240, 223), // Orange at the top-right
                Color.fromARGB(0, 255, 255, 255), // Transition to white
              ],
              center: Alignment.topRight, // Start at the top-right
              radius: 1.2, // Spread size of the orange
              stops: [0.0, 1.0], // Fully transitions from orange to white
            ),
          ),
        ),
        // Positioned Xogo logo at the top-left
        Positioned(
          top: 80, // Adjust the distance from the top as needed
          left: 30, // Adjust the distance from the left as needed
          child: Image.asset(
            'assets/images/Xogo-Logo-New-Colors.png', // Ensure the correct path to the logo
            height: 40, // Adjust size of the logo as needed
          ),
        ),
      ],
    );
  }
}
