import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:xogo_mobile_app/tcp_client_helper.dart';  // Assuming TcpClientHelper is in this package

class BottomSheetSaveUpdated extends StatelessWidget {
  final TcpClientHelper tcpClient;
  const BottomSheetSaveUpdated({super.key, required this.tcpClient});

   @override
  Widget build(BuildContext context) {
    return CupertinoButton(
      child: const Icon(CupertinoIcons.square_arrow_down, color: Colors.black,),
      onPressed: () {
        showCupertinoModalPopup<void>(
          context: context,
          builder: (BuildContext context) {
            return Container(
              height: 400,
              color: CupertinoColors.systemBackground.resolveFrom(context),
              child: Column(
                children: [
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 20.0),
                    child: Material(
                      child: Text(
                        'Save This Profile',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black),
                      ),
                    ),
                  ),
                  Expanded(
                    child: SingleChildScrollView(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          _buildButton(
                            context: context,
                            text: 'Save',
                            onPressed: () => _showOverrideConfirmDialog(context),
                          ),
                          _buildButton(
                            context: context,
                            text: 'Create New Profile',
                            onPressed: () => _showCreateProfileDialog(context, context),
                          ),
                          _buildButton(
                            context: context,
                            text: 'Recalibrate',
                            onPressed: () => _showRecalibrateConfirmDialog(context),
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


  Widget _buildButton({required BuildContext context, required String text, required VoidCallback onPressed}) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
      child: SizedBox(
        width: double.infinity, // Make the button take the full width of the container
        child: CupertinoButton(
          color: CupertinoColors.activeBlue,
          child: Text(text),
          onPressed: onPressed,
        ),
      ),
    );
  }
  void _showCreateProfileDialog(BuildContext rootContext, BuildContext dialogContext) {
    TextEditingController _profileNameController = TextEditingController();

    showCupertinoDialog(
      context: dialogContext,
      builder: (BuildContext context) {
        return CupertinoAlertDialog(
          title: const Text("Create New Profile"),
          content: CupertinoTextField(
            controller: _profileNameController,
            placeholder: "Enter profile name",
          ),
          actions: <Widget>[
            CupertinoDialogAction(
              child: const Text('Cancel'),
              isDestructiveAction: true,
              onPressed: () {
                Navigator.of(context).pop();  // Close the dialog
              },
            ),
            CupertinoDialogAction(
              child: const Text('Save'),
              onPressed: () {
                String profileName = _profileNameController.text;
                Navigator.of(context).pop(); // Close the dialog
                Navigator.of(rootContext).pop(); // Close the bottom sheet
                // Send profile name to the server
                tcpClient.sendProfileCreateCommand(profileName);
                // Optionally show a Cupertino-style snackbar equivalent
                showCupertinoDialog(
                  context: rootContext,
                  builder: (BuildContext context) {
                    return CupertinoAlertDialog(
                      title: Text('Profile saved'),
                      content: Text('Profile saved: $profileName'),
                      actions: [
                        CupertinoDialogAction(
                          child: Text('OK'),
                          onPressed: () => Navigator.of(context).pop(),
                        ),
                      ],
                    );
                  },
                );
              },
            ),
          ],
        );
      },
    );
  }

  void _showOverrideConfirmDialog(BuildContext context) {
    showCupertinoDialog(
      context: context,
      builder: (BuildContext context) {
        return CupertinoAlertDialog(
          title: const Text("Confirm Override"),
          content: const Text("Are you sure you want to override the current profile?"),
          actions: <Widget>[
            CupertinoDialogAction(
              child: const Text('Cancel'),
              isDestructiveAction: true,
              onPressed: () => Navigator.of(context).pop(),
            ),
            CupertinoDialogAction(
              child: const Text('Yes'),
              onPressed: () {
                Navigator.of(context).pop(); // Close the dialog
                // Send a command to override the profile
                tcpClient.sendOverrideProfileCommand();
                // Optionally show a Cupertino-style snackbar equivalent
                showCupertinoDialog(
                  context: context,
                  builder: (BuildContext context) {
                    return CupertinoAlertDialog(
                      title: Text('Profile overridden successfully.'),
                      actions: [
                        CupertinoDialogAction(
                          child: Text('OK'),
                          onPressed: () => Navigator.of(context).pop(),
                        ),
                      ],
                    );
                  },
                );
              },
            ),
          ],
        );
      },
    );
  }

  void _showRecalibrateConfirmDialog(BuildContext context) {
    showCupertinoDialog(
      context: context,
      builder: (BuildContext context) {
        return CupertinoAlertDialog(
          title: const Text("Confirm Recalibrate"),
          content: const Text("Are you sure you want to start recalibration?"),
          actions: <Widget>[
            CupertinoDialogAction(
              child: const Text('Cancel'),
              onPressed: () => Navigator.of(context).pop(),
              isDestructiveAction: true,
            ),
            CupertinoDialogAction(
              child: const Text('Yes'),
              isDefaultAction: true,
              onPressed: () {
                Navigator.of(context).pop(); // Close the dialog
                // Send a command to override the profile
                tcpClient.sendRecalibrateCommand();
                // Optionally show a Cupertino-style snackbar equivalent
                showCupertinoDialog(
                  context: context,
                  builder: (BuildContext context) {
                    return CupertinoAlertDialog(
                      title: Text('Recalibrated successfully.'),
                      actions: [
                        CupertinoDialogAction(
                          child: Text('OK'),
                          onPressed: () => Navigator.of(context).pop(),
                        ),
                      ],
                    );
                  },
                );
              },
            ),
          ],
        );
      },
    );
  }
}
