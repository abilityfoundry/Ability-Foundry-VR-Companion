import 'dart:ffi';
import 'dart:typed_data'; // Import this for Uint8List
import 'package:flutter/material.dart';
import 'package:msgpack_dart/msgpack_dart.dart' as msgpack;
import 'package:provider/provider.dart';
import 'package:xogo_mobile_app/custom_keyboard.dart';
import 'package:xogo_mobile_app/tcp_client_helper.dart';


enum ConnectionTriState {
  idle, connecting, connected;
}

class GameData extends ChangeNotifier {
  List<String> _detectedDevices = [];
  String? _selectedDevice;
  List<String> get detectedDevices => _detectedDevices;
  String? get selectedDevice => _selectedDevice;
  bool needKeyboard;

  ConnectionTriState connectStatus = ConnectionTriState.idle;

  List<String> games;
  List<List<String>> controls;
  String currentPlaying;
  List<String> profiles;
  String currentProfiles;
  Map<String, Map<String, String>> defaultBindings;
  Map<String, Map<String, String>> currentBindings;

  // Provide default values directly in the constructor
  GameData(
      {this.games = const ["Game 1", "Game 2", "Game 3"], // Default game list
      this.controls = const [["Jump", "Fire"], ["Stop", "Rain", "Fly"], ["Jump", "Fire", "Crouch"]],
      this.currentPlaying = "Game 2", // Default game currently playing
      this.profiles = const ["Ray", "Chee", "Sara", "Jim","Mij", "Aras", "Yar", "Eehc"],
      this.currentProfiles = "Ray",
      this.needKeyboard = true,
      Map<String, Map<String, String>>? defaultBindings,
      Map<String, Map<String, String>>? currentBindings,
      })
      : this.defaultBindings = defaultBindings ?? {
          "Game 1": {"Jump": "Space", "Fire": "Ctrl"},
          "Game 2": {"Stop": "Arrow Left", "Rain": "Arrow Right"},
          "Game 3": {"Jump": "Space", "Fire": "LMB", "Crouch": "Ctrl"}
        },
        this.currentBindings = currentBindings ?? {
          "Game 1": {"Jump": "A", "Fire": "D"},
          "Game 2": {"Stop": "Arrow Left", "Rain": "Arrow Right"},
          "Game 3": {"Jump": "Space", "Fire": "LMB", "Crouch": "Ctrl"}
        };


  void addDevice(String deviceName) {
    if (!_detectedDevices.contains(deviceName)) {
      _detectedDevices.add(deviceName);
      notifyListeners();
    }
  }

  void clearDevices() {
    _detectedDevices.clear();
    notifyListeners();
  }

  void selectDevice(String deviceName) {
    _selectedDevice = deviceName;
    notifyListeners();
  }

  void clearSelectedDevice() {
    _selectedDevice = null;
    notifyListeners();
  }

void toggleKeyboard(BuildContext context, TcpClientHelper tcpClient) {
    notifyListeners();
    if (needKeyboard) {
      showDialog(
        context: context,
        builder: (context) {
          return CustomKeyboard(
            tcpClient: tcpClient,
          );
        },
      );
    }
  }

  void updateCurrentGame(String game) {
    if (currentPlaying != game) {
      currentPlaying = game;
      notifyListeners(); // Ensure this is called to update listeners
    }
  }

  Map<String, String>? getCurrentBindings() {
    return currentBindings[currentPlaying];
  }


  void updateKeyBinding(String controlName, String newBinding) {
    if (currentBindings[currentPlaying] != null) {
      currentBindings[currentPlaying]!.update(controlName, (value) => newBinding,
          ifAbsent: () => newBinding);
      notifyListeners();  // Notify listeners to rebuild widgets that depend on GameData.
    }
  }

void updateFromMap(Map<String, dynamic> map) {
  // Update games list if it exists in the map
  if (map.containsKey('Games') && map['Games'] is List) {
    print("updated games");
    games = List<String>.from(map['Games']);
    print("I received the following GameData: $games");
  } else {
    print("Games key is missing or is not a List.");
  }

  if (map.containsKey('NeedKeyboard') && map['NeedKeyboard'] is bool) {
      print("need keyboard: ${map['NeedKeyboard']}");
    needKeyboard = map['NeedKeyboard'];
    print("I received the following keyboard need: $needKeyboard");
  } else {
    print("need for keyboard is missing or is not a bool.");
  }

  // Update current playing game if it exists in the map
  if (map.containsKey('CurrentPlaying') && map['CurrentPlaying'] is String) {
    print("updated CurrentPlaying");
    currentPlaying = map['CurrentPlaying'];
  } else {
    print("CurrentPlaying key is missing or is not a String.");
  }

  // Update profiles list if it exists in the map
  if (map.containsKey('Profiles') && map['Profiles'] is List) {
    print("updated Profiles");
    profiles = List<String>.from(map['Profiles']);
  } else {
    print("Profiles key is missing or is not a List.");
  }

  // Update current profile if it exists in the map
  if (map.containsKey('CurrentProfiles') && map['CurrentProfiles'] is String) {
    print("updated CurrentProfiles");
    currentProfiles = map['CurrentProfiles'];
  } else {
    print("CurrentProfiles key is missing or is not a String.");
  }

    // Update controls if it exists in the map
    if (map.containsKey('Controls') && map['Controls'] is List) {
      print("updated Controls");
      controls = (map['Controls'] as List)
          .map<List<String>>((control) => List<String>.from(control['Keys']))
          .toList();
    } else {
      print("Controls key is missing or is not a List.");
    }

  // // Optionally update bindings if they are included in the message
  // if (map.containsKey('DefaultBindings') && map['DefaultBindings'] is Map) {
  //   defaultBindings = map['DefaultBindings'].map<String, Map<String, String>>(
  //       (key, value) => MapEntry(key, Map<String, String>.from(value)));
  // } else {
  //   print("DefaultBindings key is missing or is not a Map.");
  // }

  // if (map.containsKey('CurrentBindings') && map['CurrentBindings'] is Map) {
  //   currentBindings = map['CurrentBindings'].map<String, Map<String, String>>(
  //       (key, value) => MapEntry(key, Map<String, String>.from(value)));
  // } else {
  //   print("CurrentBindings key is missing or is not a Map.");
  // }

  notifyListeners(); // Notifies all listening widgets to rebuild.
}

}
