import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:xogo_mobile_app/env/colors.dart';
import 'package:xogo_mobile_app/game_data.dart';
import 'package:xogo_mobile_app/tcp_client_helper.dart';

class GameControlAreaUpdated extends StatelessWidget {
  const GameControlAreaUpdated({super.key});


  @override
  Widget build(BuildContext context) {
    final gameData = Provider.of<GameData>(context);
    final tcpClient = Provider.of<TcpClientHelper>(context, listen: false);
    final int gameIndex = gameData.games.indexOf(gameData.currentPlaying);
    final List<String> currentGameControls = gameData.controls[gameIndex];

    List<Widget> buttons = currentGameControls.map((control) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4.0),
        child: SizedBox(
          width: 100,  // Adjust width as needed
          height: 40,  // Adjust height as needed
          child: ElevatedButton(
            onPressed: () {
              // Send control command to the server when button is pressed
              tcpClient.sendControlCommand(gameData.currentPlaying, control);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: xogoBlue,
              foregroundColor: Colors.white,
              textStyle: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(control),
            ),
          ),
        ),
      );
    }).toList();

    return Container(
      padding: EdgeInsets.all(10),
      child: SingleChildScrollView(
        child: Column(
          children: [
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 8.0, // Adjust spacing as needed
              runSpacing: 4.0, // Adjust run spacing as needed
              children: buttons,
            ),
          ],
        ),
      ),
    );
  }
}
