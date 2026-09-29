import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:xogo_mobile_app/env/colors.dart';
import 'package:xogo_mobile_app/game_data.dart';
import 'package:xogo_mobile_app/tcp_client_helper.dart';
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

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Device Connection',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: xogoBlue,
        iconTheme: const IconThemeData(
          color:
              Colors.white, // This will change the back button color to white
        ),
      ),
          backgroundColor: Colors.white, // Set Scaffold background color to white
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (gameData.connectionStatus == ConnectionTriState.connected)
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Padding(
                  padding: EdgeInsets.all(15.0),
                  child: Text(
                    'Connected Device',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                    textAlign: TextAlign.left,
                  ),
                ),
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

          Container(
            padding: const EdgeInsets.all(16.0),
            decoration: BoxDecoration(
              color: Colors.white,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Discovered Device',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
                ),
                OutlinedButton.icon(
                  onPressed: () async {
                    gameData.clearDevices();
                  },
                  style: OutlinedButton.styleFrom(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 0),
                    foregroundColor:
                        const Color.fromARGB(255, 42, 42, 42), // Text color
                    backgroundColor: Colors
                        .white, // Background color (optional for OutlinedButton)
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                    side: BorderSide(
                        color: Colors.black), // Border color and width
                  ),
                  label: const Text(
                    'Refresh list',
                    style: TextStyle(color: Colors.black),
                  ),
                ),
              ],
            ),
          ),
          //const SizedBox(height: 20),

          Expanded(
            child: ListView.builder(
              itemCount: devicesToShow.length,
              itemBuilder: (context, index) {
                final device = devicesToShow[index];
                return DeviceTile(
                  deviceName: device['name']!, // Device name
                  ipAddress: device['ip']!, // IP address
                  buttonLabel: 'Connect',
                  onSelect: () {
                    gameData.selectDevice(
                        device['ip']!, device['name']!, tcpClient, context);
                    Navigator.pop(context);
                  },
                );
              },
            ),
          ),
        ],
      ),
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
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 16.0),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 10.0),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withValues(alpha: 0.3),
              spreadRadius: 2,
              blurRadius: 5,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  deviceName,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  ipAddress,
                  style: const TextStyle(
                    fontSize: 14,
                    color: Colors.grey,
                  ),
                ),
              ],
            ),
            ElevatedButton(
              onPressed: onSelect,
              style: ElevatedButton.styleFrom(
                backgroundColor: xogoBlue,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 5),
              ),
              child: Text(
                buttonLabel,
                style: const TextStyle(
                    fontSize: 16,
                    color: Colors.white,
                    fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
