import 'package:flutter/material.dart';
import 'package:xogo_mobile_app/account/account_page.dart';
import 'package:xogo_mobile_app/account/auth_gate_in_app.dart';
import 'package:xogo_mobile_app/account/forgot_password_page.dart';
import 'package:xogo_mobile_app/account/sign_in_page.dart';
import 'package:xogo_mobile_app/account/sign_in_page_in_app.dart';
import 'package:xogo_mobile_app/account/sign_up_page.dart';
import 'package:xogo_mobile_app/home_screen/home_screen.dart';
import 'package:xogo_mobile_app/main.dart';
import 'auth_gate.dart';

class AuthPageInApp extends StatelessWidget {
 const AuthPageInApp({super.key});
 @override
 Widget build(BuildContext context) {
   return MaterialApp(
     theme: ThemeData(
       primarySwatch: Colors.blue,
     ),
     home: const AuthGateInApp(),
     routes: {
        '/sign-in': (context) => const SignInPageInApp(),
        '/sign-up': (context) => const SignUpPage(),
        '/forgot-password': (context) => const ForgotPasswordPage(),
        '/account': (context) => const AccountPage(),
        '/home': (context) => const AccountPage(),
      },
   );
    
 }
}