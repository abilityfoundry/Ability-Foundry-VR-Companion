import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:xogo_mobile_app/game_data.dart';
import 'package:xogo_mobile_app/tcp_client_helper.dart';

class CustomKeyboard extends StatefulWidget {
  final TcpClientHelper tcpClient;

  CustomKeyboard({super.key, required this.tcpClient});

  @override
  _CustomKeyboardState createState() => _CustomKeyboardState();
}

class _CustomKeyboardState extends State<CustomKeyboard> {
  TextEditingController _controller = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('Custom Keyboard'),
      content: TextField(
        controller: _controller,
        onChanged: (value) {
          print("keyboard input: $value");
          widget.tcpClient.sendKeyboardInput(value);
        },
        decoration: InputDecoration(hintText: 'Enter Text'),
      ),
      actions: [
        TextButton(
          onPressed: () {
            Navigator.of(context).pop();
          },
          child: Text('Close'),
        ),
      ],
    );
  }
}
