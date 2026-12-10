import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:showcaseview/showcaseview.dart';
import 'package:xogo_mobile_app/game_data.dart';
import 'package:xogo_mobile_app/home_screen/connected_card.dart';
import 'package:xogo_mobile_app/home_screen/device_selection_screen.dart';
import 'package:xogo_mobile_app/keyboard_icon_button.dart';
import 'package:xogo_mobile_app/theme/aa_widgets.dart';
import 'package:xogo_mobile_app/webrtc/bottom_sheet_menu.dart';
import 'package:xogo_mobile_app/webrtc/game_control_area_updated.dart';
import 'package:xogo_mobile_app/webrtc/game_setting_button.dart';
import 'package:xogo_mobile_app/webrtc/switch_profile_button_new.dart';
import 'package:xogo_mobile_app/webrtc/webrtc_video_receiver.dart';

/// Live view and remote control of the headset on the same Wi-Fi.
class CastingScreen extends StatelessWidget {
  const CastingScreen({
    super.key,
    required this.onItemTapped,
    required this.connectDeviceShowcaseKey,
  });

  final Function(int) onItemTapped;
  final GlobalKey connectDeviceShowcaseKey;

  // One video view for both layouts, so its stream survives a change of state.
  static final GlobalKey _videoKey = GlobalKey();

  static void _openDevices(BuildContext context) {
    Navigator.push(
      context,
      CupertinoPageRoute(builder: (context) => const DeviceSelectionScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final GameData gameData = Provider.of<GameData>(context);
    final ConnectionTriState status = gameData.connectionStatus;
    final bool connected = status == ConnectionTriState.connected ||
        status == ConnectionTriState.connecting;

    return AaPage(
      title: 'VR Preview',
      // The video and every control should fit without scrolling.
      largeTitle: false,
      children: [
        if (connected) ...[
          AaSection(
            children: [
              AaRow(
                leading: const CircleAvatar(
                  radius: 20,
                  backgroundImage: AssetImage('assets/images/profile.png'),
                ),
                title: gameData.currentProfile.isEmpty ? 'Guest Player' : gameData.currentProfile,
                trailing: const SwitchProfileButtonNew(),
              ),
              AaRow(
                leading: const AaIconTile(CupertinoIcons.gamecontroller_fill),
                title: gameData.currentPlaying,
                subtitle: 'Playing a game for ${gameData.timerDisplay}',
                trailing: const GameSettingButton(),
              ),
              const ConnectedCard(),
            ],
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Stack(
              children: [
                WebRTCVideoReceiver(key: _videoKey),
                const Positioned(top: 10, left: 10, child: BottomSheetMenu()),
                // Only when the game asks for typing; otherwise it would do nothing.
                if (gameData.needKeyboard)
                  const Positioned(
                      top: 10, right: 10, child: KeyboardIconButton()),
              ],
            ),
          ),
          const GameControlAreaUpdated(),
        ] else ...[
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: WebRTCVideoReceiver(key: _videoKey),
          ),
          AaEmptyState(
            message:
                'Connect to your VR device and start playing with friends or family for endless fun!',
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: Showcase(
              key: connectDeviceShowcaseKey,
              description: 'You can connect your device here',
              child: AaButton(
                label: 'Connect to Device',
                icon: CupertinoIcons.wifi,
                onPressed: () => _openDevices(context),
              ),
            ),
          ),
        ],
      ],
    );
  }
}
