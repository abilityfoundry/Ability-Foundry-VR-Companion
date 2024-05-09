import 'dart:convert';
import 'dart:io';

class TcpClientHelper {
  late Socket _socket;
  final _decoder = Utf8Decoder();

  Future<void> connect(String address, int port) async {
    try {
      _socket = await Socket.connect(address, port);
      print('Connected to: ${_socket.remoteAddress.address}:${_socket.remotePort}');

      _socket.listen(
        (data) => dataHandler(data),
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

  void dataHandler(List<int> data) {
    String receivedData = _decoder.convert(data).trim();
    var message = jsonDecode(receivedData);
    print("Received data: $message");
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

   void sendPauseCommand() {
    send(jsonEncode({"command": "pause_game"}));
  }

  void sendRecenterCommand() {
    send(jsonEncode({"command": "recenter_game"}));
  }

  void sendExitCommand() {
    send(jsonEncode({"command": "exit_game"}));
  }

  void dispose() {
    if (_socket != null) {
      _socket.close();
    }
  }
}
