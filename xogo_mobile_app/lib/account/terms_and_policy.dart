import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:xogo_mobile_app/theme/app_theme.dart';

class TermsAndPolicy extends StatelessWidget {
  const TermsAndPolicy({super.key});

  @override
  Widget build(BuildContext context) {
    final Color text = AaColors.label.resolveFrom(context);
    final Color link = AaColors.accent.resolveFrom(context);
    return Expanded(
      child: RichText(
        text: TextSpan(
          text: 'I understand and agree to the ',
          style: TextStyle(fontSize: 14, color: text),
          children: [
            TextSpan(
              text: 'terms and privacy policy',
              style: TextStyle(
                fontSize: 14,
                color: link,
                decoration: TextDecoration.underline,
              ),
              recognizer: TapGestureRecognizer(), // Add gesture recognizer (no function yet)
            ),
            TextSpan(text: '.', style: TextStyle(fontSize: 14, color: text)),
          ],
        ),
      ),
    );
  }
}
