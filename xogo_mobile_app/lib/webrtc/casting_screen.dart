import 'package:flutter/material.dart';
import 'package:xogo_mobile_app/bottom_sheet_menu.dart';
import 'package:xogo_mobile_app/webrtc/game_control_area_updated.dart';
import 'package:xogo_mobile_app/keyboard_icon_button.dart';
import 'package:xogo_mobile_app/tcp_client_helper.dart';
import 'package:xogo_mobile_app/webrtc/casting_screen_header.dart';
import 'package:xogo_mobile_app/webrtc/webrtc_video_receiver.dart';

class CastingScreen extends StatelessWidget {
  const CastingScreen({super.key, required this.tcpClient, required this.onItemTapped,});
  final TcpClientHelper tcpClient;
   final Function(int) onItemTapped;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          CastingScreenHeader(tcpClient: tcpClient, onItemTapped: onItemTapped,),
          const SizedBox(height: 20,),
          Stack(
            children: [
              WebRTCVideoReceiver(tcpClient: tcpClient),
              Positioned(
                top: 10,
                left: 10,
                child: BottomSheetMenu(
                  tcpClient: tcpClient,
                ),
              ),
              Positioned(
                top: 10,
                right: 10,
                child: KeyboardIconButton(
                  tcpClient: tcpClient,
                ),
              ),
            ],
          ),
          const SizedBox(
            height: 50,
          ),
          GameControlAreaUpdated(
            tcpClient: tcpClient,
          ),
        ],
      ),
    );
  }
}
