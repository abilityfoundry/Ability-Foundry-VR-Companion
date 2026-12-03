import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:xogo_mobile_app/game_data.dart';
import 'package:xogo_mobile_app/home_screen/device_selection_screen.dart';
import 'package:xogo_mobile_app/theme/aa_widgets.dart';
import 'package:xogo_mobile_app/theme/app_theme.dart';

/// The headset this app is linked to on the Wi-Fi, as a row: its name, a
/// coloured dot for the connection, and a tap to pick another.
class ConnectedCard extends StatelessWidget {
  const ConnectedCard({super.key});

  @override
  Widget build(BuildContext context) {
    final GameData gameData = Provider.of<GameData>(context);
    final ConnectionTriState status = gameData.connectionStatus;
    final bool linked =
        status == ConnectionTriState.connected || status == ConnectionTriState.connecting;
    final Color dot = switch (status) {
      ConnectionTriState.connected => AaColors.success.resolveFrom(context),
      ConnectionTriState.connecting => AaColors.warning.resolveFrom(context),
      ConnectionTriState.idle => AaColors.danger.resolveFrom(context),
    };
    return AaRow(
      leading: const AaIconTile(CupertinoIcons.device_desktop),
      title: 'Device',
      subtitle: linked ? (gameData.selectedDeviceName ?? 'Connected') : 'Not Connected',
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          AaStatusDot(dot),
          const SizedBox(width: 8),
          Icon(CupertinoIcons.chevron_right,
              size: 16, color: AaColors.secondaryLabel.resolveFrom(context)),
        ],
      ),
      onTap: () => Navigator.push(
        context,
        CupertinoPageRoute(builder: (context) => const DeviceSelectionScreen()),
      ),
    );
  }
}
