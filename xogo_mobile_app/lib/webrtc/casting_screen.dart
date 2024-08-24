import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:xogo_mobile_app/aac_screen/aac_top_bar.dart'; // Import the AACTopBar widget
import 'package:xogo_mobile_app/bottom_sheet_menu.dart';
import 'package:xogo_mobile_app/bottom_sheet_profiles_updated.dart';
import 'package:xogo_mobile_app/bottom_sheet_save_updated.dart';
import 'package:xogo_mobile_app/game_control_area_updated.dart';
import 'package:xogo_mobile_app/game_data.dart';
import 'package:xogo_mobile_app/keyboard_icon_button.dart';
import 'package:xogo_mobile_app/popup_icon_button.dart';
import 'package:xogo_mobile_app/tcp_client_helper.dart';
import 'package:xogo_mobile_app/webrtc/webrtc_video_receiver.dart';

class CastingScreen extends StatelessWidget {
  const CastingScreen({super.key, required this.tcpClient});
  final TcpClientHelper tcpClient;

  @override
  Widget build(BuildContext context) {
    final gameData = Provider.of<GameData>(context);
    return Column(
      children: [
        // Add the AACTopBar at the top
        AACTopBar(tcpClient: tcpClient),
        SizedBox(height: 10), // Add some spacing if necessary
        // Row(
        //   children: [
        //     const SizedBox(
        //       width: 20,
        //     ),
        //     CircleAvatar(
        //       radius: 20,
        //       backgroundColor: Colors.grey.shade300,
        //       child: Icon(Icons.person, color: Colors.white),
        //     ),
        //     SizedBox(width: 10),
        //     Text(
        //       'Current Profile:  ',
        //       style: TextStyle(
        //         fontSize: 16,
        //         fontWeight: FontWeight.bold,
        //       ),
        //     ),
        //     BottomSheetProfilesUpdated(tcpClient: tcpClient),
        //   ],
        // ),
        Row(
          children: [
            const SizedBox(
              width: 20,
            ),
            Text("Playing:  " + gameData.currentPlaying),
            const Spacer(), // This widget will push the IconButton to the far right
            PopupIconButton(
              tcpClient: tcpClient,
            ),
          ],
        ),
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
        SizedBox(
          height: 50,
        ),
        GameControlAreaUpdated(
          tcpClient: tcpClient,
        ),
      ],
    );
  }
}
