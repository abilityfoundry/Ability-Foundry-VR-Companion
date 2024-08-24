import 'package:flutter/material.dart';
import 'package:xogo_mobile_app/home_screen/gradient_background.dart';
import 'package:xogo_mobile_app/home_screen/home_screen_cards.dart';
import 'package:xogo_mobile_app/home_screen/home_screen_header.dart';
import 'package:xogo_mobile_app/home_screen/profile_info_card.dart';
import 'package:xogo_mobile_app/tcp_client_helper.dart';
import 'package:xogo_mobile_app/top_app_bar.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.tcpClient,required this.onItemTapped});

  final TcpClientHelper tcpClient;
   final Function(int) onItemTapped;

 @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          const GradientBackground(), // The gradient background
          const Positioned(
            top: 40, // Position at the top
            left: 10,
            right: 10,
            child: HomeScreenHeader(), // The custom header widget
          ),
          Positioned(
            top: 120, // Position at the top
            left: 10,
            right: 10,
            child: HomeScreenCards(tcpClient: tcpClient,onItemTapped: onItemTapped,), // The custom header widget
          ),
          // Add more widgets here if needed
        ],
      ),
    );
  }
}