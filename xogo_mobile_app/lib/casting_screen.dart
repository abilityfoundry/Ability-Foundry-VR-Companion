import 'package:flutter/material.dart';
import 'package:xogo_mobile_app/bottom_sheet_menu.dart';
import 'package:xogo_mobile_app/bottom_sheet_profiles.dart';
import 'package:xogo_mobile_app/bottom_sheet_save.dart';

import 'package:xogo_mobile_app/popup_icon_button.dart';

import 'package:xogo_mobile_app/udp_image_stream.dart';

class CastingScreen extends StatelessWidget {
  const CastingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Column(
      children: [
        Row(
          children: [
            SizedBox(
              width: 20,
            ),
            Text('xxx\'s device: playing ....'),
            Spacer(), // This widget will push the IconButton to the far right
            // IconButton(
            //   icon: Icon(Icons.widgets),
            //   onPressed: () {},
            // ),
            PopupIconButton(),
          ],
        ),
        UDPImageStream(),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            BottomSheetSave(),
            BottomSheetMenu(),
            BottomSheetProfiles(),
          ],
        ),
        SizedBox(
          height: 40,
        ),
        Row(
          children: [Text('game control area')],
        )
      ],
    );
  }
}
