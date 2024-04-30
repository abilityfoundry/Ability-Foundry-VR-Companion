import 'package:flutter/material.dart';

class ExpandableIconButton extends StatefulWidget {
  const ExpandableIconButton({super.key});

  @override
  _ExpandableIconButtonState createState() => _ExpandableIconButtonState();
}

class _ExpandableIconButtonState extends State<ExpandableIconButton> {
  bool _isExpanded = false;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topCenter,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          IconButton(
            icon: Icon(Icons.widgets),
            onPressed: () {
              setState(() {
                _isExpanded = !_isExpanded;
              });
            },
          ),
          AnimatedContainer(
  duration: Duration(milliseconds: 500),
  curve: Curves.fastOutSlowIn,
  height: _isExpanded ? 200 : 0,
  width: double.infinity,  // Ensure it takes the full width available
  child: SingleChildScrollView(
    child: Container(
      constraints: BoxConstraints(
        maxHeight: 200,  // Or whatever maximum height you deem appropriate
      ),
      child: ListView.builder(
        shrinkWrap: true,  // Important to handle the intrinsic height of the ListView
        itemCount: 5,
        itemBuilder: (context, index) => ListTile(
          title: Text('Item ${index + 1}'),
        ),
      ),
    ),
  ),
),

        ],
      ),
    );
  }
}
