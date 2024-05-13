import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:xogo_mobile_app/game_data.dart';
import 'package:xogo_mobile_app/tcp_client_helper.dart';  // Make sure TcpClientHelper is imported

class GameControlAreaUpdated extends StatelessWidget {
  const GameControlAreaUpdated({super.key, required this.tcpClient});

  final TcpClientHelper tcpClient;

  @override
  Widget build(BuildContext context) {
    final gameData = Provider.of<GameData>(context);
    final int gameIndex = gameData.games.indexOf(gameData.currentPlaying);
    final List<String> currentGameControls = gameData.controls[gameIndex];

    List<Widget> buttons = currentGameControls.map((control) {
      return Expanded(
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: ElevatedButton(
            onPressed: () {
              // Send control command to the server when button is pressed
              tcpClient.sendControlCommand(gameData.currentPlaying, control);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blueAccent.shade700,
              foregroundColor: Colors.white,
              textStyle: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            ),
            child: Text(control),
          ),
        ),
      );
    }).toList();

    return Container(
      padding: EdgeInsets.all(20),
      child: Column(
        children: [
          Wrap(
            alignment: WrapAlignment.spaceEvenly,
            children: buttons,
          ),
        ],
      ),
    );
  }
}
