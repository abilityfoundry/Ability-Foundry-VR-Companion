import 'package:flutter/material.dart';
import 'package:xogo_mobile_app/buttom_Sheet_profiles.dart';
import 'package:xogo_mobile_app/expandable_icon_button.dart';
import 'package:xogo_mobile_app/popup_icon_button.dart';
import 'package:xogo_mobile_app/top_app_bar.dart';
import 'package:xogo_mobile_app/udp_image_stream.dart';
import 'package:xogo_mobile_app/xogo_bottom_app_bar.dart';

class CastingScreen extends StatelessWidget {
  const CastingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const TopAppBar(),
      body: Column(
        children: [
          Row(
            children: [
              SizedBox(width: 20,),
              const Text('xxx\'s device: playing ....'),
              Spacer(), // This widget will push the IconButton to the far right
              // IconButton(
              //   icon: Icon(Icons.widgets),
              //   onPressed: () {},
              // ),
              PopupIconButton(),
            ],
          ),
          const UDPImageStream(),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,children: [
            IconButton(icon: const Icon(Icons.add_circle), onPressed: () {}),
            IconButton(icon: const Icon(Icons.menu), onPressed: () {}),
            BottomSheetProfiles(),
          ],),
          SizedBox(height: 40,),
          Row(children: [Text('hausdhahsud')],)
        ],
      ),
      bottomNavigationBar: XogoBottomAppBar(currentScreen: 'play'),
    );
  }
}
