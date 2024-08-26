import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:xogo_mobile_app/game_data.dart';
import 'package:xogo_mobile_app/tcp_client_helper.dart';

class DeviceSelectionScreen extends StatelessWidget {
  const DeviceSelectionScreen({super.key, required this.tcpClient});
  final TcpClientHelper tcpClient;
  @override
  Widget build(BuildContext context) {
    final gameData = Provider.of<GameData>(context);
    return Scaffold(
      appBar: AppBar(
        title: Text('Device Selection!!!'),
      ),
      body: Column(
        children: [
          Container(
            padding: EdgeInsets.all(16.0),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.withOpacity(0.5),
                  spreadRadius: 2,
                  blurRadius: 5,
                  offset: Offset(0, 3),
                ),
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Searching for devices on: wifi name',
                    style: TextStyle(color: Colors.black)),
                IconButton(
                  icon: Icon(Icons.refresh),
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
            child: Text('Detected device: ', style: TextStyle(color: Colors.black)),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: gameData.detectedDevices.length,
              itemBuilder: (context, index) {
                return DeviceTile(
                  deviceName: gameData.detectedDevices[index],
                  onSelect: () {
                    var deviceIP = gameData.detectedDevices[index].trim();
                    gameData.selectDevice(deviceIP, tcpClient, context);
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
  const DeviceTile({super.key, required this.deviceName, required this.onSelect});
  final String deviceName;
  final VoidCallback onSelect;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      tileColor: Colors.blue.shade200,
      title: Text(deviceName, style: TextStyle(color: Colors.white)),
      trailing: ElevatedButton(
        onPressed: onSelect,
        child: Text('Connect', style: TextStyle(color: Colors.white)),
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.blue,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(30),
          ),
          elevation: 5, // Added elevation
        ),
      ),
    );
  }
}
