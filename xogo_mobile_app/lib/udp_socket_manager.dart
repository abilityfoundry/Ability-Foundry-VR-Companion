import 'dart:io';
import 'dart:async';
import 'dart:typed_data';
import 'dart:convert';

class UDPSocketManager {
  static final UDPSocketManager _instance = UDPSocketManager._internal();

  RawDatagramSocket? udpDiscoverySocket;
  RawDatagramSocket? udpVideoSocket;
  Function(Uint8List data)? onDataReceived;
  List<String> deviceNames = [];
  int discoveryPort = 8888;
  int videoPort = 8051;

  factory UDPSocketManager() {
    return _instance;
  }

  UDPSocketManager._internal();

  Future<void> bindSockets() async {
    if (udpDiscoverySocket != null) {
      print("Discovery socket already bound, closing...");
      closeDiscoverySocket();
    }
    udpDiscoverySocket = await RawDatagramSocket.bind(InternetAddress.anyIPv4, discoveryPort);
    print("Discovery socket bound on port $discoveryPort");

    udpDiscoverySocket?.listen((RawSocketEvent event) {
      if (event == RawSocketEvent.read) {
        Datagram? dg = udpDiscoverySocket?.receive();
        if (dg != null) {
          String message = utf8.decode(dg.data);
          print("Received message: $message from ${dg.address.address}:${dg.port}");
          if (!deviceNames.contains(message)) {
            deviceNames.add(message);
            print("Updated device list: $deviceNames");
          }
        }
      }
    });

    if (udpVideoSocket != null) {
      print("Video socket already bound, closing...");
      closeVideoSocket();
    }
    udpVideoSocket = await RawDatagramSocket.bind(InternetAddress.anyIPv4, videoPort);
    print("Video socket bound on port $videoPort");

    udpVideoSocket?.listen((RawSocketEvent event) {
      if (event == RawSocketEvent.read) {
        Datagram? dg = udpVideoSocket?.receive();
        if (dg != null && onDataReceived != null) {
          onDataReceived!(dg.data);
        }
      }
    });
  }

  void closeDiscoverySocket() {
    if (udpDiscoverySocket != null) {
      udpDiscoverySocket!.close();
      udpDiscoverySocket = null;
      print("Discovery socket closed");
    }
  }

  void closeVideoSocket() {
    if (udpVideoSocket != null) {
      udpVideoSocket!.close();
      udpVideoSocket = null;
      print("Video socket closed");
    }
  }
}

void main() {
  UDPSocketManager udpSocketManager = UDPSocketManager();
  udpSocketManager.bindSockets();

  // Use this to stop the listener when needed
  // udpSocketManager.closeDiscoverySocket();
  // udpSocketManager.closeVideoSocket();
}
