import 'dart:convert';

import 'package:flutter_webrtc/flutter_webrtc.dart';
import 'package:web_socket_channel/io.dart';
import 'package:web_socket_channel/web_socket_channel.dart';

class WebRTCManager {
  late RTCPeerConnection _peerConnection;
  late WebSocketChannel _channel;

  Future<void> initialize() async {
    try {
      // Initialize WebSocket connection
      _channel = IOWebSocketChannel.connect('ws://your-signaling-server-address');

      // Listen for messages from signaling server
      _channel.stream.listen((message) {
        final decodedMessage = json.decode(message);
        if (decodedMessage.containsKey('candidate')) {
          final candidate = RTCIceCandidate(
            decodedMessage['candidate'],
            decodedMessage['sdpMid'],
            decodedMessage['sdpMLineIndex'],
          );
          _peerConnection.addCandidate(candidate).catchError((error) {
            print('Failed to add ICE candidate: $error');
          });
        } else if (decodedMessage.containsKey('sdp')) {
          final desc = RTCSessionDescription(
            decodedMessage['sdp'],
            decodedMessage.containsKey('type') && decodedMessage['type'] == 'offer' ? 'offer' : 'answer',
          );
          _peerConnection.setRemoteDescription(desc).catchError((error) {
            print('Failed to set remote description: $error');
          });
          if (desc.type == 'offer') {
            _peerConnection.createAnswer().then((answer) {
              _peerConnection.setLocalDescription(answer).catchError((error) {
                print('Failed to set local description: $error');
              });
              try {
                _channel.sink.add(json.encode({'sdp': answer.sdp, 'type': answer.type}));
              } catch (error) {
                print('Failed to send answer SDP: $error');
              }
            }).catchError((error) {
              print('Failed to create answer: $error');
            });
          }
        }
      }, onError: (error) {
        print('WebSocket error: $error');
      });

      // Initialize WebRTC Peer Connection
      _peerConnection = await createPeerConnection({
        'iceServers': [{'urls': 'stun:stun.l.google.com:19302'}]
      }).catchError((error) {
        print('Failed to create peer connection: $error');
      });

      _peerConnection.onIceCandidate = (candidate) {
        try {
          _channel.sink.add(json.encode({
            'candidate': candidate.candidate,
            'sdpMid': candidate.sdpMid,
            'sdpMLineIndex': candidate.sdpMLineIndex
          }));
        } catch (error) {
          print('Failed to send ICE candidate: $error');
        }
      };

      _peerConnection.onConnectionState = (state) {
        print('Connection state: $state');
      };

    } catch (e) {
      print('Error during initialization: $e');
    }
  }

  void dispose() {
    _channel.sink.close();
    _peerConnection.close();
  }
}
