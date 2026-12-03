import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/widgets.dart';
import 'package:flutter_webrtc/flutter_webrtc.dart';
import 'package:xogo_mobile_app/api/caretaker_api.dart';
import 'package:xogo_mobile_app/local_remote_test.dart';
import 'package:xogo_mobile_app/game_data.dart';

class TcpClientHelper {
  static const int defaultPort = 8052;
  static const int maxReconnectCount = 5;
  static const int reconnectDelay =
      5; // Delay in seconds before attempting to reconnect
  final List<int> _incomingDataBuffer = [];
  Socket? _socket;
  Function(Map<String, dynamic>) onDataReceived;
  bool _isReconnecting = false;
  String? _address;
  int _port = defaultPort;
  BuildContext? _context;
  GameData gameData;
  //bool _isDisposing = false;

  TcpClientHelper(this.onDataReceived, this.gameData);

  Future<void>? connect(String address, BuildContext context,
      {int port = defaultPort}) {
    _address = address;
    _port = port;
    _context = context;

    // Dispose of existing socket if it's connected or in an error state
    if (_socket != null) {
      _socket?.destroy();
      _socket = null;
    }

    return _connect(address, port, context);
  }

  Future<void> _connect(String address, int port, BuildContext context) async {
    Future<Socket> tryConnect() async {
      SocketException? error;
      gameData.updateConnectStatus(ConnectionTriState.connecting);
      // try to connect to a socket with retries on socket errors.
      for (int reconnectCount = 0;
          reconnectCount < maxReconnectCount;
          reconnectCount++) {
        try {
          return await Socket.connect(address, port);
        } on SocketException catch (e) {
          debugPrint("Retry on failure to connect to socket because $e. ");
          error = e;
          await Future.delayed(Duration(seconds: reconnectDelay));
        } catch (e) {
          debugPrint("Unexpected error $e");
          rethrow;
        }
      }
      gameData.updateConnectStatus(ConnectionTriState.idle);
      throw Exception("Connection cannot be established because $error");
    }

    var socket = await tryConnect();
    debugPrint("My socket: ${socket.address}/${socket.port}");
    debugPrint('Connected to: ${socket.remoteAddress.address}:${socket.remotePort}');

    // The headset takes no commands, and sends nothing, until it has checked
    // this ticket with the API.
    final String ticket;
    try {
      ticket = kLocalRemoteTest
          ? kLocalRemoteTestTicket
          : await CaretakerApi.instance.createRemoteTicket();
    } catch (e) {
      debugPrint("Couldn't get a remote ticket: $e");
      socket.destroy();
      gameData.updateConnectStatus(ConnectionTriState.idle);
      rethrow;
    }
    socket.write('${jsonEncode({"command": "hello", "ticket": ticket})}\n');
    gameData.updateConnectStatus(ConnectionTriState.connected);

    socket.listen(
      dataHandler,
      onError: errorHandler,
      onDone: doneHandler,
      cancelOnError: false,
    );

    _socket = socket;
  }

  void dataHandler(Uint8List data) {
    //if (_isDisposing) return;

    _incomingDataBuffer.addAll(data);
    int offset = 0;

    while (true) {
      if (_incomingDataBuffer.length - offset < 4) {
        // Not enough data to read the length
        break;
      }

      // Read the length (first 4 bytes)
      ByteData byteData =
          ByteData.sublistView(Uint8List.fromList(_incomingDataBuffer), offset);
      int messageLength = byteData.getInt32(0, Endian.big);

      if (_incomingDataBuffer.length - offset < 4 + messageLength) {
        // Not enough data to read the full message
        break;
      }

      // Extract the message bytes
      List<int> messageBytes =
          _incomingDataBuffer.sublist(offset + 4, offset + 4 + messageLength);

      // Convert the message bytes to a string
      String messageString = utf8.decode(messageBytes);

      try {
        var parsedMessage = jsonDecode(messageString) as Map<String, dynamic>;
        onDataReceived(parsedMessage);
      } catch (e) {
        debugPrint("Error parsing incoming data: $e");
      }

      offset += 4 + messageLength;

      // If we've processed all data, reset the buffer
      if (offset == _incomingDataBuffer.length) {
        _incomingDataBuffer.clear();
        offset = 0;
        break;
      }
    }

    // If there is unprocessed data, remove the processed part
    if (offset > 0) {
      _incomingDataBuffer.removeRange(0, offset);
    }
  }

  void errorHandler(Object error, StackTrace trace) {
    //if (_isDisposing) return;
    debugPrint("Error: $error");
    gameData.updateConnectStatus(ConnectionTriState.idle);

    // Close and clean up the socket
    _socket?.destroy();
    _socket = null;

    attemptReconnect();
  }

  void doneHandler() {
    //if (_isDisposing) return;
    debugPrint("Connection has been terminated.");
    gameData.updateConnectStatus(ConnectionTriState.idle);

    // Close and clean up the socket
    _socket?.destroy();
    _socket = null;

    //attemptReconnect();
  }

  void attemptReconnect() async {
    if (_isReconnecting || _address == null || _context == null) return;
    _isReconnecting = true;

    debugPrint("Attempting to reconnect...");
    gameData.updateConnectStatus(ConnectionTriState.connecting);

    for (int attempt = 0; attempt < maxReconnectCount; attempt++) {
      try {
        await _connect(_address!, _port, _context!);
        debugPrint("Reconnected successfully.");
        gameData.updateConnectStatus(ConnectionTriState.connected);
        _isReconnecting = false;
        return;
      } catch (e) {
        debugPrint("Reconnection attempt $attempt failed: $e");
        await Future.delayed(Duration(seconds: reconnectDelay));
      }
    }

    debugPrint("Failed to reconnect after $maxReconnectCount attempts.");
    gameData.updateConnectStatus(ConnectionTriState.idle);
    _isReconnecting = false;
  }

  void send(String message) {
    try {
      final delimitedMessage = '$message\n';
      _socket!.write(delimitedMessage);
      debugPrint('TCP server sent message: $delimitedMessage');
    } catch (e) {
      debugPrint("Error sending message: $e , $message");
    }
  }

  void sendKeyboardInput(String text) {
    String json = jsonEncode({"command": "keyboard_input", "text": text});
    send(json);
  }

  void sendStartRTCSteamCommand(String text) {
    String json = jsonEncode({"command": "start_rtc", "text": text});
    send(json);
  }

  void sendGameSwitchCommand(String gameId) {
    String json = jsonEncode({"command": "switch_game", "game_id": gameId});
    send(json);
  }

  void sendProfileSwitchCommand(String profileName) {
    String json =
        jsonEncode({"command": "switch_profile", "profile_name": profileName});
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
    String json =
        jsonEncode({"command": "create_profile", "profile_name": profileName});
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

  void sendSubmitEmailCommand() {
    send(jsonEncode({"command": "submit_email"}));
  }

  void sendSDPAnswer(String sdp) {
    String json = jsonEncode({
      'command': 'answer',
      'sdp': sdp,
      'sdpMid': null,
      'sdpMLineIndex': null,
    });
    send(json);
  }

  void sendIceCandidate(RTCIceCandidate candidate) {
    String json = jsonEncode({
      'command': 'candidate',
      'candidate': jsonEncode({
        'candidate': candidate.candidate,
        'sdpMid': candidate.sdpMid,
        'sdpMLineIndex': candidate.sdpMLineIndex,
      }),
    });
    send(json);
  }

  void sendControlCommand(String game, String control) {
    // This method sends a control command to the server
    String command = jsonEncode(
        {"command": "control_action", "game": game, "control": control});
    try {
      _socket!.write("$command\n");
      debugPrint("Command sent: $command");
    } catch (e) {
      debugPrint("Error sending control command: $e");
    }
  }

  void disconnect() {
    //_isDisposing = true;
    _socket?.destroy();
    _socket = null;
  }

  void dispose() {
    //_isDisposing = true;
    _socket?.destroy();
    _socket = null; // Nullify the socket
  }
}
