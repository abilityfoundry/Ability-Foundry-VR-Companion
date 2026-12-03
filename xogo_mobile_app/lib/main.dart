import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:showcaseview/showcaseview.dart';
import 'package:xogo_mobile_app/account/account_page.dart';
import 'package:xogo_mobile_app/account/auth_gate.dart';
import 'package:xogo_mobile_app/account/auth_page_in_app.dart';
import 'package:xogo_mobile_app/account/forgot_password_page.dart';
import 'package:xogo_mobile_app/account/sign_in_page.dart';
import 'package:xogo_mobile_app/account/sign_up_page.dart';
import 'package:xogo_mobile_app/theme/app_theme.dart';
import 'package:xogo_mobile_app/home_screen/home_screen.dart';
import 'package:xogo_mobile_app/webrtc/casting_screen.dart';
import 'package:xogo_mobile_app/account/firebase_options.dart';
import 'package:xogo_mobile_app/game_data.dart';
import 'package:xogo_mobile_app/local_notification_service.dart';
import 'package:xogo_mobile_app/tcp_client_helper.dart';
import 'package:xogo_mobile_app/account/push_registration.dart';
import 'package:xogo_mobile_app/api/caretaker_api.dart';
// Import for local notifications

// Background message handler
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp(); // Ensure Firebase is initialized
  print('Handling a background message: ${message.messageId}');
  // Handle background message
  // You can also show a notification here using LocalNotificationService
  LocalNotificationService().showNotification(message);
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Firebase
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // Initialize LocalNotificationService
  final localNotificationService = LocalNotificationService();
  await localNotificationService.setup();

  // Set up background message handler
  FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

  // For iOS, request permission for notifications
  await FirebaseMessaging.instance.requestPermission();

  // For Android 13 and above, request notification permission
  // Note: Ensure you have added the permission in AndroidManifest.xml
  await FirebaseMessaging.instance.setForegroundNotificationPresentationOptions(
    alert: true,
    badge: true,
    sound: true,
  );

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
        theme: AaTheme.light(),
        darkTheme: AaTheme.dark(),
        themeMode: ThemeMode.system,
        home: const AuthGate(),
        routes: {
          '/sign-in': (context) => const SignInPage(),
          '/sign-up': (context) => const SignUpPage(),
          '/forgot-password': (context) => const ForgotPasswordPage(),
          '/account': (context) => const AccountPage(),
          // Through the gate, so nobody reaches the app before sign-up is finished.
          '/home': (context) => const AuthGate(),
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
  final bool _showcaseStarted = false;

  // Add Firebase Messaging instance
  late FirebaseMessaging _messaging;

  // Add LocalNotificationService instance
  final LocalNotificationService _localNotificationService =
      LocalNotificationService();

  @override
  void initState() {
    super.initState();

    // Initialize Firebase Messaging
    _messaging = FirebaseMessaging.instance;

    // Request notification permissions
    _requestPermission();

    // Tell the API where to send this Caretaker's notifications
    PushRegistration.instance.start();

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

    // For Android 13 and above, set foreground notification presentation options
    await _messaging.setForegroundNotificationPresentationOptions(
      alert: true,
      badge: true,
      sound: true,
    );
  }

  // Initialize message handlers
  void _initMessageHandlers() {
    // Handle foreground messages
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      print('Received a message while in the foreground!');
      print('Message data: ${message.data}');
      _reloadTasksFor(message);
      if (message.notification != null) {
        print('Message also contained a notification: ${message.notification}');
        // Display the notification using LocalNotificationService
        _localNotificationService.showNotification(message);
      }
    });

    // Handle when the app is opened from a notification (background & terminated)
    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      print('Message clicked!');
      _handleMessage(message);
    });

    // Check for initial message when app is opened from terminated state
    _checkForInitialMessage();
  }

  // Check for initial message when app is opened from a terminated state
  void _checkForInitialMessage() async {
    RemoteMessage? initialMessage =
        await FirebaseMessaging.instance.getInitialMessage();

    if (initialMessage != null) {
      _handleMessage(initialMessage);
    }
  }

  // Handle messages and navigate accordingly
  void _handleMessage(RemoteMessage message) {
    print('Handling a message: ${message.messageId}');
    _reloadTasksFor(message);
    if (message.data['kind'] == 'task_created') {
      // The Home tab lists every Player's tasks.
      onItemTapped(0);
    }
  }

  // A new request arrived, so anything showing tasks is out of date
  void _reloadTasksFor(RemoteMessage message) {
    if (message.data['kind'] == 'task_created') {
      CaretakerApi.instance.tasksChanged.value++;
    }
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
        body: _widgetOptions.elementAt(_selectedIndex),
        bottomNavigationBar: CupertinoTabBar(
          currentIndex: _selectedIndex,
          onTap: onItemTapped,
          activeColor: AaColors.accent.resolveFrom(context),
          inactiveColor: AaColors.secondaryLabel.resolveFrom(context),
          backgroundColor: AaColors.surface.resolveFrom(context).withValues(alpha: 0.94),
          items: const <BottomNavigationBarItem>[
            BottomNavigationBarItem(
              icon: Icon(CupertinoIcons.house),
              activeIcon: Icon(CupertinoIcons.house_fill),
              label: 'Home',
            ),
            BottomNavigationBarItem(
              icon: Icon(CupertinoIcons.gamecontroller),
              activeIcon: Icon(CupertinoIcons.gamecontroller_fill),
              label: 'Play',
            ),
            BottomNavigationBarItem(
              icon: Icon(CupertinoIcons.person_crop_circle),
              activeIcon: Icon(CupertinoIcons.person_crop_circle_fill),
              label: 'Account',
            ),
          ],
        ),
      );
    });
  }
}
