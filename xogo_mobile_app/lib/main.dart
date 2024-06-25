import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:xogo_mobile_app/auth_page.dart';
import 'package:xogo_mobile_app/casting_screen.dart';
import 'package:xogo_mobile_app/.device_screen.dart';
import 'package:xogo_mobile_app/device_screen_updated.dart';
import 'package:xogo_mobile_app/firebase_options.dart';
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
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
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
      AuthPage(),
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
      appBar: TopAppBar(onItemTapped: onItemTapped,),
      body: Center(
        child: _widgetOptions.elementAt(_selectedIndex),
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(20.0),
            topRight: Radius.circular(20.0),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              spreadRadius: 1,
              blurRadius: 10,
            ),
          ],
        ),
        child: Theme(
          data: Theme.of(context).copyWith(
            splashColor: Colors.transparent,
            highlightColor: Colors.transparent,
          ),
          child: BottomNavigationBar(
            backgroundColor: Color.fromARGB(247, 255, 255, 255),
            items: const <BottomNavigationBarItem>[
              BottomNavigationBarItem(
                icon: Icon(Icons.home),
                label: 'Home',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.play_arrow),
                label: 'Cast',
              ),
              BottomNavigationBarItem(
                icon: Icon(CupertinoIcons.list_bullet),
                label: 'AAC',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.account_circle),
                label: 'Account',
              ),
            ],
            currentIndex: _selectedIndex,
            selectedItemColor: Colors.blue,
            unselectedItemColor: const Color.fromARGB(255, 125, 123, 123),
            onTap: onItemTapped,
            type: BottomNavigationBarType.fixed,
            showSelectedLabels: true,
            showUnselectedLabels: true,
            selectedLabelStyle:
                TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
            unselectedLabelStyle:
                TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
          ),
        ),
      ),
    );
  }
}
