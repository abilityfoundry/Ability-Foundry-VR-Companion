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
import 'package:xogo_mobile_app/account/firestore_service.dart'; // Import your FirestoreService

// Background message handler
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp(); // Ensure Firebase is initialized
  print('Handling a background message: ${message.messageId}');
  // Handle background message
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
    print("APNs Token: $apnsToken");
  } else {
    print("APNs token is null");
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
  _GameDataAndTcpClientProviderState createState() =>
      _GameDataAndTcpClientProviderState();
}

class _GameDataAndTcpClientProviderState
    extends State<GameDataAndTcpClientProvider> {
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

  // Add Firebase Messaging instance
  late FirebaseMessaging _messaging;

  @override
  void initState() {
    super.initState();

    // Initialize Firebase Messaging
    _messaging = FirebaseMessaging.instance;

    // Request notification permissions
    _requestPermission();

    // Get the token and save it to Firestore
    _getToken();

    // Initialize message handlers
    _initMessageHandlers();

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

  // Request notification permissions
  void _requestPermission() async {
    NotificationSettings settings = await _messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );

    if (settings.authorizationStatus == AuthorizationStatus.authorized) {
      print('User granted permission');
    } else if (settings.authorizationStatus ==
        AuthorizationStatus.provisional) {
      print('User granted provisional permission');
    } else {
      print('User declined or has not accepted permission');
    }
  }

  // Get the token and save it to Firestore
  void _getToken() async {
    print("called getToken");
    try {
      String? token = await FirebaseMessaging.instance.getToken();
      print('FCM Token: $token');
      if (token != null) {
        await FirestoreService().saveTokenToFirestore(token);
      }
    } catch (e) {
      print('Error getting FCM token: $e');
    }

    // Handle token refresh
    FirebaseMessaging.instance.onTokenRefresh.listen((newToken) async {
      print("Token refreshed: $newToken");
      await FirestoreService().saveTokenToFirestore(newToken);
    });
  }

  // Initialize message handlers
  void _initMessageHandlers() {
    // Handle foreground messages
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      print('Received a message while in the foreground!');
      print('Message data: ${message.data}');
      if (message.notification != null) {
        print('Message also contained a notification: ${message.notification}');
        // You can show a dialog or notification here
        // For example, using a local notification package
      }
    });

    // Handle when the app is opened from a notification
    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      print('Message clicked!');
      // Navigate to the relevant screen based on the message data
      String? taskId = message.data['taskId'];
      String? clientId = message.data['clientId'];

      if (taskId != null && clientId != null) {
        // Navigate to task details or client page
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return ShowCaseWidget(builder: (context) {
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
                selectedLabelStyle:
                    const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                unselectedLabelStyle:
                    const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
              ),
            ),
          ));
    });
  }
}
