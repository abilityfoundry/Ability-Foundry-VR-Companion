import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:xogo_mobile_app/home_screen/gradient_background.dart';
import 'package:xogo_mobile_app/home_screen/home_screen_cards.dart';
import 'package:xogo_mobile_app/home_screen/home_screen_header.dart';
import 'package:xogo_mobile_app/tcp_client_helper.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({
    super.key,
    required this.onItemTapped,
  });

  final Function(int) onItemTapped;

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
              onItemTapped: onItemTapped,
            ),
          ),
          Positioned(
            top: 110,
            left: 10,
            right: 10,
            bottom: 0,
            child: HomeScreenCards(
              onItemTapped: onItemTapped, 
            ),
          ),
        ],
      ),
    );
  }
}
