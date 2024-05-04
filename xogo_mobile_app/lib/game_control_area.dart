import 'package:flutter/material.dart';

class GameControlArea extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(20), // Add padding around the buttons
      child: Column(
        children: [
          Row(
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
                      backgroundColor: Colors.blueAccent.shade700, // Adjusted for better contrast
                      foregroundColor: Colors.white, // Text color
                      padding: EdgeInsets.symmetric(vertical: 20), // Button padding
                      textStyle: TextStyle(fontSize: 18, fontWeight: FontWeight.bold), // Adjusted text style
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
                      backgroundColor: Colors.redAccent.shade700, // Adjusted for better contrast
                      foregroundColor: Colors.white, // Text color
                      padding: EdgeInsets.symmetric(vertical: 20), // Button padding
                      textStyle: TextStyle(fontSize: 18, fontWeight: FontWeight.bold), // Adjusted text style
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
          SizedBox(height: 20), // Space between the buttons and the text
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: <Widget>[
              GestureDetector(
                onTap: () {
                  // Add what happens when the left binding text is tapped
                  print('Left binding text tapped');
                },
                child: Text(
                  'Key: A', // Dummy text for left key binding
                  style: TextStyle(fontSize: 16, color: Colors.blueGrey, decoration: TextDecoration.underline),
                ),
              ),
              GestureDetector(
                onTap: () {
                  // Add what happens when the right binding text is tapped
                  print('Right binding text tapped');
                },
                child: Text(
                  'Key: D', // Dummy text for right key binding
                  style: TextStyle(fontSize: 16, color: Colors.blueGrey, decoration: TextDecoration.underline),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
