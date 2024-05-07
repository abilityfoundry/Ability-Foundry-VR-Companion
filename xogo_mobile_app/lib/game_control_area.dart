import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:xogo_mobile_app/game_data.dart';

class GameControlArea extends StatelessWidget {
  void _showBindingChangeDialog(BuildContext context, String controlName) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('Change Key Binding for $controlName'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: <String>['Single Tap', 'Double Tap', 'Long Press']
                .map((String option) => ListTile(
                      title: Text(option),
                      onTap: () {
                        Navigator.of(context).pop(); // Close the dialog
                        Provider.of<GameData>(context, listen: false)
                            .updateKeyBinding(controlName, option);
                      },
                    ))
                .toList(),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final gameData = Provider.of<GameData>(context);
    final currentBindings = gameData.getCurrentBindings() ?? {};

    double horizontalPadding = currentBindings.length <= 2 ? 8 : 4;
    List<Widget> buttons = currentBindings.entries.map((entry) {
      return Padding(
        padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
        child: Container(
          width: 100,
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
          onTap: () => _showBindingChangeDialog(context, entry.key),
          child: Text(
            'Key: ${entry.value}',
            style: TextStyle(
                fontSize: 16,
                color: Colors.blueGrey,
                decoration: TextDecoration.underline),
            textAlign: TextAlign.center,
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
