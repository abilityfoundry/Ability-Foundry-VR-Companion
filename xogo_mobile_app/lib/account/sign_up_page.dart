import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:xogo_mobile_app/account/sign_in_background.dart';
import 'package:xogo_mobile_app/account/terms_and_policy.dart';
import 'package:xogo_mobile_app/env/colors.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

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

  // Common decoration for all text fields
  InputDecoration _buildInputDecoration({
    required String labelText,
    required String hintText,
  }) {
    return InputDecoration(
      labelText: labelText,
      labelStyle: const TextStyle(
        fontSize: 16,
        color: Colors.black87,
        fontWeight: FontWeight.w600,
      ),
      hintText: hintText,
      hintStyle: const TextStyle(
        color: Colors.grey,
        fontSize: 16,
      ),
      border: const OutlineInputBorder(
        borderSide: BorderSide(color: Colors.grey, width: 1),
      ),
      enabledBorder: const OutlineInputBorder(
        borderSide: BorderSide(color: Colors.grey, width: 1),
      ),
      focusedBorder: const OutlineInputBorder(
        borderSide: BorderSide(color: xogoBlue, width: 2),
      ),
      contentPadding: const EdgeInsets.all(20),
    );
  }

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
      // Check if the email is already registered as a client account
      final clientAccountSnapshot = await FirebaseFirestore.instance
          .collection('client_accounts')
          .where('email', isEqualTo: email)
          .get();

      if (clientAccountSnapshot.docs.isNotEmpty) {
        // Email is already registered as a client account
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('This email is already registered as a client account.'),
          ),
        );
        return;
      }

      // Proceed with sign-up
      UserCredential userCredential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: _passwordController.text.trim(),
      );

      // Get the user
      final user = userCredential.user;
      if (user != null) {
        // Create a document under 'caretaker_accounts' with UID as the document ID
        await FirebaseFirestore.instance
            .collection('caretaker_accounts')
            .doc(user.uid)
            .set({
          'nickname': _nicknameController.text.trim(),
          'email': email,
          // You can add more fields if needed
        });

        // Optionally, update the user's display name with the nickname
        await user.updateDisplayName(_nicknameController.text.trim());

        // Navigate to the home page or wherever appropriate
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
    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          const SignInBackground(),
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const SizedBox(height: 100),
                    const Text(
                      'Create Your Account',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.black,
                      ),
                      textAlign: TextAlign.left,
                    ),
                    const SizedBox(height: 20),
                    // Nickname TextField
                    TextField(
                      controller: _nicknameController,
                      decoration: _buildInputDecoration(
                        labelText: 'Nickname',
                        hintText: 'Enter Your Nickname',
                      ),
                      keyboardType: TextInputType.name,
                    ),
                    const SizedBox(height: 20),
                    // Email Address TextField
                    TextField(
                      controller: _emailController,
                      decoration: _buildInputDecoration(
                        labelText: 'Email Address',
                        hintText: 'Enter Your Email',
                      ),
                      keyboardType: TextInputType.emailAddress,
                    ),
                    const SizedBox(height: 20),
                    // Password TextField
                    TextField(
                      controller: _passwordController,
                      obscureText: true,
                      decoration: _buildInputDecoration(
                        labelText: 'Password',
                        hintText: 'Enter Your Password',
                      ),
                    ),
                    const SizedBox(height: 20),
                    // Confirm Password TextField
                    TextField(
                      controller: _confirmPasswordController,
                      obscureText: true,
                      decoration: _buildInputDecoration(
                        labelText: 'Confirm Password',
                        hintText: 'Re-enter Your Password',
                      ),
                    ),
                    const SizedBox(height: 20),
                    // Terms and Policy Checkbox
                    Row(
                      children: [
                        Checkbox(
                          value: _agreeToTerms,
                          onChanged: (value) {
                            setState(() {
                              _agreeToTerms = value!;
                            });
                          },
                        ),
                        const TermsAndPolicy()
                      ],
                    ),
                    const SizedBox(height: 20),
                    // Sign Up Button
                    ElevatedButton(
                      onPressed: _signUp,
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(40),
                        ),
                        backgroundColor: xogoBlue,
                        foregroundColor: Colors.white,
                      ),
                      child: const Text(
                        'SIGN UP',
                        style: TextStyle(fontSize: 18),
                      ),
                    ),
                    const SizedBox(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text("Already have an account? "),
                        TextButton(
                          onPressed: () {
                            Navigator.pop(context); // Navigate back to sign in
                          },
                          child: const Text(
                            'SIGN IN',
                            style: TextStyle(color: xogoBlue),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
