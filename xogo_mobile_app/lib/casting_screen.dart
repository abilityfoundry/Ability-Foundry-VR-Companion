import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:xogo_mobile_app/bottom_sheet_menu.dart';
import 'package:xogo_mobile_app/bottom_sheet_profiles_updated.dart';
import 'package:xogo_mobile_app/bottom_sheet_save.dart';
import 'package:xogo_mobile_app/bottom_sheet_save_updated.dart';
import 'package:xogo_mobile_app/game_control_area.dart';
import 'package:xogo_mobile_app/game_control_area_updated.dart';
import 'package:xogo_mobile_app/game_data.dart';

import 'package:xogo_mobile_app/popup_icon_button.dart';
import 'package:xogo_mobile_app/tcp_client_helper.dart';

import 'package:xogo_mobile_app/udp_image_stream.dart';
import 'package:xogo_mobile_app/unity_render_stream.dart';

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
            SizedBox(
              width: 20,
            ),
            Text("Playing:  " + gameData.currentPlaying),
            Spacer(), // This widget will push the IconButton to the far right
            // IconButton(
            //   icon: Icon(Icons.widgets),
            //   onPressed: () {},
            // ),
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
            //BottomSheetProfiles(),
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
