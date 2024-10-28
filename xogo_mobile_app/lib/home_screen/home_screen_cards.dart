import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:xogo_mobile_app/account/subscribed_client_list.dart';
import 'package:xogo_mobile_app/home_screen/ask_connection_card.dart';
import 'package:xogo_mobile_app/home_screen/client_card.dart';
import 'package:xogo_mobile_app/home_screen/connected_card.dart';
import 'package:xogo_mobile_app/home_screen/control_settings_card.dart';
import 'package:xogo_mobile_app/home_screen/profile_info_card.dart';
import 'package:xogo_mobile_app/home_screen/todo_list_card.dart';
import 'package:xogo_mobile_app/game_data.dart'; // Import GameData

class HomeScreenCards extends StatefulWidget {
  final Function(int) onItemTapped;
  final GlobalKey connectDeviceShowcaseKey;

  const HomeScreenCards({
    super.key,
    required this.onItemTapped,
    required this.connectDeviceShowcaseKey,
  });

  @override
  _HomeScreenCardsState createState() => _HomeScreenCardsState();
}

class _HomeScreenCardsState extends State<HomeScreenCards> {
  @override
  Widget build(BuildContext context) {
    final connectionStatus = context.select<GameData, ConnectionTriState>(
      (gameData) => gameData.connectionStatus,
    );

    return SingleChildScrollView(
      child: Column(
        children: [
          const SizedBox(height: 20),
          // Use Visibility widgets to maintain the widget tree structure
          Visibility(
            visible: connectionStatus == ConnectionTriState.connected ||
                connectionStatus == ConnectionTriState.connecting,
            child: Column(
              children: [
                ProfileInfoCard(
                  onItemTapped: widget.onItemTapped,
                ),
                const SizedBox(height: 20),
                const ConnectedCard(),
              ],
            ),
          ),
          Visibility(
            visible: connectionStatus == ConnectionTriState.idle,
            child:  AskConnectionCard(connectDeviceShowcaseKey:widget.connectDeviceShowcaseKey, ),
          ),
          const SizedBox(height: 20),
          TodoListCard(onItemTapped: widget.onItemTapped),
          const SizedBox(height: 20),
           SubscribedClientsList(),
        ],
      ),
    );
  }
}
