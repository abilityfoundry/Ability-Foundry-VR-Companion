import 'package:flutter/material.dart';
import 'package:xogo_mobile_app/database_helper.dart';

class BottomSheetSave extends StatelessWidget {
  const BottomSheetSave({super.key});

  @override
  Widget build(BuildContext context) {
    return IconButton(
      icon: const Icon(Icons.save_as),
      onPressed: () {
        showModalBottomSheet<void>(
          context: context,
          builder: (BuildContext context) {
            return Container(
                height: 400, // Total height of the bottom sheet
                color: const Color.fromARGB(255, 225, 245, 254), // Light background color for better visibility
                child: Column(
                  children: [
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 20.0),
                      child: Text('Save This Profile', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                    ),
                    SizedBox(
                      width: 500,
                      height: 330, // Fixed height for the scrollable list
                      child: SingleChildScrollView(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly, // Ensures even spacing vertically
                          children: [
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 30),
                              child: ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.blueAccent, // Button color
                                  foregroundColor: Colors.white, // Text color
                                  minimumSize: const Size.fromHeight(40), // Sets the minimum height of the button
                                ),
                                child: const Text('Save'),
                                onPressed: () => Navigator.pop(context),
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
                              child: ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.blueAccent, // Button color
                                  foregroundColor: Colors.white, // Text color
                                  minimumSize: const Size.fromHeight(40), // Sets the minimum height of the button
                                ),
                                child: const Text('Create New Profile'),
                                onPressed: () => _showCreateProfileDialog(context),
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

void _showCreateProfileDialog(BuildContext context) {
  TextEditingController _profileNameController = TextEditingController();
  showDialog(
    context: context,
    builder: (BuildContext context) {
      return AlertDialog(
        title: const Text("Create New Profile"),
        content: TextField(
          controller: _profileNameController,
          decoration: const InputDecoration(hintText: "Enter profile name"),
        ),
        actions: <Widget>[
          TextButton(
            child: const Text('Cancel'),
            onPressed: () => Navigator.of(context).pop(),
          ),
          TextButton(
            child: const Text('Save'),
            onPressed: () async {
              await DatabaseHelper.instance.createProfile(_profileNameController.text);
              print("Profile saved: ${_profileNameController.text}");
              Navigator.of(context).pop();
            },
          ),
        ],
      );
    },
  );
}

}
