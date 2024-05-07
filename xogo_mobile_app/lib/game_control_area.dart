import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:xogo_mobile_app/game_data.dart';

class GameControlArea extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    // Accessing GameData here
    final gameData = Provider.of<GameData>(context);
    final currentBindings = gameData.getCurrentBindings() ?? {};

    double horizontalPadding =
        currentBindings.length <= 2 ? 8 : 4; // Less padding if more buttons
    print(currentBindings.length);
List<Widget> buttons = currentBindings.entries.map((entry) {
  return Padding(
    padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
    child: Container(
      width: 100,  // Control the width precisely here
      child: ElevatedButton(
        onPressed: () => print('${entry.key} button pressed'),
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.blueAccent.shade700,
          foregroundColor: Colors.white,
          padding: EdgeInsets.symmetric(vertical: 20, horizontal: 10),
          textStyle: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        ),
        child: Text(entry.key),
      ),
    ),
  );
}).toList();


    List<Widget> keyBindings = currentBindings.entries.map((entry) {
      return Expanded(
        child: GestureDetector(
          onTap: () => print('Key binding ${entry.value} tapped'),
          child: Text(
            'Key: ${entry.value}', // Display the key binding
            style: TextStyle(
                fontSize: 16,
                color: Colors.blueGrey,
                decoration: TextDecoration.underline),
            textAlign: TextAlign.center, // Center the text
          ),
        ),
      );
    }).toList();

    return Container(
      padding: EdgeInsets.all(20),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: buttons,
          ),
          SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: keyBindings,
          ),
        ],
      ),
    );
  }
}
