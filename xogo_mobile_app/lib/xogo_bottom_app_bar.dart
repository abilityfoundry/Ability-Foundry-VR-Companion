import 'package:flutter/material.dart';
import 'package:xogo_mobile_app/casting_screen.dart';
import 'package:xogo_mobile_app/main.dart';

class XogoBottomAppBar extends StatelessWidget {
  const XogoBottomAppBar({super.key, required this.currentScreen});

  final String currentScreen;

@override
  Widget build(BuildContext context) {
    return BottomAppBar(
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            IconButton(icon: const Icon(Icons.home), onPressed: currentScreen == 'home' ? null : () {
              Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => DeviceScreen()),
                    );
            }),
            IconButton(icon: const Icon(Icons.play_arrow), onPressed: currentScreen == 'play' ? null : () {
              Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => CastingScreen()),
                    );
            }),
            IconButton(icon: const Icon(Icons.info_outline), onPressed: () {}),
            IconButton(icon: const Icon(Icons.person), onPressed: () {}),
          ],
        ),
      );
  }



}