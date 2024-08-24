import 'package:flutter/material.dart';
import 'package:xogo_mobile_app/home_screen/control_settings_card.dart';
import 'package:xogo_mobile_app/home_screen/profile_info_card.dart';
import 'package:xogo_mobile_app/home_screen/todo_list_card.dart';
import 'package:xogo_mobile_app/tcp_client_helper.dart';

class HomeScreenCards extends StatelessWidget {
  final TcpClientHelper tcpClient;
   final Function(int) onItemTapped;


  const HomeScreenCards({
    Key? key,
    required this.tcpClient,
    required this.onItemTapped
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Profile Info Card
        ProfileInfoCard(tcpClient: tcpClient,onItemTapped:onItemTapped),
        SizedBox(height: 20), // Space between the cards
        // Todo List Card
        TodoListCard(onItemTapped:onItemTapped ,),
        SizedBox(height: 20), // Space between the cards
        ControlSettingsCard()
      ],
    );
  }
}

