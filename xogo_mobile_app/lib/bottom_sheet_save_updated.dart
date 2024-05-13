import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:xogo_mobile_app/tcp_client_helper.dart';  // Assuming TcpClientHelper is in this package

class BottomSheetSaveUpdated extends StatelessWidget {

  final TcpClientHelper tcpClient;
  const BottomSheetSaveUpdated({super.key, required this.tcpClient});

  @override
  Widget build(BuildContext context) {
    return IconButton(
      icon: const Icon(Icons.save_as),
      onPressed: () {
        showModalBottomSheet<void>(
          context: context,
          builder: (BuildContext context) {
            return Container(
              height: 400,
              color: const Color.fromARGB(255, 225, 245, 254),
              child: Column(
                children: [
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 20.0),
                    child: Text('Save This Profile', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  ),
                  SizedBox(
                    width: 500,
                    height: 330,
                    child: SingleChildScrollView(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 30),
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.blueAccent,
                                foregroundColor: Colors.white,
                                minimumSize: const Size.fromHeight(40),
                              ),
                              child: const Text('Save'),
                              onPressed: () => _showOverrideConfirmDialog(context),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.blueAccent,
                                foregroundColor: Colors.white,
                                minimumSize: const Size.fromHeight(40),
                              ),
                              child: const Text('Create New Profile'),
                              onPressed: () => _showCreateProfileDialog(context, context),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.blueAccent,
                                foregroundColor: Colors.white,
                                minimumSize: const Size.fromHeight(40),
                              ),
                              child: const Text('Recalibrate'),
                              onPressed: () => _showRecalibrateConfirmDialog(context),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            );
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
                Navigator.of(context).pop();  // Close the dialog
                Navigator.of(rootContext).pop();  // Close the bottom sheet
              },
            ),
            TextButton(
              child: const Text('Save'),
              onPressed: () {
                String profileName = _profileNameController.text;
                Navigator.of(context).pop(); // Close the dialog
                Navigator.of(rootContext).pop(); // Close the bottom sheet
                // Send profile name to the server
                tcpClient.sendProfileCreateCommand(profileName);
                // Provider.of<TcpClientHelper>(rootContext, listen: false)
                //   .sendProfileCreateCommand(profileName);
                // Optionally show a SnackBar
                ScaffoldMessenger.of(rootContext).showSnackBar(
                  SnackBar(
                    content: Text('Profile saved: $profileName'),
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
                Navigator.of(context).pop(); // Close the dialog
                // Send a command to override the profile
                tcpClient.sendOverrideProfileCommand();
                //Provider.of<TcpClientHelper>(context, listen: false).sendOverrideProfileCommand();
                // Optionally show a SnackBar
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

    void _showRecalibrateConfirmDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text("Confirm Recalibrate"),
          content: const Text("Are you sure you want to stare recalibration?"),
          actions: <Widget>[
            TextButton(
              child: const Text('Cancel'),
              onPressed: () => Navigator.of(context).pop(),
            ),
            TextButton(
              child: const Text('Yes'),
              onPressed: () {
                Navigator.of(context).pop(); // Close the dialog
                // Send a command to override the profile
                tcpClient.sendRecalibrateCommand();
                //Provider.of<TcpClientHelper>(context, listen: false).sendRecalibrateCommand();
                // Optionally show a SnackBar
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: const Text('Recalibrated successfully.'),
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
