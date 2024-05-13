import 'dart:typed_data'; // Import this for Uint8List
import 'package:flutter/material.dart';
import 'package:msgpack_dart/msgpack_dart.dart' as msgpack;

class GameData extends ChangeNotifier {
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
      this.profiles = const ["Ray", "Chee","Sara", "Jim"],
      this.currentProfiles = "Ray",
    Map<String, Map<String, String>>? defaultBindings,
    Map<String, Map<String, String>>? currentBindings,
  })  : this.defaultBindings = defaultBindings ?? {
          "Game 1": {"Jump": "Space", "Fire": "Ctrl"},
          "Game 2": {"Stop": "Arrow Left", "Rain": "Arrow Right"},
          "Game 3": {"Jump": "Space", "Fire": "LMB", "Crouch": "Ctrl"}
        },
        this.currentBindings = currentBindings ?? {
          "Game 1": {"Jump": "A", "Fire": "D"},
          "Game 2": {"Stop": "Arrow Left", "Rain": "Arrow Right"},
          "Game 3": {"Jump": "Space", "Fire": "LMB", "Crouch": "Ctrl"}
        };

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
      currentBindings[currentPlaying]!.update(controlName, (value) => newBinding, ifAbsent: () => newBinding);
      notifyListeners();  // Notify listeners to rebuild widgets that depend on GameData.
    }
  }

  // Convert GameData to a Map
  Map<String, dynamic> toMap() {
    return {
      'games': games,
      'currentPlaying': currentPlaying,
      'defaultBindings': defaultBindings,
      'currentBindings': currentBindings,
    };
  }

  void updateFromMap(Map<String, dynamic> map) {
  // Update games list if it exists in the map
  if (map.containsKey('Games') && map['Games'] is List) {
    print("updated games");
    games = List<String>.from(map['Games']);
  }

  // Update current playing game if it exists in the map
  if (map.containsKey('CurrentPlaying') && map['CurrentPlaying'] is String) {
    print("updated CurrentPlaying");
    currentPlaying = map['CurrentPlaying'];
  }

  // Update profiles list if it exists in the map
  if (map.containsKey('Profiles') && map['Profiles'] is List) {
     print("updated Profiles");
    profiles = List<String>.from(map['Profiles']);
  }

  // Update current profile if it exists in the map
  if (map.containsKey('CurrentProfiles') && map['CurrentProfiles'] is String) {
    print("updated CurrentProfiles");
    currentProfiles = map['CurrentProfiles'];
  }

  // Optionally update bindings if they are included in the message
  if (map.containsKey('DefaultBindings') && map['DefaultBindings'] is Map) {
    defaultBindings = map['DefaultBindings'].map<String, Map<String, String>>((key, value) =>
        MapEntry(key, Map<String, String>.from(value)));
  }

  if (map.containsKey('CurrentBindings') && map['CurrentBindings'] is Map) {
    currentBindings = map['CurrentBindings'].map<String, Map<String, String>>((key, value) =>
        MapEntry(key, Map<String, String>.from(value)));
  }

  notifyListeners(); // Notifies all listening widgets to rebuild.
}


  // // Static method to create a GameData instance from a Map
  // static GameData fromMap(Map<String, dynamic> map) {
  //   return GameData(
  //     List<String>.from(map['games']),
  //     map['currentPlaying'],
  //     map.map((key, value) => MapEntry(key, Map<String, String>.from(value))),
  //     map.map((key, value) => MapEntry(key, Map<String, String>.from(value))),
  //   );
  // }

  // // Serialize GameData to MessagePack format
  // Uint8List serialize() {
  //   final map = toMap();
  //   return msgpack.serialize(map); // This returns Uint8List
  // }

  // // Deserialize MessagePack data to a GameData instance
  // static GameData deserialize(Uint8List bytes) {
  //   Map<String, dynamic> map = msgpack.deserialize(bytes);
  //   return fromMap(map);
  // }
}
