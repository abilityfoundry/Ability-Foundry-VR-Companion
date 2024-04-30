import 'dart:io';
import 'dart:async';
import 'dart:typed_data';
import 'package:flutter/material.dart';

class UDPImageStream extends StatefulWidget {
  const UDPImageStream({super.key});

  @override
  _UDPImageStreamState createState() => _UDPImageStreamState();
}

class _UDPImageStreamState extends State<UDPImageStream> {
  late RawDatagramSocket udpSocket;
  Uint8List? displayImage;
  List<int> imageData = [];  // This will now only be used for display
  List<int> bufferData = [];  // New buffer to accumulate incoming data
  DateTime? lastUpdateTime;
  Timer? _noDataTimer;

  @override
  void initState() {
    super.initState();
    setupUDP();
  }

  void setupUDP() async {
    try {
      udpSocket = await RawDatagramSocket.bind(InternetAddress.anyIPv4, 8051);
      udpSocket.listen((RawSocketEvent event) {
        if (event == RawSocketEvent.read) {
          Datagram? dg = udpSocket.receive();
          if (dg != null) {
            processData(dg.data);
            resetNoDataTimeout();  // Reset the timeout timer each time data is received
          }
        }
      });
    } catch (e) {
      print('Failed to bind socket: $e');
    }
  }

  void processData(Uint8List data) {
    bufferData.addAll(data);
    if (isCompleteImage(bufferData)) {
      if (lastUpdateTime == null || DateTime.now().difference(lastUpdateTime!) > Duration(milliseconds: 50)) {
        Uint8List imageToShow = Uint8List.fromList(bufferData);
        setState(() {
          displayImage = imageToShow;
          lastUpdateTime = DateTime.now();
        });
        imageData = List.from(bufferData);
        bufferData.clear();
      }
    }
  }

  bool isCompleteImage(List<int> data) {
    return data.length >= 3500;  // Adjust based on actual image size
  }

  void resetNoDataTimeout() {
    _noDataTimer?.cancel();
    _noDataTimer = Timer(Duration(seconds: 3), () {  // Change duration as needed
      setState(() {
        displayImage = null;  // Hide the image and show the progress indicator
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: displayImage != null ? Image.memory(displayImage!) : CircularProgressIndicator(),
      ),
    );
  }

  @override
  void dispose() {
    udpSocket.close();
    _noDataTimer?.cancel();  // Make sure to cancel the timer on dispose
    super.dispose();
  }
}
