import 'dart:convert';
import 'dart:io';

import 'package:flutter/src/widgets/framework.dart';
import 'package:provider/provider.dart';
import 'package:xogo_mobile_app/game_data.dart';

class TcpClientHelper {
  static const int defaultPort = 8052;

  late Socket _socket;
  final _decoder = Utf8Decoder();
  final Function(Map<String, dynamic>, BuildContext) onDataReceived;

  TcpClientHelper(this.onDataReceived);


  Future<void> connect(String address, BuildContext context, {int port = defaultPort}) async {
    try {
      print('Connected to: ${_socket.remoteAddress.address}:${_socket.remotePort}');

      _socket.listen(
        (data) => dataHandler(data, context),
        onError: errorHandler,
        onDone: doneHandler,
        cancelOnError: false
      );
    } on SocketException catch (e) {
      print("Socket Error: $e");
    } catch (e) {
      print("General Error: $e");
    }
  }

  void dataHandler(List<int> data, BuildContext context) {
    String receivedData = _decoder.convert(data).trim();
    try {
      var message = jsonDecode(receivedData) as Map<String, dynamic>;
      onDataReceived(message, context); // Call the callback with context
    } catch (e) {
      print("Error parsing incoming data: $e");
    }
  }


  void errorHandler(error, StackTrace trace) {
    print("Error: $error");
  }

  void doneHandler() {
    _socket.destroy();
    print("Connection has terminated.");
  }

  void send(String message) {
    try {
      _socket.write('$message\n');
    } catch (e) {
      print("Error sending message: $e");
    }
  }

  void sendGameSwitchCommand(String gameId) {
    String json = jsonEncode({"command": "switch_game", "game_id": gameId});
    send(json);
  }

  void sendProfileSwitchCommand(String profileName) {
    String json = jsonEncode({"command": "switch_profile", "profile_name": profileName});
    send(json);
  }

   void sendOverrideProfileCommand() {
    String json = jsonEncode({"command": "override_profile"});
    send(json);
  }

  void sendRecalibrateCommand() {
    String json = jsonEncode({"command": "recalibrate"});
    send(json);
  }

  
  

  void sendProfileCreateCommand(String profileName) {
    String json = jsonEncode({"command": "create_profile", "profile_name": profileName});
    send(json);
  }

   void sendPauseCommand() {
    send(jsonEncode({"command": "pause_game"}));
  }

  void sendRecenterCommand() {
    send(jsonEncode({"command": "recenter_game"}));
  }

  void sendExitCommand() {
    send(jsonEncode({"command": "exit_game"}));
  }

  void sendControlCommand(String game, String control) {
    // This method sends a control command to the server
    String command = jsonEncode({
      "command": "control_action",
      "game": game,
      "control": control
    });
    try {
      _socket.write(command + "\n");
      print("Command sent: $command");
    } catch (e) {
      print("Error sending control command: $e");
    }
  }

  void dispose() {
    if (_socket != null) {
      _socket.close();
    }
  }
}
