import 'dart:io';
import 'dart:async';
import 'dart:typed_data';
import 'dart:collection';
import 'package:flutter/material.dart';

class UDPImageStream extends StatefulWidget {
  const UDPImageStream({super.key});

  @override
  _UDPImageStreamState createState() => _UDPImageStreamState();
}

class _UDPImageStreamState extends State<UDPImageStream> {
  late RawDatagramSocket udpSocket;
  Uint8List? displayImage;
  Queue<Uint8List> imageQueue = Queue<Uint8List>();
  DateTime? lastUpdateTime;
  Timer? _displayTimer;
  Timer? _noDataTimer;

  @override
  void initState() {
    super.initState();
    setupUDP();
    _displayTimer = Timer.periodic(const Duration(milliseconds: 100), (timer) {
      if (imageQueue.isNotEmpty) {
        setState(() {
          displayImage = imageQueue.removeFirst();
        });
      }
    });
  }

  void setupUDP() async {
    try {
      udpSocket = await RawDatagramSocket.bind(InternetAddress.anyIPv4, 8051);
      udpSocket.listen((RawSocketEvent event) {
        if (event == RawSocketEvent.read) {
          Datagram? dg = udpSocket.receive();
          if (dg != null) {
            processData(dg.data);
            resetNoDataTimeout();
          }
        }
      });
    } catch (e) {
      print('Failed to bind socket: $e');
    }
  }

  void processData(Uint8List data) {
    // Assuming each packet might be a complete image
    if (isCompleteImage(data)) {
      imageQueue.add(data);
    }
  }

  bool isCompleteImage(List<int> data) {
    // Adjust this method if possible to check for image completion more accurately
    return data.length >= 4500;
  }

  void resetNoDataTimeout() {
    _noDataTimer?.cancel();
    _noDataTimer = Timer(const Duration(seconds: 3), () {
      setState(() {
        displayImage = null;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(width: 400, height: 320,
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
    udpSocket.close();
    _displayTimer?.cancel();
    _noDataTimer?.cancel();
    super.dispose();
  }
}
