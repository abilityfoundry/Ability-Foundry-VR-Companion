import 'package:flutter/material.dart';
import 'package:xogo_mobile_app/aac_screen/switch_profile_button.dart';
import 'package:xogo_mobile_app/tcp_client_helper.dart';

class ProfileInfoCard extends StatelessWidget {
  final TcpClientHelper tcpClient;
  final Function onItemTapped;

  const ProfileInfoCard({
    Key? key,
    required this.tcpClient,
    required this.onItemTapped
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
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
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(width: 70), // Placeholder for the avatar
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Padding(
                              padding: const EdgeInsets.only(left: 30.0),
                              child: Text(
                                tcpClient.gameData
                                    .currentProfile, // Replace with dynamic data if available
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 24,
                                ),
                              ),
                            ),
                            SwitchProfileButton(tcpClient: tcpClient),
                          ],
                        ),
                        SizedBox(height: 4),
                      ],
                    ),
                  ),
                ],
              ),
              Divider(),
              // Three columns for Age, Gender, and Device
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.0),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment:
                            CrossAxisAlignment.start, // Align Age to the left
                        children: [
                          Text(
                            'Age',
                            style: TextStyle(
                              fontSize: 16,
                            ),
                          ),
                          Text(
                            '32', // Replace with dynamic data
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment
                            .start, // Align Gender to the left
                        children: [
                          Text(
                            'Gender',
                            style: TextStyle(
                              fontSize: 16,
                            ),
                          ),
                          Text(
                            'Male', // Replace with dynamic data
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment:
                            CrossAxisAlignment.end, // Align Device to the right
                        children: [
                          Text(
                            'Device',
                            style: TextStyle(
                              fontSize: 16,
                            ),
                          ),
                          Text(
                            'Model 1', // Replace with dynamic data
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 5),
              Divider(),
              SizedBox(height: 8),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: Text(
                  "Jack's Profile",
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ),
              SizedBox(height: 8),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: Text(
                  'Jack has cerebral palsy and difficulties with grasping. We are working on testing his reaction times.',
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.grey[600],
                  ),
                ),
              ),
              SizedBox(height: 16),
              Container(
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
                          'Playing a game for 30mins',
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.grey[600],
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          tcpClient.gameData
                              .currentPlaying, // Replace with dynamic data if available
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    ElevatedButton(
                      onPressed: () => onItemTapped(1),
                      child: Text(
                        'Preview',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                          padding:
                              EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                          ),
                          backgroundColor:
                              Colors.blue, // Button background color
                          foregroundColor: Colors.white),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        // Positioned Avatar outside of the container
        Positioned(
          top: -20,
          left: 16,
          child: CircleAvatar(
            radius: 40,
            backgroundImage: AssetImage(
                'assets/images/profile.png'), // Replace with your profile image
          ),
        ),
      ],
    );
  }
}
