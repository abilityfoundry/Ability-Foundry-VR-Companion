import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:xogo_mobile_app/game_data.dart';
import 'package:xogo_mobile_app/home_screen/device_selection_screen.dart';

class ConnectedCard extends StatelessWidget {
  const ConnectedCard({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final gameData = Provider.of<GameData>(context);
    final isConnectedOrConnecting = gameData.connectionStatus == ConnectionTriState.connected ||
        gameData.connectionStatus == ConnectionTriState.connecting;

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            spreadRadius: 2,
            blurRadius: 5,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
        child: _buildDeviceConnectionRow(
          context,
          isConnectedOrConnecting
              ? gameData.selectedDeviceName ?? "Connected"
              : "Not Connected",
          _getConnectionStatusColor(gameData.connectionStatus),
        ),
      ),
    );
  }

  Widget _buildDeviceConnectionRow(BuildContext context, String statusText, Color statusColor) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: const [
            Icon(Icons.devices, color: Colors.black54),
            SizedBox(width: 8),
            Text(
              'Device',
              style: TextStyle(fontSize: 16),
            ),
          ],
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            Text(
              statusText,
              style: const TextStyle(fontSize: 16),
            ),
            const SizedBox(width: 5),
            Container(
              width: 7,
              height: 7,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: statusColor,
              ),
            ),
            IconButton(
              icon: const Icon(Icons.chevron_right, size: 20),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const DeviceSelectionScreen(),
                  ),
                );
              },
            ),
          ],
        ),
      ],
    );
  }

  Color _getConnectionStatusColor(ConnectionTriState status) {
    switch (status) {
      case ConnectionTriState.idle:
        return Colors.red;
      case ConnectionTriState.connecting:
        return Colors.yellow;
      case ConnectionTriState.connected:
        return Colors.green;
      default:
        return Colors.grey;
    }
  }
}
