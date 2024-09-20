import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:xogo_mobile_app/aac_screen/todo_list.dart';
import 'package:xogo_mobile_app/bottom_sheet_profiles_updated.dart';
import 'package:xogo_mobile_app/device_seletion_screen.dart';
import 'package:xogo_mobile_app/game_data.dart';
import 'package:xogo_mobile_app/tcp_client_helper.dart';
import 'package:xogo_mobile_app/top_app_bar.dart';
import 'package:xogo_mobile_app/udp_socket_manager.dart';

class DeviceScreenUpdated extends StatefulWidget {
  const DeviceScreenUpdated(
      {super.key, required this.onItemTapped, required this.tcpClient});
  final TcpClientHelper tcpClient;
  final Function(int) onItemTapped;

  @override
  _DeviceScreenUpdatedState createState() => _DeviceScreenUpdatedState();
}

class _DeviceScreenUpdatedState extends State<DeviceScreenUpdated> {
  final PageController _pageController = PageController();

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
    return Scaffold(
      appBar: TopAppBar(onItemTapped: widget.onItemTapped,), // Add the TopAppBar here
      body: PageView(
        controller: _pageController,
        children: [
          _buildMainPage(gameData),
          _buildDeviceSelection(gameData),
        ],
      ),
    );
  }

  Widget _buildMainPage(GameData gameData) {
    return Column(
      children: [
        _buildStyledContainer(
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        CircleAvatar(
                          radius: 20,
                          backgroundColor: Colors.grey.shade300,
                          child: Icon(Icons.person, color: Colors.white),
                        ),
                        SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'Device: ${gameData.selectedDevice} (${_getConnectionStatusText(gameData.connectStatus)})',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        SizedBox(width: 5),
                        Container(
                          width: 10,
                          height: 10,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: _getConnectionStatusColor(
                                gameData.connectStatus),
                          ),
                        ),
                        IconButton(
                          icon: Icon(Icons.chevron_right, size: 24),
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => DeviceSelectionScreen(
                                    tcpClient: widget.tcpClient),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                    Row(
                      children: [
                        Text(
                          'Profile:  ',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        BottomSheetProfilesUpdated(tcpClient: widget.tcpClient),
                      ],
                    ),
                    Row(
                      children: [
                        Text(
                          'Playing: ${gameData.currentPlaying}', // current playing game's name
                          style: TextStyle(color: Colors.black),
                        ),
                        Spacer(),
                        ElevatedButton(
                          onPressed: () => widget.onItemTapped(1),
                          child: Text('Cast'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.grey.shade300,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: 10),
        Expanded(
          child: _buildStyledContainer(
            child: Stack(
              children: [
                Positioned(
                  top: 0,
                  right: 0,
                  child: ElevatedButton(
                    onPressed: () => widget.onItemTapped(2),
                    child: Text('Go to AAC'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.grey.shade300,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                ),
                TodoList(),
              ],
            ),
          ),
        ),
        SizedBox(height: 10),
        Expanded(
          child: _buildStyledContainer(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('(TBD) User settings，control button',
                    style: TextStyle(color: Colors.black)),
                IconButton(
                  icon: Icon(Icons.settings),
                  onPressed: () {
                    // Optionally, you can trigger a refresh here
                  },
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDeviceSelection(GameData gameData) {
    return Column(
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
          child:
              Text('Detected device: ', style: TextStyle(color: Colors.black)),
        ),
        Expanded(
          child: ListView.builder(
            itemCount: gameData.detectedDevices.length,
            itemBuilder: (context, index) {
              return DeviceTile(
                deviceName: gameData.detectedDevices[index],
                onSelect: () {
                  var deviceIP = gameData.detectedDevices[index].trim();
                  gameData.selectDevice(deviceIP, widget.tcpClient, context);
                  _pageController.jumpToPage(0);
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

  Widget _buildStyledContainer({required Widget child}) {
    return Padding(
      padding: EdgeInsets.all(10.0), // Add padding around the container
      child: Container(
        padding: EdgeInsets.all(16.0),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.5),
              spreadRadius: 2,
              blurRadius: 5,
              offset: Offset(0, 3),
            ),
          ],
          border: Border.all(color: Colors.black), // Added black outline
        ),
        child: child,
      ),
    );
  }
}

class DeviceTile extends StatelessWidget {
  const DeviceTile(
      {super.key, required this.deviceName, required this.onSelect});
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
