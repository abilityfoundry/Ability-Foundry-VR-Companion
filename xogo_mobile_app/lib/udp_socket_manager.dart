import 'dart:io';
import 'dart:async';
import 'dart:typed_data';

class UDPSocketManager {
  static final UDPSocketManager _instance = UDPSocketManager._internal();

  RawDatagramSocket? udpSocket;
  Function(Uint8List data)? onDataReceived;

  factory UDPSocketManager() {
    return _instance;
  }

  UDPSocketManager._internal();

  Future<void> bindSocket() async {
    if (udpSocket != null) {
      print("Socket already bound, closing...");
      closeSocket();
    }
    udpSocket = await RawDatagramSocket.bind(InternetAddress.anyIPv4, 8051);
    print("Socket bound");

    udpSocket?.listen((RawSocketEvent event) {
      if (event == RawSocketEvent.read) {
        Datagram? dg = udpSocket?.receive();
        if (dg != null && onDataReceived != null) {
          onDataReceived!(dg.data);
        }
      }
    });
  }

  void closeSocket() {
    if (udpSocket != null) {
      udpSocket!.close();
      udpSocket = null;
      print("Socket closed");
    }
  }
}
