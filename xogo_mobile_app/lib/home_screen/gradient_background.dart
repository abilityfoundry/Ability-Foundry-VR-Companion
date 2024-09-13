import 'package:flutter/material.dart';

class GradientBackground extends StatelessWidget {
  const GradientBackground({super.key});

  @override
 Widget build(BuildContext context) {
    return 
       Container(
        decoration: const BoxDecoration(
          gradient: RadialGradient(
            colors: [
              Color.fromARGB(255, 252, 240, 223), // Orange at the top-right corner
              Color.fromARGB(255, 218, 235, 252), // White for the rest of the background
            ],
            center: Alignment.topRight, // Gradient starts from the top-right
            radius: 1.5, // Controls the spread of the orange color
            stops: [0.0, 0.5], // Orange color fades out towards white
          ),
        ),
      );
  }
}