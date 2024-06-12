import 'package:flutter/material.dart';
import 'package:network_info_plus/network_info_plus.dart';
import 'package:provider/provider.dart';
import 'package:xogo_mobile_app/tcp_client_helper.dart';
import 'package:xogo_mobile_app/udp_socket_manager.dart';
import 'game_data.dart';

class DeviceScreen extends StatefulWidget {
  const DeviceScreen({super.key, required this.onItemTapped, required this.tcpClient});
  final TcpClientHelper tcpClient; 
  final Function(int) onItemTapped;

  @override
  _DeviceScreenState createState() => _DeviceScreenState();
}

class _DeviceScreenState extends State<DeviceScreen> {
  @override
  void initState() {
    super.initState();

    // Bind the sockets when the screen is initialized
    WidgetsBinding.instance.addPostFrameCallback((_) {
        UDPSocketManager().bindSockets(context);
    });
  }

  // todo: display wifi info 
  @override
  void dispose() {
    UDPSocketManager().closeDiscoverySocket();
    super.dispose();
  }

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
                    Text('Connection Status: ${_getConnectionStatusText(gameData.connectStatus)}',
                      style: TextStyle(
                        fontWeight: FontWeight.bold, fontSize: 20)),
                    Text(gameData.currentPlaying,  // current playing game's name 
                      style: TextStyle(color: Colors.black)),
                  ],
                ),
              ),
              IconButton(
                icon: Icon(Icons.play_circle_fill, size: 50),
                onPressed: () => widget.onItemTapped(1),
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
          child: ListView.builder(
            itemCount: gameData.detectedDevices.length,
            itemBuilder: (context, index) {
              return DeviceTile(
                deviceName: gameData.detectedDevices[index],
                onSelect: () {
                  var deviceIP = gameData.detectedDevices[index].trim();
                  widget.tcpClient.connect(deviceIP, context);
                  gameData.selectDevice(deviceIP);
                },
              );
            },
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
               Text('Searching for devices on: wifi name',
                style: TextStyle(color: Colors.white)),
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
      ],
    );
  }

  String _getConnectionStatusText(ConnectionTriState status) {
    switch (status) {
      case ConnectionTriState.idle:
        return 'Idle';
      case ConnectionTriState.connecting:
        return 'Connecting';
      case ConnectionTriState.connected:
        return 'Connected';
      default:
        return 'Unknown';
    }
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
          elevation: 5,  // Added elevation
        ),
      ),
    );
  }
}
