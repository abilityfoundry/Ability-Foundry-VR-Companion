import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:xogo_mobile_app/bottom_sheet_menu.dart';
import 'package:xogo_mobile_app/bottom_sheet_profiles_updated.dart';
import 'package:xogo_mobile_app/bottom_sheet_save_updated.dart';
import 'package:xogo_mobile_app/game_control_area_updated.dart';
import 'package:xogo_mobile_app/game_data.dart';
import 'package:xogo_mobile_app/keyboard_icon_button.dart';
import 'package:xogo_mobile_app/popup_icon_button.dart';
import 'package:xogo_mobile_app/tcp_client_helper.dart';
import 'package:xogo_mobile_app/udp_image_stream.dart';


class CastingScreen extends StatelessWidget {
  const CastingScreen({super.key, required this.tcpClient});
  final TcpClientHelper tcpClient; 

  @override
  Widget build(BuildContext context) {
    final gameData = Provider.of<GameData>(context);
    return  Column(
      children: [
         Row(
          children: [
            const SizedBox(
              width: 20,
            ),
            Text("Playing:  " + gameData.currentPlaying),
            const Spacer(), // This widget will push the IconButton to the far right
            PopupIconButton(tcpClient: tcpClient,),
          ],
        ),
        const UDPImageStream(),
        //UnityRenderStreamWidget(signalingServerUrl: 'ws://10.0.0.210'),

        Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            BottomSheetSaveUpdated(tcpClient: tcpClient,),
            BottomSheetMenu(tcpClient: tcpClient,),
            KeyboardIconButton(tcpClient: tcpClient,),
            BottomSheetProfilesUpdated(tcpClient: tcpClient,)
          ],
        ),
        SizedBox(
          height: 50,
        ),
        //GameControlArea(tcpClient: tcpClient,),
        GameControlAreaUpdated(tcpClient: tcpClient,),
      ],
    );
  }
}
