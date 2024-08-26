import 'package:flutter/material.dart';
import 'package:xogo_mobile_app/home_screen/gradient_background.dart';
import 'package:xogo_mobile_app/home_screen/home_screen_cards.dart';
import 'package:xogo_mobile_app/home_screen/home_screen_header.dart';
import 'package:xogo_mobile_app/tcp_client_helper.dart';
import 'package:xogo_mobile_app/udp_socket_manager.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.tcpClient,
    required this.onItemTapped,
  });

  final TcpClientHelper tcpClient;
  final Function(int) onItemTapped;

  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();

    // Bind the sockets when the screen is initialized
    WidgetsBinding.instance.addPostFrameCallback((_) {
      UDPSocketManager().bindSockets(context);
    });
  }

  @override
  void dispose() {
    // Close the sockets when the screen is disposed
    UDPSocketManager().closeDiscoverySocket();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          const GradientBackground(), // The gradient background
          Positioned(
            top: 40, // Position at the top
            left: 10,
            right: 10,
            child: HomeScreenHeader(
              onItemTapped: widget.onItemTapped,
            ), // The custom header widget
          ),
          Positioned(
            top: 110, // Adjust the position for spacing
            left: 10,
            right: 10,
            bottom: 0, // Add bottom to make it fill the remaining space
            child: HomeScreenCards(
              tcpClient: widget.tcpClient,
              onItemTapped: widget.onItemTapped,
            ),
          ),
        ],
      ),
    );
  }
}
