// udp_image_stream 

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
  final int frameId;
  int count = 0;
  final List<Payload?> buffers;

  PacketBuffer(int totalPackets, this.frameId)
      : buffers = List.filled(totalPackets, null);

  void operator []=(int packetIndex, Payload payload) {
    count++;
    if (buffers[packetIndex] != null) {
      throw Exception("We are fucked: ${packetIndex} : FID: ${frameId}");
    }
    buffers[packetIndex] = payload;
  }

  List<Payload>? getCompletedBuffer() {
    return (count == buffers.length ? buffers.cast() : null);
  }
}

class UDPImageStream extends StatefulWidget {
  const UDPImageStream({super.key});

  @override
  _UDPImageStreamState createState() => _UDPImageStreamState();
}

class _UDPImageStreamState extends State<UDPImageStream> {
  // ======================================================================
  // Constant Definition
  static const int deviceIdentifierLength = 16                            ; 
  static const int frameBufferLength      = 60                            ;
  static const int payloadOffset          = 2 + 4 + deviceIdentifierLength;

  // ======================================================================
  // Member Definition
  int? currentFrameId;
  Uint8List? displayImage;
  Timer? _displayTimer;
  Timer? _noDataTimer;
  List<PacketBuffer?> packetBuffers = List.filled(frameBufferLength, null);

  // ======================================================================
  // Method Definition
  @override
  void initState() {
    super.initState();
    setupUDP();
  }

  void setupUDP() async {
    final manager = UDPSocketManager();
    manager.onDataReceived = (data) {
      if (!mounted) return; // Ensure the widget is still mounted

      final selectedDevice =
          Provider.of<GameData>(context, listen: false).selectedDevice;
      if (selectedDevice != null && data.length > deviceIdentifierLength + 6) {
        final identifierBytes = data.sublist(6, 6 + deviceIdentifierLength);
        final identifier = utf8.decode(identifierBytes).trim();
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
    if (!mounted) return;
    //print(data.length);
    int packetIndex = data[0];
    int totalPackets = data[1];
    int frameId = ByteData.sublistView(data, 2, 2 + 4).getUint32(0);
    if (currentFrameId != null && 
        frameId + frameBufferLength < currentFrameId! ) {
      // discard extremely stale packets
      return;
    }

    var bufferId = frameId % frameBufferLength;
    // print("$bufferId/$frameId/$frameBufferLength");
    var packetBuffer =
        (packetBuffers[bufferId] ??= PacketBuffer(totalPackets, frameId));
    switch (packetBuffer.frameId.compareTo(frameId)) {
      case < 0: // current PB is stale, make a new one
        packetBuffer =
            packetBuffers[bufferId] = PacketBuffer(totalPackets, frameId);
      case == 0: // PB and packet are in sync, move on
        break;
      case > 0: // current packet is stale, drop the packet
        return;
    }

    packetBuffer[packetIndex] = data.sublist(payloadOffset);
    //print('Received packet $packetIndex/$totalPackets');
    //print(frameId);
    var completedBuffer = packetBuffer.getCompletedBuffer();
    if (completedBuffer != null) {
      constructImage(frameId, bufferId, completedBuffer);
    }
  }

  void constructImage(int frameId, int bufferId, List<Payload> payloads) {
    if (!mounted) return; // Ensure the widget is still mounted
    packetBuffers[bufferId] = null;
    compute(decodeImagePure, payloads).then((jpgOutput) {
      if (mounted) {
        setState(() {
          currentFrameId = frameId;
          displayImage = jpgOutput;
          //print('Updated display image with length: ${jpgOutput?.length}');
        });
      }
    });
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

  // Image decoding function
  static Uint8List? decodeImagePure(List<Payload> rawData) {
    var builder = BytesBuilder(copy: false);
    for (var element in rawData) {
      builder.add(element);
    }
    Uint8List concatenated = builder.toBytes();
    return concatenated;
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(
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
        ),
        Text("$currentFrameId"),
      ],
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
