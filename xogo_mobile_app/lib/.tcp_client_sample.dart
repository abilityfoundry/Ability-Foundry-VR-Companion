import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:xogo_mobile_app/game_data.dart';

class TCPClientPage extends StatefulWidget {
  @override
  _TCPClientPageState createState() => _TCPClientPageState();
}

class _TCPClientPageState extends State<TCPClientPage> {
  TextEditingController _messageController = TextEditingController();
  List<String> messages = [];
  Socket? _socket;

  @override
  void initState() {
    super.initState();
    _connectToServer();
  }

  void _connectToServer() async {
    try {
      _socket = await Socket.connect(
          '10.0.0.115', 8052); // Use your server IP and port
      _socket!.listen((List<int> data) {
        setState(() {
          messages.add(String.fromCharCodes(data).trim());
        });
      }, onError: (error) {
        print('Error: $error');
        _socket!.close();
      });
    } catch (e) {
      print("Could not connect to the server: $e");
    }
  }

  void _sendMessage() {
    if (_socket != null && _messageController.text.isNotEmpty) {
      try {
        _socket!.write(_messageController.text + '\n');
        _messageController.clear();
      } catch (e) {
        print("Error sending message: $e");
        // Handle the socket being closed or any other errors
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('TCP Client'),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          ElevatedButton(
            onPressed: () {
              final gameData = Provider.of<GameData>(context, listen: false);
              gameData.updateCurrentGame("New Current Game");
            },
            child: Text('Update Current Game'),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: messages.length,
              itemBuilder: (context, index) {
                return ListTile(
                  title: Text(messages[index]),
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _messageController,
                    decoration: InputDecoration(
                      labelText: 'Send a message',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                IconButton(
                  icon: Icon(Icons.send),
                  onPressed: _sendMessage,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _socket?.close();
    super.dispose();
  }
}
