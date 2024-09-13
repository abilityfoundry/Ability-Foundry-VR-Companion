import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:xogo_mobile_app/account/sign_in_page_in_app.dart';
import 'package:xogo_mobile_app/main.dart';
import 'sign_in_page.dart';
import 'account_page.dart';

class AuthGateInApp extends StatelessWidget {
  const AuthGateInApp({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        // Check if the user is authenticated
        if (snapshot.connectionState == ConnectionState.waiting) {
          // While Firebase is initializing, show a loading spinner
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(),
            ),
          );
        }

        if (snapshot.hasData) {
          // If user is signed in, show the AccountPage
          return const AccountPage();
        }

        // If the user is not signed in, show the SignInPage
        return const SignInPageInApp();
      },
    );
  }
}
