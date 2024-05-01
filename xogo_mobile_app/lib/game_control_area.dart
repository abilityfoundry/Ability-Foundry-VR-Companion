import 'package:flutter/material.dart';

class GameControlArea extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(20), // Add padding around the buttons
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly, // Center the buttons horizontally
        children: <Widget>[
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10), // Space between buttons
              child: ElevatedButton(
                onPressed: () {
                  // Add what happens when the left button is pressed
                  print('Left button pressed');
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blueAccent, // Background color of the button
                  foregroundColor: Colors.white, // Text color
                  padding: EdgeInsets.symmetric(vertical: 20), // Button padding
                  textStyle: TextStyle(fontSize: 16), // Text style
                  shape: RoundedRectangleBorder( // Rounded corners
                    borderRadius: BorderRadius.circular(30),
                  ),
                ),
                child: Text('LEFT'),
              ),
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10), // Space between buttons
              child: ElevatedButton(
                onPressed: () {
                  // Add what happens when the right button is pressed
                  print('Right button pressed');
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.redAccent, // Background color of the button
                  foregroundColor: Colors.white, // Text color
                  padding: EdgeInsets.symmetric(vertical: 20), // Button padding
                  textStyle: TextStyle(fontSize: 16), // Text style
                  shape: RoundedRectangleBorder( // Rounded corners
                    borderRadius: BorderRadius.circular(30),
                  ),
                ),
                child: Text('RIGHT'),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
