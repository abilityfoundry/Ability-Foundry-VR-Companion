import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:xogo_mobile_app/game_data.dart';
import 'package:xogo_mobile_app/tcp_client_helper.dart';

class SwitchProfileButtonNew extends StatefulWidget {
  const SwitchProfileButtonNew({Key? key}) : super(key: key);

  @override
  _SwitchProfileButtonNewState createState() => _SwitchProfileButtonNewState();
}

class _SwitchProfileButtonNewState extends State<SwitchProfileButtonNew> {
  void _switchProfile(
      BuildContext context, String profile, TcpClientHelper tcpClient) {
    Navigator.of(context).pop(); // Close the modal popup
    tcpClient.sendProfileSwitchCommand(profile);
  }

  void _confirmProfileSwitch(
      BuildContext context, String profile, TcpClientHelper tcpClient) {
    showCupertinoDialog(
      context: context,
      builder: (BuildContext context) {
        return CupertinoAlertDialog(
          title: Text('Confirm Profile Switch'),
          content: Text('Are you sure you want to switch to profile "$profile"?'),
          actions: <Widget>[
            CupertinoDialogAction(
              child: Text('Cancel'),
              onPressed: () {
                Navigator.of(context).pop(); // Close the dialog
              },
            ),
            CupertinoDialogAction(
              child: Text('Confirm'),
              onPressed: () {
                Navigator.of(context).pop(); // Close the dialog
                _switchProfile(context, profile, tcpClient);
              },
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final gameData = Provider.of<GameData>(context);
    final tcpClient = Provider.of<TcpClientHelper>(context, listen: false);

    return OutlinedButton.icon(
      onPressed: () => showCupertinoModalPopup<void>(
        context: context,
        builder: (BuildContext context) {
          final profiles = gameData.profiles;
          final currentProfile = gameData.currentProfile;

          return Container(
            height: MediaQuery.of(context).size.height * 0.5,
            color: CupertinoColors.systemBackground.resolveFrom(context),
            child: Container(
              color: const Color.fromARGB(255, 225, 245, 254),
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(vertical: 20),
                itemCount: profiles.length,
                itemBuilder: (context, index) {
                  final profile = profiles[index];
                  final isCurrentProfile = profile == currentProfile;
                  return Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 10),
                    child: CupertinoButton(
                      color: isCurrentProfile
                          ? CupertinoColors.systemGrey
                          : CupertinoColors.activeBlue,
                      disabledColor: CupertinoColors.systemGrey4,
                      pressedOpacity: 0.8,
                      borderRadius: BorderRadius.circular(8.0),
                      onPressed: isCurrentProfile
                          ? null
                          : () =>
                              _confirmProfileSwitch(context, profile, tcpClient),
                      child: Text(
                        profile,
                        style: const TextStyle(
                          color: CupertinoColors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          );
        },
      ),
      icon: const Icon(Icons.switch_account_outlined),
      label: const Text(
        'Switch',
        style: TextStyle(fontSize: 14),
      ),
      style: OutlinedButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 0),
        foregroundColor: const Color.fromARGB(255, 42, 42, 42),
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        side: const BorderSide(color: Colors.black),
      ),
    );
  }
}
