import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:xogo_mobile_app/aac_screen/switch_profile_button.dart';
import 'package:xogo_mobile_app/game_data.dart';
import 'package:xogo_mobile_app/tcp_client_helper.dart';

class AACTopBar extends StatelessWidget {
  const AACTopBar({super.key, required this.onItemTapped,});
final Function(int) onItemTapped;
  @override
  Widget build(BuildContext context) {
    final gameData = Provider.of<GameData>(context);
    final tcpClient = Provider.of<TcpClientHelper>(context, listen: false);
    return Container(
      color:  Colors.transparent, // Background color
      child: Stack(
        clipBehavior: Clip.none, // Ensure the overflowed parts are visible
        children: [
          Column(
            children: [
              // Blue AppBar
              Container(
                height: 130,
                color: Colors.blue,
                child:  Padding(
                  padding: const EdgeInsets.only(left: 16, right: 16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        "Today's Task",
                        style: TextStyle(
                          fontSize: 24,
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.menu, color: Colors.white),
                        onPressed: () => onItemTapped(3), // Add functionality if needed
                      ),
                    ],
                  ),
                ),
              ),
              Container(
                height: 50,
                color: Colors.transparent
              ),
            ],
          ),
          // White Container overlapping the AppBar and Red Container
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
                      color: Colors.black.withValues(alpha: 0.2),
                      spreadRadius: 2,
                      blurRadius: 5,
                      offset: Offset(0, 3),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        // Default Icon for Profile Picture
                        CircleAvatar(
                          radius: 30,
                          backgroundColor: Colors.grey[300],
                          child: const CircleAvatar(
                            radius: 30,
                            backgroundImage: AssetImage(
                                'assets/images/profile.png'), // Replace with your profile image
                          ),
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
                    SwitchProfileButton(),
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
