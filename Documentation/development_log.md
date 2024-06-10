# Project Timeline

# Phase 1

## Week 1: Planning and Initial Setup
- [X] Create a detailed project plan (Notion) documentation, outlining specific functional and non-functional requirements.
- [X] Set up the development environment for iOS using Xcode, Flutter, Unity, GitHub.
- [x] Build basic streaming protocol for testing purposes on Unity:
  - Expected delivery: Documentations, GitHub, Streaming from Unity3D game to a desktop app (UDP).

## Week 2: Frontend Development - Basic UI
- [X] Sketch UI wireframes for the screen monitoring feature and other basic functionalities using Figma/FlutterFlow.
- [X] Develop basic UI components in Flutter.
  - Key UI elements:
    - Recenter
    - Change settings
    - Select Level
    - Game control
    - Menu
  - Expected deliverables: Basic UI flow on iOS and Android simulator.

## Week 3: Backend Development - Core features: Connection
- [X] Establish a communication channel UDP for casting.
- [X] Establish a communication channel TCP for sending commands.
- [X] Basic two-way communication between Oculus and the mobile app.
- [X] Streaming from Unity VR game (which supports Chee’s game) to a custom website or a desktop app.
  - Expected deliverables: Communication channel prototype, two devices can send basic commands and messages through the same WiFi connection.

## Week 4: Backend Development - Core features: Buttons
- [X] Develop algorithm and logistics for customizing and saving settings.
- [X] Integrate setting customization feature to UI.
  - Expected deliverables: Keybinding system on mobile app, change settings locally on the mobile app with UI.

## Week 5: Backend Development - API (need to work with Chee)
- [X] Develop API and functions that will connect button functions on the app to the Oculus.
- [X] Allow users to send setting and key binding commands directly within the app.
- [X] Display the stream on the mobile app instead of the desktop.
  - Expected deliverables: Pressing the button on the mobile app will send a command to the connected device.

## Week 6: Backend Development - Core Features: Profiles Stored Locally
- [X] Create functionality within the app to manage user profiles, including adding, removing, and switching profiles.
- [X] Use database and SQLite to store/switch different profiles and settings.
  - Expected deliverables: Settings are dynamically adjustable and stored locally on the device.


# Phase 2

## Week 1: Sync Profiles Through the Cloud
- [ ] ~~Login/sign-up accounts. Store and sync data on the cloud.~~
- [ ] ~~Integrate cloud database for storing and managing user and patient profiles.~~

## Week 2: Which Device to Connect
- [x] Give a list of devices that are connected to the same network, and pick which one to connect.
- [x] Add UI for this feature.

## Week 3: Auto-update UI and Buttons (need to work with Chee)
- [X] The UI for game selections or the keybindings on the mobile app will automatically change based on updates in the game.

## Week 4: Assistive and Communication Technology (need to work with Chee)
- [x] Receive messages/requests sent from the headset.
- [x] Display as a notification on the phone.

## Week 5: Cross-Platform Development
- [ ] Use Flutter to create a cross-platform version of the app for Android.
- [ ] Ensure feature parity and seamless user experience across both iOS and Android.
  - Expected deliverables: Android version of the app, cross-platform testing.

## Week 6: Casting Optimization
- [ ] Handle reconnect issues, lag, authentication, etc.
