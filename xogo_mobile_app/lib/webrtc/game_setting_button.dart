import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:xogo_mobile_app/game_data.dart';
import 'package:xogo_mobile_app/tcp_client_helper.dart'; // Import the TCP client

class GameSettingButton extends StatefulWidget {
// Dependency injection of the TCP client

  const GameSettingButton({super.key});

  @override
  State<GameSettingButton> createState() => _GameSettingButtonState();
}

class _GameSettingButtonState extends State<GameSettingButton> {
  OverlayEntry? _overlayEntry;

  void _showOverlay(BuildContext context) {
    _overlayEntry = _createOverlayEntry(context);
    Overlay.of(context).insert(_overlayEntry!);
  }

  void _removeOverlay() {
    _overlayEntry?.remove();
    _overlayEntry = null;
  }

  void _confirmGameChange(
      BuildContext context, GameData gameData, String selectedGame) {
    _removeOverlay(); // Remove the overlay before showing the dialog
    final tcpClient = Provider.of<TcpClientHelper>(context, listen: false);
    showCupertinoDialog(
      context: context,
      builder: (BuildContext context) {
        return CupertinoAlertDialog(
          title: Text('Confirm Game Switch'),
          content: Text('Are you sure you want to switch to "$selectedGame"?'),
          actions: <CupertinoDialogAction>[
            CupertinoDialogAction(
              isDestructiveAction: true,
              onPressed: () => Navigator.of(context).pop(),
              child: Text('Cancel'),
            ),
            CupertinoDialogAction(
              child: Text('Confirm'),
              onPressed: () {
                Navigator.of(context).pop();
                //gameData.updateCurrentGame(selectedGame);  // Update the game
                tcpClient
                    .sendGameSwitchCommand(selectedGame); // Send TCP message
              },
            ),
          ],
        );
      },
    );
  }

  OverlayEntry _createOverlayEntry(BuildContext context) {
    RenderBox renderBox = context.findRenderObject() as RenderBox;
    var gameData =
        Provider.of<GameData>(context, listen: false); // Access GameData

    return OverlayEntry(
      builder: (context) => Container(
        color: Color.fromARGB(180, 0, 0, 0),
        child: GestureDetector(
          onTap: _removeOverlay,
          behavior: HitTestBehavior.opaque,
          child: Stack(
            children: [
              Positioned(
                left: (MediaQuery.of(context).size.width -
                        (renderBox.size.width + 300)) /
                    2,
                top: (MediaQuery.of(context).size.height - 400) / 2,
                width: renderBox.size.width + 300,
                height: 400,
                child: Material(
                  elevation: 8.0,
                  borderRadius: BorderRadius.circular(12),
                  child: CupertinoPopupSurface(
                    child: GridView.count(
                      crossAxisCount: 2,
                      childAspectRatio: 3 / 2,
                      mainAxisSpacing: 8,
                      crossAxisSpacing: 8,
                      padding: const EdgeInsets.all(10),
                      children: List.generate(gameData.games.length, (index) {
                        String game = gameData.games[index];
                        bool isCurrentGame = game == gameData.currentPlaying;
                        return Stack(
                          children: [
                            GestureDetector(
                              onTap: isCurrentGame
                                  ? null
                                  : () => _confirmGameChange(
                                      context, gameData, game),
                              child: Container(
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: CupertinoColors.white,
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(
                                      color: CupertinoColors.systemGrey3),
                                ),
                                child: Text(game,
                                    style: const TextStyle(
                                        color: CupertinoColors.black)),
                              ),
                            ),
                            if (isCurrentGame)
                              Positioned.fill(
                                child: Container(
                                  color: CupertinoColors.black.withValues(alpha: 0.5),
                                  child: const Center(
                                    child: Text(
                                      'Currently Playing',
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        color: CupertinoColors.white,
                                        fontSize: 20,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        );
                      }),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      onPressed: () {
         _showOverlay(context);
      },
      style: ElevatedButton.styleFrom(
        padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        backgroundColor: Colors.blue, // Button background color
        foregroundColor: Colors.white,
      ),
      child: const Text(
        'Game setting',
        style: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  @override
  void dispose() {
    _removeOverlay();
    super.dispose();
  }
}
