import 'dart:io';
import 'dart:typed_data';
import 'dart:async';
import 'dart:collection';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart'; // Required for compute()
import 'package:xogo_mobile_app/udp_socket_manager.dart';
import 'package:image/image.dart' as img; // Add image package for decoding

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

  Map<int, Uint8List> packetBuffer = {};
  int? totalPackets;

  @override
  void initState() {
    super.initState();
    setupUDP();
    _displayTimer = Timer.periodic(const Duration(milliseconds: 16), (timer) {
      if (imageQueue.isNotEmpty) {
        updateDisplayImage(imageQueue.removeFirst());
      }
    });
  }

  void setupUDP() async {
    final manager = UDPSocketManager();
    manager.onDataReceived = processData;

    try {
      await manager.bindSockets();
    } catch (e) {
      print("Error binding socket: $e");
    }
  }

  void processData(Uint8List data) {
    if (data.length >= 3) {
      int packetIndex = data[0];
      int total = data[1];
      int marker = data[2];

      if (marker != 1) {
        return; // Skip packets without the proper marker
      }

      if (totalPackets == null) {
        totalPackets = total;
      }

      packetBuffer[packetIndex] = data.sublist(3);

      if (packetBuffer.length == totalPackets) {
        reconstructImage();
      }
    }
  }

  void reconstructImage() {
    if (totalPackets == null) return;

    List<int> buffer = [];
    for (int i = 0; i < totalPackets!; i++) {
      if (packetBuffer[i] != null) {
        buffer.addAll(packetBuffer[i]!);
      } else {
        // Handle missing packets if necessary
        print("Missing packet $i");
        return;
      }
    }

    Uint8List imageData = Uint8List.fromList(buffer);
    imageQueue.add(imageData);

    packetBuffer.clear();
    totalPackets = null;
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

  // Image decoding function
  static Uint8List decodeImage(Uint8List data) {
    img.Image? image = img.decodeImage(data);
    if (image != null) {
      return Uint8List.fromList(img.encodeJpg(image));
    }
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
    UDPSocketManager().closeVideoSocket();
    _displayTimer?.cancel();
    _noDataTimer?.cancel();
    super.dispose();
  }
}
