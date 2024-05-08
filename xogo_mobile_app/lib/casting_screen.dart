import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:xogo_mobile_app/bottom_sheet_menu.dart';
import 'package:xogo_mobile_app/bottom_sheet_profiles.dart';
import 'package:xogo_mobile_app/bottom_sheet_profiles_updated.dart';
import 'package:xogo_mobile_app/bottom_sheet_save.dart';
import 'package:xogo_mobile_app/game_control_area.dart';
import 'package:xogo_mobile_app/game_data.dart';

import 'package:xogo_mobile_app/popup_icon_button.dart';

import 'package:xogo_mobile_app/udp_image_stream.dart';

class CastingScreen extends StatelessWidget {
  const CastingScreen({super.key});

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
            PopupIconButton(),
          ],
        ),
        const UDPImageStream(),
        const Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            BottomSheetSave(),
            BottomSheetMenu(),
            //BottomSheetProfiles(),
            BottomSheetProfilesUpdated()
          ],
        ),
        SizedBox(
          height: 50,
        ),
        GameControlArea(),
      ],
    );
  }
}
