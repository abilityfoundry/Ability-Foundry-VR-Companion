import 'package:flutter/material.dart';

class PopupIconButton extends StatefulWidget {
  const PopupIconButton({super.key});

  @override
  _PopupIconButtonState createState() => _PopupIconButtonState();
}

class _PopupIconButtonState extends State<PopupIconButton> {
  OverlayEntry? _overlayEntry;

  void _showOverlay(BuildContext context) {
    _overlayEntry = _createOverlayEntry(context);
    Overlay.of(context).insert(_overlayEntry!);
  }

  void _removeOverlay() {
    _overlayEntry?.remove();
    _overlayEntry = null;
  }

  OverlayEntry _createOverlayEntry(BuildContext context) {
    RenderBox renderBox = context.findRenderObject() as RenderBox;
    var size = renderBox.size;
    var offset = renderBox.localToGlobal(Offset.zero);

    return OverlayEntry(
      builder: (context) => Container(
        color: Color.fromARGB(180, 0, 0, 0), // More opaque background
        child: GestureDetector(
          onTap: _removeOverlay, // Set the tap event on the container, outside the grid
          behavior: HitTestBehavior.opaque,
          child: Stack(
            children: [
              Positioned(
                left: (MediaQuery.of(context).size.width - (size.width + 300)) / 2,
                top: (MediaQuery.of(context).size.height - 400) / 2,
                width: size.width + 300,
                height: 400,
                child: GestureDetector(
                  // Prevent taps on the grid from propagating to the container
                  onTap: () {},
                  child: Material(
                    elevation: 8.0, // Higher elevation for better shadow
                    borderRadius: BorderRadius.circular(12), // Rounded corners for Material
                    child: GridView.count(
                      crossAxisCount: 2,
                      childAspectRatio: 3 / 2,
                      mainAxisSpacing: 8, // Space between rows
                      crossAxisSpacing: 8, // Space between columns
                      padding: EdgeInsets.all(10), // Padding inside the grid
                      children: List.generate(14, (index) {
                        return Container(
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(8), // Rounded corners for grid items
                            border: Border.all(color: Colors.grey[300]!),
                          ),
                          child: Text('Game ${index + 1}', style: TextStyle(color: Colors.black)),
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
