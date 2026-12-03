import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:xogo_mobile_app/theme/aa_auth.dart';
import 'package:xogo_mobile_app/theme/aa_widgets.dart';

class ForgotPasswordPage extends StatefulWidget {
  const ForgotPasswordPage({super.key});

  @override
  State<ForgotPasswordPage> createState() => _ForgotPasswordPageState();
}

class _ForgotPasswordPageState extends State<ForgotPasswordPage> {
  final _emailController = TextEditingController();
  final _auth = FirebaseAuth.instance;

  void _resetPassword() async {
    try {
      await _auth.sendPasswordResetEmail(email: _emailController.text.trim());
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Password reset email sent')),
      );
      Navigator.pop(context); // Go back to Sign In page
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: ${e.toString()}')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return AaAuthScaffold(
      title: 'Reset Password',
      children: [
        AaTextField(
          controller: _emailController,
          label: 'Email Address',
          hint: 'Enter Your Email',
          keyboardType: TextInputType.emailAddress,
        ),
        const SizedBox(height: 8),
        AaButton(label: 'RESET PASSWORD', onPressed: _resetPassword),
        const SizedBox(height: 16),
        AaTextLink(label: 'Back to Sign In', onPressed: () => Navigator.pop(context)),
      ],
    );
  }
}
