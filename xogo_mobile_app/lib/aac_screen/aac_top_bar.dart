import 'package:flutter/material.dart';
import 'package:xogo_mobile_app/aac_screen/switch_profile_button.dart';
import 'package:xogo_mobile_app/tcp_client_helper.dart';

class AACTopBar extends StatelessWidget {
  const AACTopBar({super.key, required this.tcpClient});
  final TcpClientHelper tcpClient;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 40.0), // Add padding at the bottom
      child: Stack(
        clipBehavior: Clip.none, // Ensure the overflowed parts are visible
        children: [
          // Blue AppBar
          Container(
            height: 150,
            color: Colors.blue,
            child: const Padding(
              padding: EdgeInsets.only(left: 16, right: 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "Today's Task",
                    style: TextStyle(
                      fontSize: 24,
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Icon(Icons.menu, color: Colors.white),
                ],
              ),
            ),
          ),
          // White Card overlapping the AppBar
          Positioned(
            top: 100, // Adjust to overlap with the blue container
            left: 16,
            right: 16,
            child: Card(
              color: Colors.white,
              surfaceTintColor: Colors.white,
              elevation: 4,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        // Default Icon for Profile Picture
                        CircleAvatar(
                          radius: 24,
                          backgroundColor: Colors.grey[300],
                          child: Icon(
                            Icons.person,
                            color: Colors.white,
                          ),
                        ),
                        SizedBox(width: 16),
                        // Name and Status
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              tcpClient.gameData.currentProfile,
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 18,
                              ),
                            ),
                            Text(
                              'is editing food',
                              style: TextStyle(
                                fontSize: 16,
                                color: Colors.grey[600],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    // Switch Button
                    SwitchProfileButton(tcpClient: tcpClient),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
