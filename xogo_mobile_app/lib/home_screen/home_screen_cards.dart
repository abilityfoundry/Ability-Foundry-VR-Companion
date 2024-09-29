import 'package:flutter/material.dart';
import 'package:xogo_mobile_app/home_screen/control_settings_card.dart';
import 'package:xogo_mobile_app/home_screen/profile_info_card.dart';
import 'package:xogo_mobile_app/home_screen/todo_list_card.dart';

class HomeScreenCards extends StatelessWidget {
final Function(int) onItemTapped;
  final GlobalKey connectDeviceShowcaseKey;

  const HomeScreenCards({
    super.key,
    required this.onItemTapped,
    required this.connectDeviceShowcaseKey,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        children: [
          const SizedBox(height: 20),
          ProfileInfoCard(
            onItemTapped: onItemTapped,
            connectDeviceShowcaseKey: connectDeviceShowcaseKey,
          ),
          const SizedBox(height: 20), // Space between the cards
          TodoListCard(onItemTapped: onItemTapped),
          const SizedBox(height: 20), // Space between the cards
          const ControlSettingsCard(),
        ],
      ),
    );
  }
}
