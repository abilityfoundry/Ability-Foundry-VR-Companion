import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:xogo_mobile_app/game_data.dart';

class PopupIconButton extends StatefulWidget {
  const PopupIconButton({super.key});

  @override
  _PopupIconButtonState createState() => _PopupIconButtonState();
}

class _PopupIconButtonState extends State<PopupIconButton> {
  OverlayEntry? _overlayEntry;

  void _showOverlay(BuildContext context) {
    _overlayEntry = _createOverlayEntry(context);
    Overlay.of(context)?.insert(_overlayEntry!);
  }

  void _removeOverlay() {
    _overlayEntry?.remove();
    _overlayEntry = null;
  }

void _confirmGameChange(BuildContext context, GameData gameData, String selectedGame) {
  _removeOverlay();  // Move the overlay removal here, before the dialog
  
  showDialog(
    context: context,
    builder: (BuildContext context) {
      return AlertDialog(
        title: Text('Confirm Game Switch'),
        content: Text('Are you sure you want to switch to "$selectedGame"?'),
        actions: <Widget>[
          TextButton(
            child: Text('Cancel'),
            onPressed: () {
              Navigator.of(context).pop();  // Close the dialog only
            },
          ),
          TextButton(
            child: Text('Confirm'),
            onPressed: () {
              Navigator.of(context).pop();  // Close the dialog
              gameData.updateCurrentGame(selectedGame);  // Update the game
            },
          ),
        ],
      );
    },
  );
}


  OverlayEntry _createOverlayEntry(BuildContext context) {
    RenderBox renderBox = context.findRenderObject() as RenderBox;
    var gameData = Provider.of<GameData>(context, listen: false);  // Access GameData

    return OverlayEntry(
      builder: (context) => Container(
        color: Color.fromARGB(180, 0, 0, 0),
        child: GestureDetector(
          onTap: _removeOverlay,
          behavior: HitTestBehavior.opaque,
          child: Stack(
            children: [
              Positioned(
                left: (MediaQuery.of(context).size.width - (renderBox.size.width + 300)) / 2,
                top: (MediaQuery.of(context).size.height - 400) / 2,
                width: renderBox.size.width + 300,
                height: 400,
                child: Material(
                  elevation: 8.0,
                  borderRadius: BorderRadius.circular(12),
                  child: GridView.count(
                    crossAxisCount: 2,
                    childAspectRatio: 3 / 2,
                    mainAxisSpacing: 8,
                    crossAxisSpacing: 8,
                    padding: EdgeInsets.all(10),
                    children: List.generate(gameData.games.length, (index) {
                      return GestureDetector(
                        onTap: () => _confirmGameChange(context, gameData, gameData.games[index]),
                        child: Container(
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: Colors.grey[300]!),
                          ),
                          child: Text('Game ${index + 1}', style: TextStyle(color: Colors.black)),
                        ),
                      );
                    }),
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
    return IconButton(
      icon: Icon(Icons.widgets),
      onPressed: () => _showOverlay(context),
    );
  }

  @override
  void dispose() {
    _removeOverlay();
    super.dispose();
  }
}
