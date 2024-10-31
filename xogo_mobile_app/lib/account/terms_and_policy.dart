import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:xogo_mobile_app/env/colors.dart';

class TermsAndPolicy extends StatelessWidget {
  const TermsAndPolicy({super.key});

  @override
  Widget build(BuildContext context) {
    return  Expanded(
      child: RichText(
        text: TextSpan(
          text: 'I understand and agree to the ',
          style: const TextStyle(
            fontSize: 14,
            color: Colors.black, // Ensure the default text color is black
          ),
          children: [
            TextSpan(
              text: 'terms and privacy policy',
              style: const TextStyle(
                fontSize: 14,
                color: xogoBlue, // Make the link part blue
                decoration: TextDecoration.underline, // Underline for a link style
              ),
              recognizer: TapGestureRecognizer(), // Add gesture recognizer (no function yet)
            ),
            const TextSpan(
              text: '.', // The period at the end of the sentence
              style: TextStyle(
                fontSize: 14,
                color: Colors.black, // Make sure it's consistent with the main text
              ),
            ),
          ],
        ),
      ),
    );
  }
}
