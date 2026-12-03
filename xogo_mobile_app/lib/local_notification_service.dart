import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

class LocalNotificationService {
  // Singleton pattern to ensure a single instance
  static final LocalNotificationService _instance = LocalNotificationService._internal();

  factory LocalNotificationService() {
    return _instance;
  }

  LocalNotificationService._internal();

  final FlutterLocalNotificationsPlugin _flutterLocalNotificationsPlugin =
      FlutterLocalNotificationsPlugin();

  Future<void> setup() async {
    const AndroidInitializationSettings androidInitializationSetting =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const DarwinInitializationSettings iosInitializationSetting = DarwinInitializationSettings();

    const InitializationSettings initSettings = InitializationSettings(
      android: androidInitializationSetting,
      iOS: iosInitializationSetting,
    );

    // Create a notification channel for Android 8.0 and above
    const AndroidNotificationChannel channel = AndroidNotificationChannel(
      'general', // id
      'General Notifications', // name
      description: 'This channel is used for general notifications.', // description
      importance: Importance.max,
    );

    // Create the channel on the device
    await _flutterLocalNotificationsPlugin
        .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(channel);

    // The API sends a Player's requests on this channel
    await _flutterLocalNotificationsPlugin
        .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(const AndroidNotificationChannel(
          'requests',
          'Player Requests',
          description: 'Requests from the Players you support.',
          importance: Importance.max,
        ));

    // Initialize the plugin
    await _flutterLocalNotificationsPlugin.initialize(
      settings: initSettings,
      onDidReceiveNotificationResponse: onSelectNotification,
    );
  }

  Future<void> showNotification(RemoteMessage message) async {
    RemoteNotification? notification = message.notification;

    if (notification != null) {
      // Android notification details
      const AndroidNotificationDetails androidNotificationDetail = AndroidNotificationDetails(
        'general', // channel Id
        'General Notifications', // channel Name
        channelDescription: 'This channel is used for general notifications.',
        importance: Importance.max,
        priority: Priority.high,
      );

      // iOS notification details
      const DarwinNotificationDetails iosNotificationDetail = DarwinNotificationDetails();

      const NotificationDetails notificationDetails = NotificationDetails(
        android: androidNotificationDetail,
        iOS: iosNotificationDetail,
      );

      await _flutterLocalNotificationsPlugin.show(
        id: notification.hashCode,
        title: notification.title,
        body: notification.body,
        notificationDetails: notificationDetails,
        payload: message.data['taskId'], // Pass additional data if needed
      );
    }
  }

  void onSelectNotification(NotificationResponse response) {
    // Handle notification tap
    String? payload = response.payload;
    if (payload != null && payload.isNotEmpty) {
      // Navigate to the desired screen
      print('Notification payload: $payload');
      // Implement navigation logic here, e.g., using a navigator key
    }
  }
}
