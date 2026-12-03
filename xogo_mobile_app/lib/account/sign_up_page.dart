import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:xogo_mobile_app/account/terms_and_policy.dart';
import 'package:xogo_mobile_app/theme/aa_auth.dart';
import 'package:xogo_mobile_app/theme/aa_widgets.dart';
import 'package:xogo_mobile_app/theme/app_theme.dart';

class SignUpPage extends StatefulWidget {
  const SignUpPage({super.key});

  @override
  State<SignUpPage> createState() => _SignUpPageState();
}

class _SignUpPageState extends State<SignUpPage> {
  final _nicknameController = TextEditingController(); // Changed from _nameController
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final _auth = FirebaseAuth.instance;

  bool _agreeToTerms = false; // State to track checkbox

  void _signUp() async {
    if (_passwordController.text != _confirmPasswordController.text) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Passwords do not match')),
      );
      return;
    }

    if (!_agreeToTerms) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('You must agree to the terms and policy')),
      );
      return;
    }

    final email = _emailController.text.trim();

    try {
      UserCredential userCredential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: _passwordController.text.trim(),
      );

      // Get the user
      final user = userCredential.user;
      if (user != null) {
        await user.updateDisplayName(_nicknameController.text.trim());

        // The API only creates the account once the email is verified.
        await user.sendEmailVerification();

        // AccountGate takes over from here and finishes sign-up.
        Navigator.pushReplacementNamed(context, '/home');
      } else {
        // Handle the case where user is null
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to sign up. Please try again.')),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to sign up: ${e.toString()}')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return AaAuthScaffold(
      title: 'Create Your Account',
      children: [
        AaTextField(controller: _nicknameController, label: 'Nickname', hint: 'Enter Your Nickname'),
        AaTextField(
          controller: _emailController,
          label: 'Email Address',
          hint: 'Enter Your Email',
          keyboardType: TextInputType.emailAddress,
        ),
        AaTextField(
          controller: _passwordController,
          label: 'Password',
          hint: 'Enter Your Password',
          obscureText: true,
        ),
        AaTextField(
          controller: _confirmPasswordController,
          label: 'Confirm Password',
          hint: 'Re-enter Your Password',
          obscureText: true,
        ),
        Row(
          children: [
            CupertinoCheckbox(
              value: _agreeToTerms,
              activeColor: AaColors.accent.resolveFrom(context),
              onChanged: (value) {
                setState(() {
                  _agreeToTerms = value ?? false;
                });
              },
            ),
            const TermsAndPolicy(),
          ],
        ),
        const SizedBox(height: 16),
        AaButton(label: 'SIGN UP', onPressed: _signUp),
        const SizedBox(height: 16),
        AaTextLink(
          lead: "Already have an account? ",
          label: 'SIGN IN',
          onPressed: () => Navigator.pop(context),
        ),
      ],
    );
  }
}
