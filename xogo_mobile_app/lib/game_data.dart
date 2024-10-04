import 'dart:async';
import 'dart:convert';
import 'dart:ffi';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:xogo_mobile_app/webrtc/casting_screen.dart';
import 'package:xogo_mobile_app/custom_keyboard.dart';
import 'package:xogo_mobile_app/local_notification_service.dart';
import 'package:xogo_mobile_app/tcp_client_helper.dart';

enum ConnectionTriState {
  idle,
  connecting,
  connected;
}

class GameData extends ChangeNotifier {
  final localNotificationService = LocalNotificationService();
  final List<Map<String, String>> _detectedDevices = [];
  List<Map<String, String>> get detectedDevices => _detectedDevices;
  String? _selectedDevice;
  String? selectedDeviceIP;
  String? selectedDeviceName;
  String? get selectedDevice => _selectedDevice;
  bool needKeyboard;
  String RTCoffer;
  ConnectionTriState _connectionStatus = ConnectionTriState.idle;
  ConnectionTriState get connectionStatus => _connectionStatus;

  void updateConnectStatus(ConnectionTriState status) {
    _connectionStatus = status;
    notifyListeners(); // Notify listeners of the change
  }

  List<String> games;
  List<List<String>> controls;
  String currentPlaying;
  List<String> profiles;
  String currentProfile;
  Map<String, Map<String, String>> defaultBindings;
  Map<String, Map<String, String>> currentBindings;
  List<Map<String, String>> todoList;

  List<Map<String, String>>_completedTodoList = [];

  List<Map<String, String>> get completedTodoList => _completedTodoList;
  int? _timerInSeconds;
  Timer? _timer;

  GameData({
    this.games = const ["Game 1", "Game 2", "Game 3"],
    this.controls = const [
      ["Jump", "Fire"],
      ["Stop", "Rain", "Fly"],
      ["Jump", "Fire", "Crouch"]
    ],
    this.currentPlaying = "Game 2",
    this.profiles = const [
      "Ray",
      "Chee",
      "Sara",
      "Jim",
      "Mij",
      "Aras",
      "Yar",
      "Eehc"
    ],
    this.RTCoffer = '',
    this.currentProfile = "Ray",
    this.needKeyboard = true,
        this.todoList = const [
      {
        'task': 'Task1',
        'category': 'Work',
        'notes': 'Complete by Monday',
        'creationTime': '09/19 08:00 AM'
      },
      {
        'task': 'Task2',
        'category': 'Personal',
        'notes': 'Buy groceries',
        'creationTime': '09/19 10:00 AM'
      },
    ],
    Map<String, Map<String, String>>? defaultBindings,
    Map<String, Map<String, String>>? currentBindings,
  })  : this.defaultBindings = defaultBindings ??
            {
              "Game 1": {"Jump": "Space", "Fire": "Ctrl"},
              "Game 2": {"Stop": "Arrow Left", "Rain": "Arrow Right"},
              "Game 3": {"Jump": "Space", "Fire": "LMB", "Crouch": "Ctrl"}
            },
        this.currentBindings = currentBindings ??
            {
              "Game 1": {"Jump": "A", "Fire": "D"},
              "Game 2": {"Stop": "Arrow Left", "Rain": "Arrow Right"},
              "Game 3": {"Jump": "Space", "Fire": "LMB", "Crouch": "Ctrl"}
            } {
    // Ensure todoList is mutable
   this.todoList = List<Map<String, String>>.from(todoList);
   _loadData();

  }

  void addDevice(String ipAddress, String deviceName) {
    // Check if the device is already in the list to avoid duplicates
    if (!_detectedDevices.any((device) => device['ip'] == ipAddress && device['name'] == deviceName)) {
      _detectedDevices.add({
        'ip': ipAddress,
        'name': deviceName,
      });
      notifyListeners();
    }
  }

  void clearDevices() {
    _detectedDevices.clear();
    notifyListeners();
  }


  void selectDevice(String ip, String name, TcpClientHelper tcpClient, BuildContext context) {
    selectedDeviceIP = ip;
    selectedDeviceName = name;
    tcpClient.connect(ip, context);
    notifyListeners();
  }

  void disconnectDevice(TcpClientHelper tcpClient) {
    selectedDeviceIP = null;
    selectedDeviceName = null;
    tcpClient.disconnect();
    updateConnectStatus(ConnectionTriState.idle);
    notifyListeners();
  }


  void clearSelectedDevice() {
    _selectedDevice = null;
    notifyListeners();
  }

  void selectProfile(String profile) {
    currentProfile = profile;
    notifyListeners();
  }

    void addTodoItem(Map<String, String> item) {
    todoList.add(item);
    localNotificationService.showLocalNotification(
      'New Task Added!',
      item['task'] ?? 'Unnamed Task',
    );
    _saveData(); // Save updated list to SharedPreferences
    notifyListeners();
  }

  void completeTodoItem(int index) {
    final completedTask = todoList.removeAt(index);
    _completedTodoList.add(completedTask);
    _saveData(); // Save updated lists to SharedPreferences
    notifyListeners();
  }

  void removeTodoItem(int index) {
    todoList.removeAt(index);
    _saveData(); // Save updated list to SharedPreferences
    notifyListeners();
  }

  void removeCompletedTodoItem(int index) {
    _completedTodoList.removeAt(index);
    _saveData(); // Save updated list to SharedPreferences
    notifyListeners();
  }

  void editingTodoListTask(String task) {
    localNotificationService.showLocalNotification(
      'Editing a new task...!',
      task,
    );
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
      notifyListeners();
    }
  }

  Map<String, String>? getCurrentBindings() {
    return currentBindings[currentPlaying];
  }

  void updateKeyBinding(String controlName, String newBinding) {
    if (currentBindings[currentPlaying] != null) {
      currentBindings[currentPlaying]!.update(
          controlName, (value) => newBinding,
          ifAbsent: () => newBinding);
      notifyListeners();
    }
  }

  bool listEquals<T>(List<T>? a, List<T>? b) {
    if (a == null && b == null) return true;
    if (a == null || b == null || a.length != b.length) return false;
    for (int i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }

  void updateFromMap(Map<String, dynamic> map) {
    if (map.containsKey('MessageType') && map['MessageType'] is String) {
      var command = map['MessageType'];
      switch (command) {
        // case 'Offer':
        //   // RTCoffer = map['Value'];
        //   // print(map['Value']);
        //   break; // Break added here
        case 'GameData':
          updateGameData(map['GameData']);
          break; // Break added here
        case 'AddTodoListTask':
          addTodoItem(map['Value']);
          break; // Break added here
        case 'EditingTodoListTask':
          editingTodoListTask(map['Value']);
          break; // Break added here
        default:
          print(
              'Unknown message type: $command'); // Handle unknown message types
          break; // Break added here
      }
    }
    notifyListeners();
  }

  void updateGameData(Map<String, dynamic> map) {
    print(map);
    if (map.containsKey('Games') && map['Games'] is List) {
      List<String> newGames = List<String>.from(map['Games']);
      if (!listEquals(newGames, games)) {
        games = newGames;
        print("Updated games with GameData: $games");
      } else {
        print("Game list didn't change");
      }
    } else {
      print("Games key is missing or is not a List.");
    }

    if (map.containsKey('NeedKeyboard') && map['NeedKeyboard'] is bool) {
      bool newNeedKeyboard = map['NeedKeyboard'];
      if (newNeedKeyboard != needKeyboard) {
        needKeyboard = newNeedKeyboard;
        print("Updated keyboard need: $needKeyboard");
      } else {
        print("Keyboard need didn't change");
      }
    } else {
      print("Need for keyboard is missing or is not a bool.");
    }

    if (map.containsKey('CurrentPlaying') && map['CurrentPlaying'] is String) {
      String newCurrentPlaying = map['CurrentPlaying'];
      if (newCurrentPlaying != currentPlaying) {
        currentPlaying = newCurrentPlaying;
        print("Updated current playing game: $currentPlaying");
      } else {
        print("Current playing game didn't change");
      }
    } else {
      print("CurrentPlaying key is missing or is not a String.");
    }

    if (map.containsKey('Profiles') && map['Profiles'] is List) {
      List<String> newProfiles = List<String>.from(map['Profiles']);
      if (!listEquals(newProfiles, profiles)) {
        profiles = newProfiles;
        print("Updated profiles: $profiles");
      } else {
        print("Profiles list didn't change");
      }
    } else {
      print("Profiles key is missing or is not a List.");
    }

    // if (map.containsKey('TodoList') && map['TodoList'] is List) {
    //   List<String> newTodoList = List<String>.from(map['TodoList']);
    //   if (!listEquals(newTodoList, todoList)) {
    //     todoList = newTodoList;
    //     print("Updated todoList: $todoList");
    //   } else {
    //     print("todoList list didn't change");
    //   }
    // } else {
    //   print("todoList key is missing or is not a List.");
    // }

    if (map.containsKey('CurrentProfiles') &&
        map['CurrentProfiles'] is String) {
      String newCurrentProfiles = map['CurrentProfiles'];
      if (newCurrentProfiles != currentProfile) {
        currentProfile = newCurrentProfiles;
        print("Updated current profile: $currentProfile");
      } else {
        print("Current profile didn't change");
      }
    } else {
      print("CurrentProfiles key is missing or is not a String.");
    }

    if (map.containsKey('Controls') && map['Controls'] is List) {
      List<List<String>> newControls = (map['Controls'] as List)
          .map<List<String>>((control) => List<String>.from(control['Keys']))
          .toList();
      if (!listEquals(newControls, controls)) {
        controls = newControls;
        print("Updated controls: $controls");
      } else {
        print("Controls didn't change");
      }
    } else {
      print("Controls key is missing or is not a List.");
    }

    if (map.containsKey('Timer') && map['Timer'] is int) {
      try {
        int receivedTime = map['Timer'];
        startTimer(receivedTime);
        print("Timer started from: $receivedTime seconds");
      } catch (e) {
        print("Failed to parse timer value from map");
      }
    } else {
      print("Timer key is missing or is not a int.");
    }
  }

// void updateConnectStatus(ConnectionTriState status) {
//   connectStatus = status;

//   // Check if it's safe to call notifyListeners()
//   if (SchedulerBinding.instance.schedulerPhase == SchedulerPhase.idle ||
//       SchedulerBinding.instance.schedulerPhase == SchedulerPhase.postFrameCallbacks) {
//     notifyListeners();
//   } else {
//     // Schedule it for the next frame
//     SchedulerBinding.instance.addPostFrameCallback((_) {
//       notifyListeners();
//     });
//   }
// }

  // Getter to display time in a formatted way
  String get timerDisplay {
    if (_timerInSeconds == null) {
      return "--";
    }
    final int minutes = _timerInSeconds! ~/ 60;
    final int seconds = _timerInSeconds! % 60;
    return "${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}";
  }

  void startTimer(int startFrom) {
    _timerInSeconds = startFrom;
    _timer?.cancel(); // Cancel any existing timers
    _timer = Timer.periodic(Duration(seconds: 1), (timer) {
      _timerInSeconds = (_timerInSeconds ?? 0) + 1;
      notifyListeners();
    });
  }

  void stopTimer() {
    _timer?.cancel();
    _timer = null;
    _timerInSeconds = null; // Reset to display `--`
    notifyListeners();
  }

  void _saveData() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString('todoList', jsonEncode(todoList));
    await prefs.setString('completedTodoList', jsonEncode(_completedTodoList));
  }

  // Load todoList and completedTodoList from SharedPreferences
  void _loadData() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? savedTodoList = prefs.getString('todoList');
    String? savedCompletedTodoList = prefs.getString('completedTodoList');

    if (savedTodoList != null) {
      todoList = List<Map<String, String>>.from(
          jsonDecode(savedTodoList).map((item) => Map<String, String>.from(item)));
    }

    if (savedCompletedTodoList != null) {
      _completedTodoList = List<Map<String, String>>.from(
          jsonDecode(savedCompletedTodoList).map((item) => Map<String, String>.from(item)));
    }

    notifyListeners();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}
