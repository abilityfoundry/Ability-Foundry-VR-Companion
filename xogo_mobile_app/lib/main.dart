import 'dart:async';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:xogo_mobile_app/casting_screen.dart';
import 'package:xogo_mobile_app/device_screen.dart';
import 'package:xogo_mobile_app/device_screen_updated.dart';
import 'package:xogo_mobile_app/game_data.dart';
import 'package:xogo_mobile_app/local_notification_service.dart';
import 'package:xogo_mobile_app/profiles_list_page.dart';
import 'package:xogo_mobile_app/tcp_client_helper.dart';
import 'package:xogo_mobile_app/tcp_client_sample.dart';
import 'package:xogo_mobile_app/todo_list.dart';
import 'package:xogo_mobile_app/todo_list_screen.dart';
import 'package:xogo_mobile_app/top_app_bar.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final localNotificationService = LocalNotificationService();
  await localNotificationService.setup();
  runApp(
    ChangeNotifierProvider(
      create: (context) => GameData(),
      child: MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      theme: ThemeData(
        primarySwatch: Colors.blue,
        fontFamily: 'Arial',
      ),
      home: HomeScreen(),
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;
  late final List<Widget> _widgetOptions;
  late TcpClientHelper _tcpClient;
  Timer? _reconnectTimer;
  late GameData _gameData;

  @override
  void initState() {
    super.initState();
    _gameData = Provider.of<GameData>(context, listen: false);
    _tcpClient = TcpClientHelper(
      (data, context) {
        _gameData.updateFromMap(data);
      },
      _gameData,
    );
    _widgetOptions = [
      DeviceScreenUpdated(onItemTapped: onItemTapped, tcpClient: _tcpClient),
      CastingScreen(tcpClient: _tcpClient),
      TodoListScreen(),
      ProfilesListPage(),
    ];
  }

  @override
  void dispose() {
    _tcpClient.dispose();
    _reconnectTimer?.cancel();
    super.dispose();
  }

  void onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      appBar: TopAppBar(),
      body: Center(
        child: _widgetOptions.elementAt(_selectedIndex),
      ),
      bottomNavigationBar: BottomNavigationBar(
        backgroundColor: Colors.blue,
        items: const <BottomNavigationBarItem>[
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.play_arrow),
            label: 'Play',
          ),
          BottomNavigationBarItem(
            icon: Icon(CupertinoIcons.list_bullet),
            label: 'AAC',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.account_circle),
            label: 'Profiles',
          ),
        ],
        currentIndex: _selectedIndex,
        selectedItemColor: Colors.amber[800],
        unselectedItemColor: Colors.black,
        onTap: onItemTapped,
      ),
    );
  }
}
