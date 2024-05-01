import 'dart:io';
import 'dart:async';
import 'dart:typed_data';

class UDPSocketManager {
  static final UDPSocketManager _instance = UDPSocketManager._internal();

  RawDatagramSocket? udpSocket;

  factory UDPSocketManager() {
    return _instance;
  }

  UDPSocketManager._internal();


Future<void> bindSocket() async {
    if (udpSocket != null) {
        print("Socket already bound, closing...");
        closeSocket();
    }
    //print("Binding socket...");
    udpSocket = await RawDatagramSocket.bind(InternetAddress.anyIPv4, 8052);
    print("Socket bound");
}

void closeSocket() {
    if (udpSocket != null) {
        //print("Closing socket...");
        udpSocket!.close();
        udpSocket = null;
        print("Socket closed");
    }
}
}
