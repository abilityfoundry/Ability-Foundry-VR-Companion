import 'package:flutter/material.dart';
import 'package:xogo_mobile_app/.database_helper.dart';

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
                                onPressed: () => _showOverrideConfirmDialog(context),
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
                                onPressed: () => _showCreateProfileDialog(context, context),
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

void _showCreateProfileDialog(BuildContext rootContext, BuildContext dialogContext) {
  TextEditingController _profileNameController = TextEditingController();

  showDialog(
    context: dialogContext,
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
            onPressed: () {
              Navigator.of(context).pop(); // Close the dialog
              Navigator.of(rootContext).pop(); // Close the bottom sheet
            },
          ),
          TextButton(
            child: const Text('Save'),
            onPressed: () async {
              try {
                await DatabaseHelper.instance.createProfile(_profileNameController.text);
                Navigator.of(context).pop(); // Close the dialog
                Navigator.of(rootContext).pop(); // Close the bottom sheet additionally here
                ScaffoldMessenger.of(rootContext).showSnackBar(
                  SnackBar(
                    content: Text('Profile saved: ${_profileNameController.text}'),
                    duration: const Duration(seconds: 3),
                  ),
                );
              } catch (e) {
                Navigator.of(context).pop(); // Close the dialog first
                ScaffoldMessenger.of(rootContext).showSnackBar(
                  SnackBar(
                    content: Text('Failed to save profile: ${e.toString()}'),
                    backgroundColor: Colors.red,
                  ),
                );
              }
            },
          ),
        ],
      );
    },
  );
}

void _showOverrideConfirmDialog(BuildContext context) {
  showDialog(
    context: context,
    builder: (BuildContext context) {
      return AlertDialog(
        title: const Text("Confirm Override"),
        content: const Text("Are you sure you want to override the current profile?"),
        actions: <Widget>[
          TextButton(
            child: const Text('Cancel'),
            onPressed: () => Navigator.of(context).pop(),
          ),
          TextButton(
            child: const Text('Yes'),
            onPressed: () {
              // Implement your logic to override the profile here
              Navigator.of(context).pop(); // Close the dialog
              // Optionally close the bottom sheet as well if necessary
               Navigator.of(context).pop();

              // Optionally show a SnackBar if needed
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: const Text('Profile overridden successfully.'),
                  duration: const Duration(seconds: 3),
                ),
              );
            },
          ),
        ],
      );
    },
  );
}


}
