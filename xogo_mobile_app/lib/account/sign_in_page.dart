import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:xogo_mobile_app/theme/aa_auth.dart';
import 'package:xogo_mobile_app/theme/aa_widgets.dart';
import 'package:xogo_mobile_app/theme/app_theme.dart';

class SignInPage extends StatefulWidget {
  const SignInPage({super.key, this.showGuest = true});

  /// The Account tab shows the same page without the guest button.
  final bool showGuest;

  @override
  State<SignInPage> createState() => _SignInPageState();
}

class _SignInPageState extends State<SignInPage> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _auth = FirebaseAuth.instance;

  bool _isPasswordHidden = true; // State to track password visibility

  // Method to toggle password visibility
  void _togglePasswordVisibility() {
    setState(() {
      _isPasswordHidden = !_isPasswordHidden;
    });
  }

  void _signIn() async {
    try {
      await _auth.signInWithEmailAndPassword(
        email: _emailController.text.trim(),
        password: _passwordController.text.trim(),
      );
      Navigator.pushReplacementNamed(context, '/home');
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to sign in: ${e.toString()}')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return AaAuthScaffold(
      title: 'Sign in',
      children: [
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
          obscureText: _isPasswordHidden,
          suffix: CupertinoButton(
            padding: EdgeInsets.zero,
            onPressed: _togglePasswordVisibility,
            child: Icon(
              _isPasswordHidden ? CupertinoIcons.eye_slash : CupertinoIcons.eye,
              color: AaColors.secondaryLabel.resolveFrom(context),
            ),
          ),
        ),
        Align(
          alignment: Alignment.centerLeft,
          child: AaTextLink(
            label: 'Forgotten your password?',
            onPressed: () => Navigator.pushNamed(context, '/forgot-password'),
          ),
        ),
        const SizedBox(height: 16),
        AaButton(label: 'SIGN IN', onPressed: _signIn),
        if (widget.showGuest) ...[
          const SizedBox(height: 12),
          AaButton(
            label: 'CONTINUE AS GUEST',
            filled: false,
            onPressed: () => Navigator.pushNamed(context, '/home'),
          ),
        ],
        const SizedBox(height: 16),
        AaTextLink(
          lead: "Don’t have an account? ",
          label: 'SIGN UP',
          onPressed: () => Navigator.pushNamed(context, '/sign-up'),
        ),
      ],
    );
  }
}
