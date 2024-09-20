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
  Function(Uint8List data)? onDataReceived;
  int discoveryPort = 8888;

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
            //print("Received message: $message from ${dg.address.address}:${dg.port}");

            // Split the received message into IP and device name using the separator "|"
            List<String> parts = message.split('|');
            if (parts.length == 2) {
              String ipAddress = parts[0];
              String deviceName = parts[1];

              // Update the GameData with the received IP and device name
              Provider.of<GameData>(context, listen: false).addDevice(ipAddress, deviceName);
            } else {
              print("Received message is not in the expected format");
            }
          }
        }
      });
    } else {
      print("Discovery socket already bound");
    }
  }

  void closeDiscoverySocket() {
    if (udpDiscoverySocket != null) {
      udpDiscoverySocket!.close();
      udpDiscoverySocket = null;
      print("Discovery socket closed");
    }
  }
}
