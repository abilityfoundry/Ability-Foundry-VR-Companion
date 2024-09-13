import 'dart:io';
import 'dart:async';
import 'dart:typed_data';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'game_data.dart';

class UDPSocketManager {
  static final UDPSocketManager _instance = UDPSocketManager._internal();

  RawDatagramSocket? udpDiscoverySocket;
  // RawDatagramSocket? udpVideoSocket;
  Function(Uint8List data)? onDataReceived;
  int discoveryPort = 8888;
  // int videoPort = 8051;

  factory UDPSocketManager() {
    return _instance;
  }

  UDPSocketManager._internal();

  Future<void> bindSockets(BuildContext context) async {
    if (udpDiscoverySocket == null) {
      udpDiscoverySocket = await RawDatagramSocket.bind(InternetAddress.anyIPv4, discoveryPort);
      print("Discovery socket bound on port $discoveryPort");

      udpDiscoverySocket?.listen((RawSocketEvent event) {
        if (event == RawSocketEvent.read) {
          Datagram? dg = udpDiscoverySocket?.receive();
          if (dg != null) {
            String message = utf8.decode(dg.data);
            print("Received message: $message from ${dg.address.address}:${dg.port}");
            Provider.of<GameData>(context, listen: false).addDevice(message);
          }
        }
      });
    } else {
      print("Discovery socket already bound");
    }

    // if (udpVideoSocket == null) {
    //   udpVideoSocket = await RawDatagramSocket.bind(InternetAddress.anyIPv4, videoPort);
    //   print("Video socket bound on port $videoPort");

    //   udpVideoSocket?.listen((RawSocketEvent event) {
    //     if (event == RawSocketEvent.read) {
    //       Datagram? dg = udpVideoSocket?.receive();
    //       if (dg != null && onDataReceived != null) {
    //         onDataReceived!(dg.data);
    //       }
    //     }
    //   });
    // } else {
    //   print("Video socket already bound");
    // }
  }

  void closeDiscoverySocket() {
    if (udpDiscoverySocket != null) {
      udpDiscoverySocket!.close();
      udpDiscoverySocket = null;
      print("Discovery socket closed");
    }
  }

  // void closeVideoSocket() {
  //   if (udpVideoSocket != null) {
  //     udpVideoSocket!.close();
  //     udpVideoSocket = null;
  //     print("Video socket closed");
  //   }
  // }
}
