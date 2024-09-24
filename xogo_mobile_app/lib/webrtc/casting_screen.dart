import 'package:flutter/material.dart';
import 'package:xogo_mobile_app/webrtc/bottom_sheet_menu.dart';
import 'package:xogo_mobile_app/webrtc/game_control_area_updated.dart';
import 'package:xogo_mobile_app/keyboard_icon_button.dart';
import 'package:xogo_mobile_app/tcp_client_helper.dart';
import 'package:xogo_mobile_app/webrtc/casting_screen_header.dart';
import 'package:xogo_mobile_app/webrtc/webrtc_video_receiver.dart';

class CastingScreen extends StatelessWidget {
  const CastingScreen({super.key, required this.onItemTapped,});

   final Function(int) onItemTapped;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          CastingScreenHeader( onItemTapped: onItemTapped,),
          const SizedBox(height: 20,),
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
                child: KeyboardIconButton(
                ),
              ),
            ],
          ),
          const SizedBox(
            height: 50,
          ),
          const GameControlAreaUpdated(),
        ],
      ),
    );
  }
}
