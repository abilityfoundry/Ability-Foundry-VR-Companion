import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'dart:async';
import 'dart:collection';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart'; // Required for compute()
import 'package:xogo_mobile_app/udp_socket_manager.dart';
import 'package:image/image.dart' as img; // Add image package for decoding
import 'package:provider/provider.dart';
import 'game_data.dart';

typedef Payload = Uint8List;



class PacketBuffer {
  // FIXME: handle the super laggy case

  int count = 0;
  // final int absoluteId;
  final List<Payload?> buffers;

  PacketBuffer(int totalPackets) : buffers = List.filled(totalPackets, null);

  void operator []= (int packetIndex, Payload payload) {
    count ++;
    buffers[packetIndex] = payload;
  }

  List<Payload>? getCompletedBuffer() {
    return (
      count == buffers.length 
      ? buffers.cast()
      : null 
    );
  }

}

class UDPImageStream extends StatefulWidget {
  const UDPImageStream({super.key});

  @override
  _UDPImageStreamState createState() => _UDPImageStreamState();
}

class _UDPImageStreamState extends State<UDPImageStream> {
  static const int deviceIdentifierLength = 16; // Ensure this length matches the identifier length
  static const int frameBufferLength = 20; 
  Uint8List? displayImage;
  Queue<Uint8List> imageQueue = Queue<Uint8List>();
  Timer? _displayTimer;
  Timer? _noDataTimer;

  List<PacketBuffer?> packetBuffers = List.filled(frameBufferLength, null);

  @override
  void initState() {
    super.initState();
    setupUDP();
    // _displayTimer = Timer.periodic(const Duration(milliseconds: 16), (timer) {
    //   if (imageQueue.isNotEmpty) {
    //     updateDisplayImage();
    //   }
    // });
  }

  void setupUDP() async {
    final manager = UDPSocketManager();
    manager.onDataReceived = (data) {
      if (!mounted) return; // Ensure the widget is still mounted
      
      final selectedDevice = Provider.of<GameData>(context, listen: false).selectedDevice;
      if (selectedDevice != null && data.length > deviceIdentifierLength + 3) {
        final identifierBytes = data.sublist(3, 3 + deviceIdentifierLength);
        final identifier = utf8.decode(identifierBytes).trim();
        //print('Received identifier: "$identifier" selected device: "$selectedDevice"');
        if (identifier == selectedDevice.trim()) {
          //print('Processing data from selected device: $selectedDevice');
          processData(data);
        } else {
          //print('Ignoring data from identifier: $identifier');
        }
      }
    };

    try {
      await manager.bindSockets(context);
    } catch (e) {
      print("Error binding socket: $e");
    }
  }

  void processData(Uint8List data) {
    //print(mounted);
    if (!mounted) return; // Ensure the widget is still mounted
    print(data.length);
    if (data.length >= 3) {
      int packetIndex = data[0];
      int totalPackets = data[1];
      int frameId = data[2];

      var bufferId = frameId  % frameBufferLength;
      
      var packetBuffer = packetBuffers[bufferId] ??= PacketBuffer(totalPackets);

      // var packetBuffer = packetBuffers[bufferId]!;
      packetBuffer[packetIndex] = data.sublist(3 + deviceIdentifierLength);
      print('Received packet $packetIndex/$totalPackets');

      var completedBuffer = packetBuffer.getCompletedBuffer();
      if (completedBuffer != null) {
        reconstructImage(frameId, completedBuffer);
      }
    }
  }

  void reconstructImage(int frameId, List<Payload> payloads) {
    if (!mounted) return; // Ensure the widget is still mounted

    packetBuffers = {};

    compute(decodeImagePure, moved).then((jpgOutput) {
      if (mounted) {
        setState(() {
          displayImage = jpgOutput;
          print('Updated display image with length: ${jpgOutput?.length}');
        });
      }
    });
    // Uint8List imageData = Uint8List.fromList(buffer);
    // imageQueue.add(imageData);

    // packetBuffer.clear();
    // totalPackets = null;

    // print('Reconstructed image data with length: ${imageData.length}');
  }

  void resetNoDataTimeout() {
    _noDataTimer?.cancel();
    _noDataTimer = Timer(const Duration(seconds: 3), () {
      if (mounted) {
        setState(() {
          displayImage = null;
        });
      }
    });
  }

  // void updateDisplayImage(Uint8List imageData) {
  //   print('Updating display image with data length: ${imageData.length}');
  //   // Decode the image in the background isolate
  //   compute(decodeImage, imageData).then((decodedImage) {
  //     if (mounted) {
  //       setState(() {
  //         displayImage = decodedImage;
  //         print('Updated display image with length: ${decodedImage.length}');
  //       });
  //     }
  //   });
  // }

  // Image decoding function
  static Uint8List? decodeImagePure(Map<int, Uint8List> rawData) {
    var builder = BytesBuilder(copy: false);
    for (var element in rawData.values) {
      builder.add(element); 
    }
    Uint8List concatenated = builder.toBytes();
    return concatenated;
    // var decoded = img.decodeImage(concatenated);
    // print("${decoded?.height}, ${decoded?.width}");
    // return decoded != null 
    //   ? img.encodeJpg(decoded) 
    //   : null;    
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 400,
      height: 320,
      child: Center(
        child: displayImage != null
            ? Image.memory(displayImage!, gaplessPlayback: true)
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
    UDPSocketManager().closeDiscoverySocket();
    _displayTimer?.cancel();
    _noDataTimer?.cancel();
    super.dispose();
  }
}
