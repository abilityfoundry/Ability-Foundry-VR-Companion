import 'dart:io';
import 'dart:typed_data';
import 'dart:async';
import 'dart:collection';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart'; // Required for compute()
import 'package:xogo_mobile_app/udp_socket_manager.dart';

class UDPImageStream extends StatefulWidget {
  const UDPImageStream({super.key});

  @override
  _UDPImageStreamState createState() => _UDPImageStreamState();
}

class _UDPImageStreamState extends State<UDPImageStream> {
  Uint8List? displayImage;
  Queue<Uint8List> imageQueue = Queue<Uint8List>();
  Timer? _displayTimer;
  Timer? _noDataTimer;

  @override
  void initState() {
    super.initState();
    setupUDP();
    _displayTimer = Timer.periodic(const Duration(milliseconds: 16), (timer) {  // Improved to update at 60fps
      if (imageQueue.isNotEmpty) {
        updateDisplayImage(imageQueue.removeFirst());
      }
    });
  }

  void setupUDP() async {
    final manager = UDPSocketManager();
    try {
      await manager.bindSocket();
      manager.udpSocket?.listen((RawSocketEvent event) {
        if (event == RawSocketEvent.read) {
          Datagram? dg = manager.udpSocket?.receive();
          if (dg != null) {
            processData(dg.data);
            resetNoDataTimeout();
          }
        }
      });
    } catch (e) {
      print("Error binding socket: $e");
    }
  }

  void processData(Uint8List data) {
    if (isCompleteImage(data)) {
      imageQueue.add(data);
    }
  }

  bool isCompleteImage(List<int> data) {
    // print(data.length);
    return data.length >= 2000; // Simplified check for data completeness
  }

  void resetNoDataTimeout() {
    _noDataTimer?.cancel();
    _noDataTimer = Timer(const Duration(seconds: 3), () {
      setState(() {
        displayImage = null;
      });
    });
  }

  void updateDisplayImage(Uint8List imageData) {
    // Decode the image in the background isolate
    compute(decodeImage, imageData).then((decodedImage) {
      setState(() {
        displayImage = decodedImage;
      });
    });
  }

  // Simulated function for image decoding, replace with actual decoding logic
  static Uint8List decodeImage(Uint8List data) {
    // Placeholder for image decoding logic
    return data;
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 400,
      height: 320,
      child: Center(
        child: displayImage != null 
          ? Image.memory(displayImage!)
          : Container(
              width: 400,
              height: 300,
              color: Colors.grey[300],
              child: const Center(
                child: CircularProgressIndicator(),
              ),
            ),
      ),
    );
  }

  @override
  void dispose() {
    UDPSocketManager().closeSocket();
    _displayTimer?.cancel();
    _noDataTimer?.cancel();
    super.dispose();
  }
}
