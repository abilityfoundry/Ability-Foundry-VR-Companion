import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'game_data.dart';

class DeviceScreen extends StatelessWidget {
  const DeviceScreen({super.key, required this.onItemTapped});

final Function(int) onItemTapped;
  @override
  Widget build(BuildContext context) {
    final gameData = Provider.of<GameData>(context);
    return Column(
        children: [
          Container(
            decoration: BoxDecoration(
              color: Colors.blue.shade300,
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.withOpacity(0.5),
                  spreadRadius: 2,
                  blurRadius: 5,
                  offset: Offset(0, 3),
                ),
              ],
            ),
            padding: EdgeInsets.all(16.0),
            child: Row(
              children: [
                 Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Connected: XXX\'s Oculus',
                          style: TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 20)),
                      Text(gameData.currentPlaying,  //current playing game's name 
                          style: TextStyle(color: Colors.black)),
                    ],
                  ),
                ),
                IconButton(
                  icon: Icon(Icons.play_circle_fill, size: 50),
                  onPressed: () => onItemTapped(1),
                )
              ],
            ),
          ),
          const SizedBox(height: 10),
          const Align(
            alignment: Alignment.centerLeft,
            child: Text('Detected device: ',
                style: TextStyle(color: Colors.black)),
          ),
          Expanded(
            child: ListView(
              children: const [
                DeviceTile(deviceName: 'yyy\'s Oculus'),
                DeviceTile(deviceName: 'zzz\'s Oculus'),
                DeviceTile(deviceName: 'aaa\'s Oculus'),
                DeviceTile(deviceName: 'bbb\'s Oculus'),
              ],
            ),
          ),
          Container(
            decoration: BoxDecoration(
              color: Colors.blue.shade300,
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.withOpacity(0.5),
                  spreadRadius: 2,
                  blurRadius: 5,
                  offset: Offset(0, -3),  // Negative spread direction
                ),
              ],
            ),
            padding: EdgeInsets.all(16.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Searching for devices on: WiFi_name',
                    style: TextStyle(color: Colors.white)),
                IconButton(
                  icon: Icon(Icons.refresh),
                  onPressed: () {},
                ),
              ],
            ),
          ),
        ],
      );
  }

  
}

class DeviceTile extends StatelessWidget {
  const DeviceTile({super.key, required this.deviceName});
  final String deviceName;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      tileColor: Colors.blue.shade200,
      title: Text(deviceName, style: TextStyle(color: Colors.white)),
      trailing: ElevatedButton(
        onPressed: () {},
        child: Text('connect', style: TextStyle(color: Colors.white)),
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.blue,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(30),
          ),
          elevation: 5,  // Added elevation
        ),
      ),
    );
  }
}
