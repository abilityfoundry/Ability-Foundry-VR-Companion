import 'package:flutter/material.dart';
import 'package:xogo_mobile_app/device_screen_updated.dart';
import 'package:xogo_mobile_app/game_data.dart';
import 'package:xogo_mobile_app/tcp_client_helper.dart'; // Import your DeviceTile widget file

class DeviceSelectionPage extends StatelessWidget {
  final GameData gameData;
  final TcpClientHelper tcpClient;

  const DeviceSelectionPage({
    Key? key,
    required this.gameData,
    required this.tcpClient,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Device Selection'),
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
            child: Text(
              'Detected device: ',
              style: TextStyle(color: Colors.black),
            ),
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
