import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:xogo_mobile_app/aac_screen/switch_profile_button.dart';
import 'package:xogo_mobile_app/env/colors.dart';
import 'package:xogo_mobile_app/game_data.dart';
import 'package:xogo_mobile_app/home_screen/connected_card.dart';
import 'package:xogo_mobile_app/popup_icon_button.dart';
import 'package:xogo_mobile_app/tcp_client_helper.dart';
import 'package:xogo_mobile_app/webrtc/game_setting_button.dart';
import 'package:xogo_mobile_app/webrtc/switch_profile_button_new.dart';

class CastingScreenHeader extends StatelessWidget {
  const CastingScreenHeader({
    super.key,
    required this.onItemTapped,
  });

  final Function(int) onItemTapped;

  @override
  Widget build(BuildContext context) {
    final tcpClient = Provider.of<TcpClientHelper>(context, listen: false);
    final gameData = Provider.of<GameData>(context);
    final connectionStatus = context.select<GameData, ConnectionTriState>(
      (gameData) => gameData.connectionStatus,
    );

    final isConnectedOrConnecting = connectionStatus == ConnectionTriState.connected ||
        connectionStatus == ConnectionTriState.connecting;

    return Container(
      color: Colors.transparent,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Column(
            children: [
              // Blue AppBar
              Container(
                height: 130,
                color: xogoBlue,
                child: Padding(
                  padding: const EdgeInsets.only(left: 16, right: 16, top: 40),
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
                        onPressed: () => onItemTapped(2),
                      ),
                    ],
                  ),
                ),
              ),
              // Spacer below the app bar
              Container(height: 145, color: Colors.transparent),
            ],
          ),
          // White container occupying the same space but only showing content when connected or connecting
          Positioned(
            top: 120, // Adjust this value to control overlap
            left: 8,
            right: 8,
            child: Material(
              color: Colors.transparent,
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: isConnectedOrConnecting ? Colors.white : Colors.transparent,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: isConnectedOrConnecting
                      ? [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.2),
                            spreadRadius: 2,
                            blurRadius: 5,
                            offset: Offset(0, 3),
                          ),
                        ]
                      : [],
                ),
                child: isConnectedOrConnecting
                    ? Column(
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Avatar
                              const CircleAvatar(
                                radius: 30,
                                backgroundColor: Colors.white,
                                child: CircleAvatar(
                                  radius: 30,
                                  backgroundImage: AssetImage(
                                      'assets/images/profile.png'), // Replace with your profile image
                                ),
                              ),
                              const SizedBox(width: 16),
                              // Expanded Column containing the profile name and switch button
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    // Row for profile name and switch button
                                    Row(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        // Profile Name
                                        Expanded(
                                          child: Text(
                                            gameData.currentProfile,
                                            style: const TextStyle(
                                              fontWeight: FontWeight.bold,
                                              fontSize: 16,
                                            ),
                                            softWrap: true,
                                          ),
                                        ),
                                        // Switch Button
                                        const SwitchProfileButtonNew(),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          // Game Information Box
                          Material(
                            color: Colors.transparent,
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
                                        'Playing a game for ${tcpClient.gameData.timerDisplay}',
                                        style: TextStyle(
                                          fontSize: 16,
                                          color: Colors.grey[600],
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        gameData.currentPlaying,
                                        style: const TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const GameSettingButton(),
                                ],
                              ),
                            ),
                          ),
                        ],
                      )
                    : const SizedBox.shrink(), // Empty container if not connected
              ),
            ),
          ),
        ],
      ),
    );
  }
}
