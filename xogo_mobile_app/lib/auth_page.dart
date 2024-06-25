import 'package:flutter/material.dart';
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
   );
 }
}