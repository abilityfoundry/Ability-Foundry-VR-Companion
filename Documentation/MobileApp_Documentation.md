

## UDPSocketManager

### Overview
The `UDPSocketManager` class manages the UDP socket communication for device discovery and video streaming within the application. It includes functions for binding sockets, listening for data, and closing sockets.

### Properties

- `static final UDPSocketManager _instance`
  - The singleton instance of the `UDPSocketManager`.
- `RawDatagramSocket? udpDiscoverySocket`
  - The UDP socket for device discovery.
- `RawDatagramSocket? udpVideoSocket`
  - The UDP socket for video streaming.
- `Function(Uint8List data)? onDataReceived`
  - The callback function to handle received data.
- `int discoveryPort`
  - The port number for device discovery (default: 8888).
- `int videoPort`
  - The port number for video streaming (default: 8051).

### Methods

#### `factory UDPSocketManager()`
Creates and returns the singleton instance of `UDPSocketManager`.

#### `Future<void> bindSockets(BuildContext context)`
Binds the UDP sockets for device discovery and video streaming. Sets up listeners for incoming data.
- Parameters:
  - `context`: The `BuildContext` for accessing the `GameData` provider.
- Returns:
  - `Future<void>`

### Usage

```dart
// To use the UDPSocketManager in your application:

await UDPSocketManager().bindSockets(context);

UDPSocketManager().onDataReceived = (Uint8List data) {
  // Handle the received video data
};
```

---

## UDPImageStream

### Overview
The `udp_image_stream.dart` file manages the UDP image streaming within the application. It includes a stateful widget for displaying the streamed images and functions for processing the incoming UDP data packets.

### Classes

#### `PacketBuffer`
Manages a buffer of packets for a single frame of data.

#### `UDPImageStream`
A stateful widget for displaying the streamed images.

### Usage

```dart
// To use the UDPImageStream widget in your application:

import 'package:flutter/material.dart';
import 'package:xogo_mobile_app/udp_image_stream.dart';

void main() {
  runApp(MaterialApp(
    home: Scaffold(
      appBar: AppBar(title: Text('UDP Image Stream')),
      body: UDPImageStream(),
    ),
  ));
}
```

---

## TcpClientHelper

### Overview
The `TcpClientHelper` class manages the TCP client communication within the application. It includes functions for connecting to a server, handling incoming data, and sending various commands.

### Properties

- `final Function(Map<String, dynamic>, BuildContext) onDataReceived`
  - The callback function to handle received data.
- `GameData gameData`
  - The game data provider.

### Methods

#### `TcpClientHelper(this.onDataReceived, this.gameData)`
Constructor to create an instance of `TcpClientHelper`.
- Parameters:
  - `onDataReceived`: The callback function to handle received data.
  - `gameData`: The game data provider.

#### `Future<void>? connect(String address, BuildContext context, {int port = defaultPort})`
Connects to the TCP server.
- Parameters:
  - `address`: The address of the server.
  - `context`: The context for accessing the `GameData` provider.
  - `port`: The port number for the TCP connection (optional).
- Returns:
  - `Future<void>?`

#### `void sendKeyboardInput(String text)`
Sends a keyboard input command to the server.
- Parameters:
  - `text`: The text input to be sent.

#### `void sendGameSwitchCommand(String gameId)`
Sends a command to switch the game.
- Parameters:
  - `gameId`: The ID of the game to switch to.

#### `void sendProfileSwitchCommand(String profileName)`
Sends a command to switch the profile.
- Parameters:
  - `profileName`: The name of the profile to switch to.

### Usage

```dart
// To use the TcpClientHelper in your application:

import 'package:flutter/material.dart';
import 'package:xogo_mobile_app/tcp_client_helper.dart';
import 'package:provider/provider.dart';
import 'game_data.dart';

void main() {
  final gameData = GameData();
  final tcpClientHelper = TcpClientHelper((message, context) {
    // Handle received data
  }, gameData);

  runApp(
    ChangeNotifierProvider(
      create: (context) => gameData,
      child: MaterialApp(
        home: Scaffold(
          appBar: AppBar(title: Text('TCP Client Helper')),
          body: Center(
            child: ElevatedButton(
              onPressed: () async {
                await tcpClientHelper.connect('192.168.1.1', context);
                tcpClientHelper.sendKeyboardInput('Hello, World!');
              },
              child: Text('Connect and Send Data'),
            ),
          ),
        ),
      ),
    ),
  );
}
```

---

## GameData

### Overview
The `GameData` class manages the game-related data within the application. It includes properties and methods for handling devices, profiles, game settings, and more.

### Properties

- `final LocalNotificationService localNotificationService`
  - The service for handling local notifications.
- `List<String> detectedDevices`
  - The list of detected devices.
- `String? selectedDevice`
  - The currently selected device.
- `bool needKeyboard`
  - Indicates whether a keyboard is needed.
- `ConnectionTriState connectStatus`
  - The current connection status.
- `List<String> games`
  - The list of available games.
- `List<List<String>> controls`
  - The list of controls for each game.
- `String currentPlaying`
  - The currently playing game.
- `List<String> profiles`
  - The list of profiles.
- `String currentProfile`
  - The current profile.
- `Map<String, Map<String, String>> defaultBindings`
  - The default key bindings for each game.
- `Map<String, Map<String, String>> currentBindings`
  - The current key bindings for each game.
- `List<String> todoList`
  - The list of todo items.
- `List<String> completedTodoList`
  - The list of completed todo items.

### Methods

#### `void addDevice(String deviceName)`
Adds a device to the list of detected devices.
- Parameters:
  - `deviceName`: The name of the device to be added.

#### `void selectDevice(String deviceName, TcpClientHelper tcpClient, BuildContext context)`
Selects a device and connects to it using the TCP client.
- Parameters:
  - `deviceName`: The name of the device to be selected.
  - `tcpClient`: The TCP client helper instance.
  - `context`: The build context.

### Usage

```dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:xogo_mobile_app/game_data.dart';
import 'package:xogo_mobile_app/tcp_client_helper.dart';

void main() {
  final gameData = GameData();
  final tcpClientHelper = TcpClientHelper((message, context) {
    // Handle received data
  }, gameData);

  runApp(
    ChangeNotifierProvider(
      create: (context) => gameData,
      child: MaterialApp(
        home: Scaffold(
          appBar: AppBar(title: Text('Game Data Example')),
          body: Center(
            child: Column(
              children: [
                ElevatedButton(
                  onPressed: () {
                    gameData.addDevice('Device 1');
                  },
                  child: Text('Add Device'),
                ),
                ElevatedButton(
                  onPressed: () {
                    gameData.selectDevice('Device 1', tcpClientHelper, context);
                  },
                  child: Text('Select Device'),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}
```

---

## FirestoreService

### Overview
The `FirestoreService` class manages the interaction with Firebase Firestore for notes, tasks, and profiles.

### Methods

#### `Future<void> addNote(String note) async`
Adds a note to the Firestore `notes` collection.
- Parameters:
  - `note`: The note to be added.

#### `Future<void> addTask(String task) async`
Adds a task to the Firestore `tasks` collection.
- Parameters:
  - `task`: The task to be added.

#### `Future<void> addProfile(String profile) async`
Adds a profile to the Firestore `profiles` collection.
- Parameters:
  - `profile`: The profile to be added.

### Usage

```dart
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:xogo_mobile_app/firestore_service.dart';

void main() {
  final firestoreService = FirestoreService();

  runApp(MaterialApp(
    home: Scaffold(
      appBar: AppBar(title: Text('Firestore Service Example')),
      body: TaskList(firestoreService: firestoreService),
    ),
  ));
}

class TaskList extends StatelessWidget {
  final FirestoreService firestoreService;

  TaskList({required this.firestoreService});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot>(
      stream: firestoreService.getTaskStream(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return Center(child: CircularProgressIndicator());
        }

        final tasks = snapshot.data!.docs;

        return ListView.builder(
          itemCount: tasks.length,
          itemBuilder: (context, index) {
            final task = tasks[index];
            return ListTile(
              title: Text(task['task']),
              trailing: IconButton(
                icon: Icon(Icons.delete),
               

 onPressed: () {
                  firestoreService.deleteTask(task.id);
                },
              ),
            );
          },
        );
      },
    );
  }
}
```