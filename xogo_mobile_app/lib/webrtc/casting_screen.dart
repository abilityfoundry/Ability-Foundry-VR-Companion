import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:xogo_mobile_app/game_data.dart';
import 'package:xogo_mobile_app/home_screen/ask_connection_card.dart';
import 'package:xogo_mobile_app/home_screen/connected_card.dart';
import 'package:xogo_mobile_app/webrtc/bottom_sheet_menu.dart';
import 'package:xogo_mobile_app/webrtc/game_control_area_updated.dart';
import 'package:xogo_mobile_app/keyboard_icon_button.dart';
import 'package:xogo_mobile_app/tcp_client_helper.dart';
import 'package:xogo_mobile_app/webrtc/casting_screen_header.dart';
import 'package:xogo_mobile_app/webrtc/webrtc_video_receiver.dart';

class CastingScreen extends StatelessWidget {
  const CastingScreen({
    super.key,
    required this.onItemTapped,
    required this.connectDeviceShowcaseKey,
  });

  final Function(int) onItemTapped;
  final GlobalKey connectDeviceShowcaseKey;

  @override
  Widget build(BuildContext context) {
    final connectionStatus = context.select<GameData, ConnectionTriState>(
      (gameData) => gameData.connectionStatus,
    );
    return Scaffold(
      body: Column(
        children: [
          CastingScreenHeader(
            onItemTapped: onItemTapped,
          ),
          SizedBox(height: 30,),
          Visibility(
            visible: connectionStatus == ConnectionTriState.connected ||
                connectionStatus == ConnectionTriState.connecting,
            child: Padding(
              padding:  EdgeInsets.symmetric(horizontal: 8),
              child:  ConnectedCard(),
            ),
          ),
          const SizedBox(
            height: 10,
          ),
          const Stack(
            children: [
              WebRTCVideoReceiver(),
              Positioned(
                top: 10,
                left: 10,
                child: BottomSheetMenu(),
              ),
              Positioned(
                top: 10,
                right: 10,
                child: KeyboardIconButton(),
              ),
            ],
          ),
          const SizedBox(
            height: 20,
          ),
          Visibility(
            visible: connectionStatus == ConnectionTriState.connected ||
                connectionStatus == ConnectionTriState.connecting,
            child: const GameControlAreaUpdated(),
          ),
          Visibility(
            visible: connectionStatus == ConnectionTriState.idle,
            child: AskConnectionCard(
              connectDeviceShowcaseKey: connectDeviceShowcaseKey,
            ),
          ),
        ],
      ),
    );
  }
}
