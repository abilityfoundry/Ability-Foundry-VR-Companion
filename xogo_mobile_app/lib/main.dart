import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:showcaseview/showcaseview.dart';
import 'package:xogo_mobile_app/aac_screen/aac_screen.dart';
import 'package:xogo_mobile_app/account/account_page.dart';
import 'package:xogo_mobile_app/account/auth_gate.dart';
import 'package:xogo_mobile_app/account/auth_page_in_app.dart';
import 'package:xogo_mobile_app/account/forgot_password_page.dart';
import 'package:xogo_mobile_app/account/sign_in_page.dart';
import 'package:xogo_mobile_app/account/sign_up_page.dart';
import 'package:xogo_mobile_app/env/colors.dart';
import 'package:xogo_mobile_app/home_screen/home_screen.dart';
import 'package:xogo_mobile_app/webrtc/casting_screen.dart';
import 'package:xogo_mobile_app/account/firebase_options.dart';
import 'package:xogo_mobile_app/game_data.dart';
import 'package:xogo_mobile_app/local_notification_service.dart';
import 'package:xogo_mobile_app/tcp_client_helper.dart';

Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  print('Handling a background message: ${message.messageId}');
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final localNotificationService = LocalNotificationService();
  await localNotificationService.setup();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);
  final apnsToken = await FirebaseMessaging.instance.getAPNSToken();
  if (apnsToken != null) {
    print("apnsToken is not null");
  } else {
    print("token is null");
  }
  runApp(
    const MyApp(),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const GameDataAndTcpClientProvider();
  }
}

class GameDataAndTcpClientProvider extends StatefulWidget {
  const GameDataAndTcpClientProvider({super.key});

  @override
  _GameDataAndTcpClientProviderState createState() => _GameDataAndTcpClientProviderState();
}

class _GameDataAndTcpClientProviderState extends State<GameDataAndTcpClientProvider> {
  late GameData gameData;
  late TcpClientHelper tcpClient;

  @override
  void initState() {
    super.initState();
    gameData = GameData();
    tcpClient = TcpClientHelper(
      (data) {
        gameData.updateFromMap(data);
      },
      gameData,
    );
  }

  @override
  void dispose() {
    tcpClient.dispose();
    gameData.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<GameData>.value(value: gameData),
        Provider<TcpClientHelper>.value(value: tcpClient),
      ],
      child: MaterialApp(
        theme: ThemeData(
          primarySwatch: Colors.blue,
          scaffoldBackgroundColor: Colors.white,
          fontFamily: 'Arial',
        ),
        home: const AuthGate(),
        routes: {
          '/sign-in': (context) => const SignInPage(),
          '/sign-up': (context) => const SignUpPage(),
          '/forgot-password': (context) => const ForgotPasswordPage(),
          '/account': (context) => const AccountPage(),
          '/home': (context) => const MainScreenContainer(),
        },
      ),
    );
  }
}

class MainScreenContainer extends StatefulWidget {
  const MainScreenContainer({super.key});

  @override
  _MainScreenContainerState createState() => _MainScreenContainerState();
}

class _MainScreenContainerState extends State<MainScreenContainer> {
  int _selectedIndex = 0;
  late final List<Widget> _widgetOptions;
  Timer? _reconnectTimer;

  // Define a GlobalKey for the Showcase
  final GlobalKey _accountPageshowcaseKey = GlobalKey();
  final GlobalKey _connectDeviceShowcaseKey = GlobalKey();

  // Add a flag to indicate if the showcase has started
  bool _showcaseStarted = false;

  @override
  void initState() {
    super.initState();

    FirebaseMessaging.instance.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );
    FirebaseMessaging.instance.getToken().then((token) {
      print("FCM Token: $token");
    });
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      print('Got a message whilst in the foreground!');
      print('Message data: ${message.data}');
      if (message.notification != null) {
        print('Message also contained a notification: ${message.notification}');
      }
    });

    _widgetOptions = [
      HomeScreen(
        onItemTapped: onItemTapped,
        showcaseKey: _accountPageshowcaseKey, // Pass the key to HomeScreen
        connectDeviceShowcaseKey: _connectDeviceShowcaseKey,

      ),
      CastingScreen(
        onItemTapped: onItemTapped,
        connectDeviceShowcaseKey: _connectDeviceShowcaseKey,
      ),
      // AACScreen(
      //   onItemTapped: onItemTapped,
      // ),
      const AuthPageInApp(),
    ];

  }



  @override
  void dispose() {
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
    return ShowCaseWidget(
      builder: (context) {
        // ! start showcase here 
        // Start the showcase after the first frame is rendered
        // if (!_showcaseStarted) {
        //   WidgetsBinding.instance.addPostFrameCallback((_) {
        //     // Delay to ensure UI is fully rendered
        //     Future.delayed(Duration(milliseconds: 300), () {
        //       ShowCaseWidget.of(context).startShowCase([
        //         _accountPageshowcaseKey,
        //         _connectDeviceShowcaseKey,
        //       ]);
        //     });
        //   });
        //   _showcaseStarted = true;
        // }
      
      
      return Scaffold(
        resizeToAvoidBottomInset: false,
        body: Center(
          child: _widgetOptions.elementAt(_selectedIndex),
        ),
        bottomNavigationBar: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: const BorderRadius.only(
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
              backgroundColor: const Color.fromARGB(247, 255, 255, 255),
              items: const <BottomNavigationBarItem>[
                BottomNavigationBarItem(
                  icon: Icon(Icons.house_outlined),
                  label: 'Home',
                ),
                BottomNavigationBarItem(
                  icon: Icon(Icons.sports_esports_outlined),
                  label: 'Play',
                ),
                // BottomNavigationBarItem(
                //   icon: Icon(Icons.workspaces_outlined),
                //   label: 'AAC',
                // ),
                BottomNavigationBarItem(
                  icon: Icon(Icons.account_circle_outlined),
                  label: 'Account',
                ),
              ],
              currentIndex: _selectedIndex,
              selectedItemColor: xogoBlue,
              unselectedItemColor: const Color.fromARGB(255, 125, 123, 123),
              onTap: onItemTapped,
              type: BottomNavigationBarType.fixed,
              showSelectedLabels: true,
              showUnselectedLabels: true,
              selectedLabelStyle: const TextStyle(
                  fontSize: 14, fontWeight: FontWeight.bold),
              unselectedLabelStyle: const TextStyle(
                  fontSize: 14, fontWeight: FontWeight.w500),
            ),
          ),
        )
      );
      }
    );
  }
}
