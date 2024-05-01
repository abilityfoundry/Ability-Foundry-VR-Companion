import 'package:flutter/material.dart';

class BottomSheetMenu extends StatelessWidget {
  const BottomSheetMenu({super.key});

  @override
  Widget build(BuildContext context) {
    return IconButton(
      icon: const Icon(Icons.menu),
      onPressed: () {
        showModalBottomSheet<void>(
          context: context,
          builder: (BuildContext context) {
            return Container(
                height: 400, // Total height of the bottom sheet
                color: const Color.fromARGB(255, 225, 245,
                    254), // Light background color for better visibility
                child: Column(
                  children: [
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 20.0),
                      child: Text('Game Menu',
                          style: TextStyle(
                              fontSize: 16, fontWeight: FontWeight.bold)),
                    ),
                    SizedBox(
                      width: 500,
                      height: 330, // Fixed height for the scrollable list
                      child: SingleChildScrollView(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment
                              .spaceEvenly, // Ensures even spacing vertically
                          children: [
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 20,
                                  vertical:
                                      20), // Adds horizontal padding around each button
                              child: ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor:
                                      Color.fromARGB(255, 244, 177, 8), // Button color
                                  foregroundColor: Colors.white, // Text color
                                  minimumSize: const Size.fromHeight(
                                      40), // Sets the minimum height of the button
                                ),
                                child: const Text('Pause'),
                                onPressed: () => Navigator.pop(context),
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 20,
                                  vertical:
                                      20), // Adds horizontal padding around each button
                              child: ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor:
                                      Color.fromARGB(255, 29, 225, 29), // Button color
                                  foregroundColor: Colors.white, // Text color
                                  minimumSize: const Size.fromHeight(
                                      40), // Sets the minimum height of the button
                                ),
                                child: const Text('Recenter'),
                                onPressed: () => Navigator.pop(context),
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 20,
                                  vertical:
                                      20), // Adds horizontal padding around each button
                              child: ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor:
                                      Color.fromARGB(255, 255, 50, 50), // Button color
                                  foregroundColor: Colors.white, // Text color
                                  minimumSize: const Size.fromHeight(
                                      40), // Sets the minimum height of the button
                                ),
                                child: const Text('Exit'),
                                onPressed: () => Navigator.pop(context),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ));
          },
        );
      },
    );
  }
}
