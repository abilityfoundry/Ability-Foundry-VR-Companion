import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';

class UDPImageStream extends StatefulWidget {
  const UDPImageStream({super.key});

  @override
  _UDPImageStreamState createState() => _UDPImageStreamState();
}

class _UDPImageStreamState extends State<UDPImageStream> {
  late RawDatagramSocket _udpSocket;
  late Uint8List _imageData;

  @override
  void initState() {
    super.initState();
    setupUDP();
  }

  void setupUDP() async {
    _udpSocket = await RawDatagramSocket.bind(InternetAddress.anyIPv4, 8051);
    _udpSocket.listen((RawSocketEvent event) {
      if (event == RawSocketEvent.read) {
        Datagram? dg = _udpSocket.receive();
        if (dg != null) {
          setState(() {
            _imageData = dg.data;
          });
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: _imageData != null ? Image.memory(_imageData) : CircularProgressIndicator(),
    );
  }

  @override
  void dispose() {
    _udpSocket?.close();
    super.dispose();
  }
}