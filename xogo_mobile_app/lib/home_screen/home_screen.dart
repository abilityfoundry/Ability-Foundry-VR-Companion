import 'package:flutter/material.dart';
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
            top: 110,
            left: 10,
            right: 10,
            bottom: 0,
            child: HomeScreenCards(
              onItemTapped: onItemTapped,
              connectDeviceShowcaseKey: connectDeviceShowcaseKey,
            ),
          ),
        ],
      ),
    );
  }
}
