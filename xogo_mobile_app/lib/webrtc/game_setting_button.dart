import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:xogo_mobile_app/game_data.dart';
import 'package:xogo_mobile_app/tcp_client_helper.dart';
import 'package:xogo_mobile_app/theme/aa_widgets.dart';

/// Opens the list of games on the headset; picking one asks before switching.
class GameSettingButton extends StatelessWidget {
  const GameSettingButton({super.key});

  static void showPicker(BuildContext context) {
    final GameData gameData = Provider.of<GameData>(context, listen: false);
    showAaPickerSheet(
      context: context,
      items: gameData.games,
      selected: gameData.currentPlaying,
      selectedNote: 'Currently Playing',
      onPick: (game) => _confirmGameChange(context, game),
    );
  }

  static void _confirmGameChange(BuildContext context, String selectedGame) {
    final tcpClient = Provider.of<TcpClientHelper>(context, listen: false);
    showCupertinoDialog<void>(
      context: context,
      builder: (BuildContext dialogContext) {
        return CupertinoAlertDialog(
          title: const Text('Confirm Game Switch'),
          content: Text('Are you sure you want to switch to "$selectedGame"?'),
          actions: <CupertinoDialogAction>[
            CupertinoDialogAction(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Cancel'),
            ),
            CupertinoDialogAction(
              isDefaultAction: true,
              child: const Text('Confirm'),
              onPressed: () {
                Navigator.of(dialogContext).pop();
                tcpClient.sendGameSwitchCommand(selectedGame);
              },
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final GameData gameData = Provider.of<GameData>(context);
    return AaPillButton(
      label: 'Game setting',
      icon: CupertinoIcons.square_grid_2x2,
      // The player has to finish calibrating first.
      onPressed: gameData.canSwitchGame ? () => showPicker(context) : null,
    );
  }
}
