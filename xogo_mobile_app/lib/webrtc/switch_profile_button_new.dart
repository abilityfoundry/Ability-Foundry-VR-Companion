import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:xogo_mobile_app/game_data.dart';
import 'package:xogo_mobile_app/tcp_client_helper.dart';
import 'package:xogo_mobile_app/theme/aa_widgets.dart';

class SwitchProfileButtonNew extends StatefulWidget {
  const SwitchProfileButtonNew({super.key});

  @override
  State<SwitchProfileButtonNew> createState() => _SwitchProfileButtonNewState();
}

class _SwitchProfileButtonNewState extends State<SwitchProfileButtonNew> {
  void _switchProfile(
      BuildContext context, String profile, TcpClientHelper tcpClient) {
    // The picker sheet has already closed itself.
    tcpClient.sendProfileSwitchCommand(profile);
  }

  void _confirmProfileSwitch(
      BuildContext context, String profile, TcpClientHelper tcpClient) {
    showCupertinoDialog(
      context: context,
      builder: (BuildContext context) {
        return CupertinoAlertDialog(
          title: Text('Confirm Profile Switch'),
          content:
              Text('Are you sure you want to switch to profile "$profile"?'),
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

    return AaPillButton(
      label: 'Switch',
      icon: CupertinoIcons.person_2,
      // With no profiles the sheet would open empty.
      onPressed: gameData.profiles.isEmpty
          ? null
          : () => showAaPickerSheet(
                context: context,
                items: gameData.profiles,
                selected: gameData.currentProfile,
                onPick: (profile) =>
                    _confirmProfileSwitch(context, profile, tcpClient),
              ),
    );
  }
}
