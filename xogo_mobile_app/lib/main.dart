import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:xogo_mobile_app/casting_screen.dart';
import 'package:xogo_mobile_app/device_screen.dart';
import 'package:xogo_mobile_app/game_data.dart';
import 'package:xogo_mobile_app/profiles_list_page.dart';
import 'package:xogo_mobile_app/tcp_client_helper.dart';
import 'package:xogo_mobile_app/tcp_client_sample.dart';
import 'package:xogo_mobile_app/top_app_bar.dart';

void main() {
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

  @override
  void initState() {
    super.initState();
    _tcpClient = TcpClientHelper(
      (data, context) {
        Provider.of<GameData>(context, listen: false).updateFromMap(data);
    });
    //_connectToServer(context);
    _widgetOptions = [
      DeviceScreen(onItemTapped: onItemTapped, tcpClient: _tcpClient),
      CastingScreen(tcpClient: _tcpClient,),
      Text('data'),
      ProfilesListPage(),
    ];
  }

  // void _connectToServer(BuildContext context) {
  //   _tcpClient.connect('10.0.0.115', 8052, context).catchError((error) {
  //       print('Connection Error: $error');
  //       _scheduleReconnect();
  //   });
  // }

  // void _scheduleReconnect() {
  //   if (_reconnectTimer != null && _reconnectTimer!.isActive) return;
  //   _reconnectTimer = Timer(Duration(seconds: 5), () {
  //       print("tcp client reconnecting..");
  //       _tcpClient.connect(, port, context)
  //   });
  // }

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
            icon: Icon(Icons.info),
            label: 'Info',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.account_circle),
            label: 'Profile',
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
