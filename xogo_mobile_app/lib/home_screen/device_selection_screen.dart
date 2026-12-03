import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:xogo_mobile_app/game_data.dart';
import 'package:xogo_mobile_app/tcp_client_helper.dart';
import 'package:xogo_mobile_app/theme/aa_widgets.dart';
import 'package:xogo_mobile_app/udp_socket_manager.dart';

class DeviceSelectionScreen extends StatefulWidget {
  const DeviceSelectionScreen({super.key});

  @override
  State<DeviceSelectionScreen> createState() => _DeviceSelectionScreenState();
}

class _DeviceSelectionScreenState extends State<DeviceSelectionScreen> {
  @override
  void initState() {
    super.initState();

    // Bind the UDP sockets when the screen is initialized
    WidgetsBinding.instance.addPostFrameCallback((_) {
      UDPSocketManager().bindSockets(context);
    });
  }

  @override
  void dispose() {
    // Close the UDP sockets when the screen is disposed
    UDPSocketManager().closeDiscoverySocket();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final gameData = Provider.of<GameData>(context);
    final tcpClient = Provider.of<TcpClientHelper>(context, listen: false);
    // Get the list of devices excluding the connected one
    final devicesToShow = gameData.detectedDevices
        .where((device) => device['ip'] != gameData.selectedDeviceIP)
        .toList();

    return AaPage(
      title: 'Device Connection',
      trailing: CupertinoButton(
        padding: EdgeInsets.zero,
        onPressed: gameData.clearDevices,
        child: const Text('Refresh list'),
      ),
      children: [
        if (gameData.connectionStatus == ConnectionTriState.connected)
          AaSection(
            header: 'Connected Device',
            children: [
              DeviceTile(
                deviceName: gameData.selectedDeviceName ?? 'Unknown Device',
                ipAddress: gameData.selectedDeviceIP ?? 'Unknown IP',
                buttonLabel: 'Disconnect',
                onSelect: () {
                  gameData.disconnectDevice(tcpClient);
                },
              ),
            ],
          ),
        AaSection(
          header: 'Discovered Device',
          children: [
            if (devicesToShow.isEmpty)
              const Padding(
                padding: EdgeInsets.all(20),
                child: Center(child: CupertinoActivityIndicator()),
              ),
            for (final device in devicesToShow)
              DeviceTile(
                deviceName: device['name']!,
                ipAddress: device['ip']!,
                buttonLabel: 'Connect',
                onSelect: () {
                  gameData.selectDevice(device['ip']!, device['name']!, tcpClient, context);
                  Navigator.pop(context);
                },
              ),
          ],
        ),
      ],
    );
  }
}

class DeviceTile extends StatelessWidget {
  final String deviceName;
  final String ipAddress;
  final String buttonLabel;
  final VoidCallback onSelect;

  const DeviceTile({
    super.key,
    required this.deviceName,
    required this.ipAddress,
    required this.buttonLabel,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    return AaRow(
      leading: const AaIconTile(CupertinoIcons.device_desktop),
      title: deviceName,
      subtitle: ipAddress,
      trailing: AaPillButton(label: buttonLabel, onPressed: onSelect),
    );
  }
}
