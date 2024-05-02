import 'package:flutter/material.dart';
import 'database_helper.dart'; // Make sure this import is correct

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
            return FutureBuilder<List<String>>(
              future: DatabaseHelper.instance.getProfiles(),
              builder: (BuildContext context, AsyncSnapshot<List<String>> snapshot) {
                if (snapshot.connectionState == ConnectionState.done) {
                  if (snapshot.hasError) {
                    return Center(child: Text('Error: ${snapshot.error}'));
                  }
                  return _buildProfilesList(context, snapshot.data ?? []);
                } else {
                  return const Center(child: CircularProgressIndicator());
                }
              },
            );
          },
        );
      },
    );
  }

  Widget _buildProfilesList(BuildContext context, List<String> profiles) {
    return Container(
      height: 400, // Total height of the bottom sheet
      color: Color.fromARGB(255, 225, 245, 254), // Light background color for better visibility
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
                children: List.generate(profiles.length, (index) {
                  return Padding(
                    padding: EdgeInsets.symmetric(
                        horizontal: 20, vertical: 10), // Adds horizontal and vertical padding around each button
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blueAccent, // Button color
                        foregroundColor: Colors.white, // Text color
                        minimumSize: Size.fromHeight(40), // Sets the minimum height of the button
                      ),
                      child: Text(profiles[index]), // Display profile name
                      onPressed: () => Navigator.pop(context),
                    ),
                  );
                }),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
