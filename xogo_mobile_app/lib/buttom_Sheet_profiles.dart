import 'package:flutter/material.dart';

class BottomSheetProfiles extends StatelessWidget {
  const BottomSheetProfiles({super.key});

  @override
  Widget build(BuildContext context) {
    return IconButton(
      icon: const Icon(Icons.people_alt),
      onPressed: () {
        showModalBottomSheet<void>(
          context: context,
          builder: (BuildContext context) {
            return Container(
                height: 400, // Total height of the bottom sheet
                color: Color.fromARGB(255, 225, 245,
                    254), // Light background color for better visibility
                child: Column(
                  children: [
                    const Padding(
                      padding: EdgeInsets.only(top: 20.0),
                      child: Text('Select a Profile',
                          style: TextStyle(
                              fontSize: 16, fontWeight: FontWeight.bold)),
                    ),
                    SizedBox(
                      width: 500,
                      height: 350, // Fixed height for the scrollable list
                      child: SingleChildScrollView(
                        child: Column(
                          children: List.generate(10, (index) {
                            // Assuming you might have up to 10 profiles
                            return Padding(
                              padding: EdgeInsets.symmetric(
                                  horizontal:
                                      20), // Adds horizontal padding around each button
                              child: ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor:
                                      Colors.blueAccent, // Button color
                                  foregroundColor: Colors.white, // Text color
                                  minimumSize: Size.fromHeight(
                                      40), // Sets the minimum height of the button
                                ),
                                child: Text('Profile ${index + 1}'),
                                onPressed: () => Navigator.pop(context),
                              ),
                            );
                          }),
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
