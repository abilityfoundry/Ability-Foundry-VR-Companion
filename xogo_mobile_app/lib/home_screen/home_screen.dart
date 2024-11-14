import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:xogo_mobile_app/account/subscribed_client_list.dart';
import 'package:xogo_mobile_app/env/colors.dart';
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
          Column(
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 40, left: 10, right: 10),
                child: HomeScreenHeader(
                  showcaseKey: showcaseKey,
                  onItemTapped: onItemTapped,
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  child: StreamBuilder<User?>(
                    stream: FirebaseAuth.instance.authStateChanges(),
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const Center(child: CircularProgressIndicator());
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
                              Image.asset(
                                'assets/images/nothing-todo.png',
                                width: 200,
                              ),
                              const Text(
                                'Login to view the tasks',
                                style: TextStyle(
                                    fontSize: 18, fontWeight: FontWeight.bold),
                              ),
                              const SizedBox(height: 16),
                              ElevatedButton(
                                onPressed: () {
                                  onItemTapped(2);
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: xogoBlue,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(30),
                                  ),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 24,
                                    vertical: 12,
                                  ),
                                ),
                                child: const Text(
                                  "Login or Sign Up",
                                  style: TextStyle(
                                    fontSize: 16,
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      }
                    },
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
