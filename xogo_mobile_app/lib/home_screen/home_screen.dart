import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:xogo_mobile_app/account/subscribed_client_list.dart';
import 'package:xogo_mobile_app/home_screen/caretaker_tasks_list.dart';
import 'package:xogo_mobile_app/home_screen/gradient_background.dart';
import 'package:xogo_mobile_app/home_screen/home_screen_cards.dart';
import 'package:xogo_mobile_app/home_screen/home_screen_header.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({
    super.key,
    required this.onItemTapped,
    required this.showcaseKey,
    required this.connectDeviceShowcaseKey,
  });

  final Function(int) onItemTapped;
  final GlobalKey showcaseKey;
  final GlobalKey connectDeviceShowcaseKey;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          const GradientBackground(),
          Positioned(
            top: 40,
            left: 10,
            right: 10,
            child: HomeScreenHeader(
              showcaseKey: showcaseKey,
              onItemTapped: onItemTapped,
            ),
          ),
          Positioned(
            top: 70,
            left: 10,
            right: 10,
            bottom: 0,
            child: StreamBuilder<User?>(
              stream: FirebaseAuth.instance.authStateChanges(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasData) {
                  // User is logged in
                  return const CaretakerTasksList();
                } else {
                  // User is not logged in
                  return Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text(
                          'Login to view the tasks',
                          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton(
                          onPressed: () {
                            // Navigate to the login page or perform login action
                            onItemTapped(2); // Example navigation callback
                          },
                          child: const Text('Login'),
                        ),
                      ],
                    ),
                  );
                }
              },
            ),
          ),
        ],
      ),
    );
  }
}
