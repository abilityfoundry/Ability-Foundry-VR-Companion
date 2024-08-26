import 'package:flutter/material.dart';
import 'package:xogo_mobile_app/home_screen/control_settings_card.dart';
import 'package:xogo_mobile_app/home_screen/profile_info_card.dart';
import 'package:xogo_mobile_app/home_screen/todo_list_card.dart';
import 'package:xogo_mobile_app/tcp_client_helper.dart';

class HomeScreenCards extends StatelessWidget {
  final TcpClientHelper tcpClient;
  final Function(int) onItemTapped;

  const HomeScreenCards({
    super.key,
    required this.tcpClient,
    required this.onItemTapped,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        children: [
          const SizedBox(height: 20),
          ProfileInfoCard(tcpClient: tcpClient, onItemTapped: onItemTapped),
          const SizedBox(height: 20), // Space between the cards
          TodoListCard(onItemTapped: onItemTapped),
          const SizedBox(height: 20), // Space between the cards
          const ControlSettingsCard(),
        ],
      ),
    );
  }
}
