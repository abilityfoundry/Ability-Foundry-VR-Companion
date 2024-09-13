import 'package:flutter/material.dart';
import 'package:xogo_mobile_app/account/account_page.dart';
import 'package:xogo_mobile_app/account/forgot_password_page.dart';
import 'package:xogo_mobile_app/account/sign_in_page.dart';
import 'package:xogo_mobile_app/account/sign_up_page.dart';
import 'package:xogo_mobile_app/home_screen/home_screen.dart';
import 'package:xogo_mobile_app/main.dart';
import 'auth_gate.dart';

class AuthPage extends StatelessWidget {
 const AuthPage({super.key});
 @override
 Widget build(BuildContext context) {
   return MaterialApp(
     theme: ThemeData(
       primarySwatch: Colors.blue,
     ),
     home: const AuthGate(),
     routes: {
        '/sign-in': (context) => const SignInPage(),
        '/sign-up': (context) => const SignUpPage(),
        '/forgot-password': (context) => const ForgotPasswordPage(),
        '/account': (context) => const AccountPage(),
        '/home': (context) => const MainScreenContainer(), 
      },
   );
    
 }
}