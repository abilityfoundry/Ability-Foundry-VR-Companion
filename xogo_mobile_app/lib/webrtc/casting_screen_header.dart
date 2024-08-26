import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:xogo_mobile_app/aac_screen/switch_profile_button.dart';
import 'package:xogo_mobile_app/game_data.dart';
import 'package:xogo_mobile_app/popup_icon_button.dart';
import 'package:xogo_mobile_app/tcp_client_helper.dart';
import 'package:xogo_mobile_app/webrtc/game_setting_button.dart';

class CastingScreenHeader extends StatelessWidget {
  const CastingScreenHeader({
    super.key,
    required this.tcpClient,
    required this.onItemTapped,
  });
  final TcpClientHelper tcpClient;
  final Function(int) onItemTapped;
  
  @override
  Widget build(BuildContext context) {
    final gameData = Provider.of<GameData>(context);
    return Container(
      color: Colors.transparent, // Background color
      child: Stack(
        clipBehavior: Clip.none, // Ensure the overflowed parts are visible
        children: [
          Column(
            children: [
              // Blue AppBar
              Container(
                height: 130,
                color: Colors.blue,
                child: Padding(
                  padding: const EdgeInsets.only(left: 16, right: 16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        "VR Preview",
                        style: TextStyle(
                          fontSize: 24,
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.menu, color: Colors.white),
                        onPressed: () =>
                            onItemTapped(3), // Add functionality if needed
                      ),
                    ],
                  ),
                ),
              ),
              Container(height: 145, color: const Color.fromARGB(0, 250, 24, 24)),
            ],
          ),
          // White Container overlapping the AppBar
          Positioned(
            top: 90, // Adjust this value to control overlap
            left: 8,
            right: 8,
            child: Material(
              color: Colors.transparent, // Ensure it's fully clickable
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.2),
                      spreadRadius: 2,
                      blurRadius: 5,
                      offset: Offset(0, 3),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        // Profile Info
                        Row(
                          children: [
                            const Stack(
                              clipBehavior: Clip.none,
                              children: [
                                CircleAvatar(
                                  radius: 30,
                                  backgroundColor: Colors.white,
                                  child: CircleAvatar(
                                    radius: 30,
                                    backgroundImage: AssetImage(
                                        'assets/images/profile.png'), // Replace with your profile image
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(width: 16),
                            // Name and Status
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  gameData.currentProfile,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 24,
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
                    const SizedBox(height: 16),
                    // Game Information Box
                    Material(
                      color: Colors.transparent, // Ensure full clickability
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: Colors.grey[300]!),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Playing a game for 30mins', // Replace with dynamic data if available
                                  style: TextStyle(
                                    fontSize: 16,
                                    color: Colors.grey[600],
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  gameData
                                      .currentPlaying, // Replace with dynamic data if available
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                            GameSettingButton(tcpClient: tcpClient),
                          ],
                        ),
                      ),
                    ),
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
