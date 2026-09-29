import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class CustomizeAACSelectionOverlay extends StatelessWidget {
  final OverlayEntry overlayEntry;

  const CustomizeAACSelectionOverlay({super.key, required this.overlayEntry});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        overlayEntry.remove();
      },
      child: Container(
        color: Color.fromARGB(180, 0, 0, 0),
        child: Center(
          child: Material(
            elevation: 8.0,
            borderRadius: BorderRadius.circular(12),
            child: CupertinoPopupSurface(
              child: Container(
                width: 300, // Increased width for larger overlay
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Text(
                        'Customize AAC Selection',
                        style: TextStyle(fontSize: 18),
                      ),
                    ),
                    _buildOptionButton(context, 'Food & Drink'),
                    _buildOptionButton(context, 'Medication'),
                    _buildOptionButton(context, 'Play'),
                    _buildOptionButton(context, 'Personal Care'),
                    _buildOptionButton(context, 'Environment'),
                    Padding(
                      padding: const EdgeInsets.all(20.0),
                      child: _buildOptionButton(context, 'Add New', isAddNew: true),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildOptionButton(BuildContext context, String title, {bool isAddNew = false}) {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: SizedBox(
        width: 250, // Increased width for the buttons
        height: 50,
        child: CupertinoButton(
          borderRadius: BorderRadius.circular(8.0),
          color: isAddNew ? CupertinoColors.systemGrey : CupertinoColors.white,
          onPressed: () {
            // Handle option button action
          },
          child: Text(title, style: TextStyle(fontSize: 15 ,color: isAddNew ? CupertinoColors.white : CupertinoColors.black)),
        ),
      ),
    );
  }
}
