import 'package:flutter/material.dart';
import 'package:xogo_mobile_app/casting_screen.dart';
import 'package:xogo_mobile_app/top_app_bar.dart';

void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: DeviceScreen(),
    );
  }
}

class DeviceScreen extends StatelessWidget {
  const DeviceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: TopAppBar(),
      body: Column(
        children: [
          Container(
            color: Colors.blue.shade300,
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
                      Text('currently Playing:',
                          style: TextStyle(color: Colors.black)),
                    ],
                  ),
                ),
                IconButton(
                  icon: Icon(Icons.play_circle_fill, size: 50),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => CastingScreen()),
                    );
                  },
                )
              ],
            ),
          ),
          SizedBox(height: 10),
          Align(
            alignment: Alignment.centerLeft,
            child: Text('Detected device: ',
                style: TextStyle(color: Colors.black)),
          ),
          Expanded(
            child: ListView(
              children: [
                DeviceTile(deviceName: 'yyy\'s Oculus'),
                DeviceTile(deviceName: 'zzz\'s Oculus'),
                DeviceTile(deviceName: 'aaa\'s Oculus'),
                DeviceTile(deviceName: 'bbb\'s Oculus'),
              ],
            ),
          ),
          Container(
            color: Colors.blue.shade300,
            padding: EdgeInsets.all(16.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Searching for devices on: WiFi_name',
                    style: TextStyle(color: Colors.white)),
                IconButton(
                  icon: Icon(Icons.refresh),
                  onPressed: () {},
                ),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: BottomAppBar(
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            IconButton(icon: Icon(Icons.home), onPressed: () {
              Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => DeviceScreen()),
                    );
            }),
            IconButton(icon: Icon(Icons.play_arrow), onPressed: () {
              Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => CastingScreen()),
                    );
            }),
            IconButton(icon: Icon(Icons.info_outline), onPressed: () {}),
            IconButton(icon: Icon(Icons.person), onPressed: () {}),
          ],
        ),
      ),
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
        ),
      ),
    );
  }
}
