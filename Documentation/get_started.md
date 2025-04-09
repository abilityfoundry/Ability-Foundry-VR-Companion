# 🔥 Firebase Setup Guide for Xogo Mobile App

Welcome to the Xogo Mobile App! This guide will help you get Firebase configured and running properly for development and testing.

---

## 📦 Required Firebase Services

This app uses the following Firebase services:
- 🔐 Firebase Authentication (`firebase_auth`)
- 📬 Firebase Messaging (`firebase_messaging`)
- ☁️ Cloud Firestore (`cloud_firestore`)
- ☁️ Cloud Functions (`cloud_functions`)
- 📦 Firebase Storage (`firebase_storage`)
- 🧩 Firebase Core (`firebase_core`)

---

## 🛠 Prerequisites

Make sure you have:
- Flutter SDK (`>=3.3.4`)
- A valid Google Firebase account
- Your own Firebase project created

---

## 🔧 Step-by-Step Setup

### 1. 🔗 Create a Firebase Project

Go to [Firebase Console](https://console.firebase.google.com/) and create a new project.

---

### 2. 📱 Add Your App (iOS & Android)

- Go to **Project Settings** → **General** tab
- Under **Your apps**, register:
  - Android package: `com.example.xogo_mobile_app` *(or your actual ID)*
  - iOS bundle ID: `com.example.xogoMobileApp`

---

### 3. 🔥 Add Firebase Config Files

- **Android:**
  - Download `google-services.json`
  - Place it in `android/app/`

- **iOS:**
  - Download `GoogleService-Info.plist`
  - Place it in `ios/Runner/`
  - Open `ios/Runner.xcworkspace` in Xcode
  - Drag `GoogleService-Info.plist` into the project (select *Copy if needed*)

---

### 4. 🧱 Configure Firebase in Your Code

The app already calls:
```dart
await Firebase.initializeApp(
  options: DefaultFirebaseOptions.currentPlatform,
);
```

Make sure your `firebase_options.dart` is generated correctly.

> If it's missing, run:

```bash
flutterfire configure
```

And follow the prompts to link your Firebase project.

---

### 5. 🧪 Setup Authentication

- Enable **Email/Password** auth in Firebase Console → **Authentication** → **Sign-in method**
- The app supports sign in, sign up, and password reset

---

### 6. 🔔 Setup Firebase Messaging (FCM)

- Enable **Cloud Messaging** in your Firebase project
- Ensure the following are set:
  - **Android:**
    - Add required permissions in `AndroidManifest.xml`:
    ```xml
    <uses-permission android:name="android.permission.POST_NOTIFICATIONS" />
    ```
    - Add inside `<application>`:
    ```xml
    <meta-data
        android:name="com.google.firebase.messaging.default_notification_channel_id"
        android:value="high_importance_channel" />
    ```
  - **iOS:**
    - Enable push notifications and background modes in Xcode
    - Add notification capabilities in `Runner.entitlements`

---

### 7. 🔥 Firestore & Storage

- Go to **Firestore Database** tab and click "Create Database"
- Go to **Storage** tab and set up the default bucket

---

## 📤 Optional: Firebase Emulator for Local Dev

To avoid real writes during dev, use Firebase Emulator Suite:

```bash
firebase init emulators
firebase emulators:start
```

---

## 📚 Helpful Commands

| Action | Command |
|--------|---------|
| Run app | `flutter run` |
| Clean build | `flutter clean && flutter pub get` |
| Firebase setup | `flutterfire configure` |
| iOS build | Open `ios/Runner.xcworkspace` in Xcode |

---

## 💬 Need Help?

Ask your lead dev or open an issue in the repo. Make sure your Firebase project and credentials are set up correctly.

---

Happy coding!  
🧠 — Team Xogo
