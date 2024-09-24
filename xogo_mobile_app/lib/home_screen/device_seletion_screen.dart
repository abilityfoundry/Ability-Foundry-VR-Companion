import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:xogo_mobile_app/game_data.dart';
import 'package:xogo_mobile_app/tcp_client_helper.dart';
import 'package:xogo_mobile_app/udp_socket_manager.dart';

class DeviceSelectionScreen extends StatefulWidget {
  const DeviceSelectionScreen({super.key, required this.tcpClient});
  final TcpClientHelper tcpClient;

   @override
  _DeviceSelectionScreenState createState() => _DeviceSelectionScreenState();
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
    return Scaffold(
      appBar: AppBar(
        title: const Text('Device Selection'),
      ),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16.0),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.withOpacity(0.5),
                  spreadRadius: 2,
                  blurRadius: 5,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Searching for devices on: wifi name',
                    style: TextStyle(color: Colors.black)),
                IconButton(
                  icon: const Icon(Icons.refresh),
                  onPressed: () {
                    gameData.clearDevices();
                    // Optionally, you can trigger a refresh here
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          const Align(
            alignment: Alignment.centerLeft,
            child: Text('Detected devices:', style: TextStyle(color: Colors.black)),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: gameData.detectedDevices.length,
              itemBuilder: (context, index) {
                final device = gameData.detectedDevices[index];
                return DeviceTile(
                  deviceName: device['name']!, // Device name
                  ipAddress: device['ip']!, // IP address
                  onSelect: () {
                    gameData.selectDevice(device['ip']!, widget.tcpClient, context);
                    Navigator.pop(context);
                  },
                );
              },
            ),
          ),
          ElevatedButton(
            onPressed: () {
              // Trigger device search or any other action
            },
            child: const Text('Search for Devices'),
          ),
        ],
      ),
    );
  }
}

class DeviceTile extends StatelessWidget {
  final String deviceName;
  final String ipAddress;
  final VoidCallback onSelect;

  const DeviceTile({
    Key? key,
    required this.deviceName,
    required this.ipAddress,
    required this.onSelect,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return ListTile(
      tileColor: Colors.blue.shade200,
      title: Text(
        deviceName,
        style: const TextStyle(color: Colors.white),
      ),
      subtitle: Text(
        ipAddress,
        style: const TextStyle(color: Colors.white70),
      ),
      trailing: ElevatedButton(
        onPressed: onSelect,
        child: const Text(
          'Connect',
          style: TextStyle(color: Colors.white),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.blue,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(30),
          ),
          elevation: 5,
        ),
      ),
    );
  }
}
