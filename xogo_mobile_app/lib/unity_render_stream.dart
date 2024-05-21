import 'package:flutter/material.dart';
import 'package:flutter_webrtc/flutter_webrtc.dart';
import 'package:web_socket_channel/web_socket_channel.dart';
import 'dart:convert';

class UnityRenderStreamWidget extends StatefulWidget {
  final String signalingServerUrl;

  UnityRenderStreamWidget({super.key, required this.signalingServerUrl});

  @override
  _UnityRenderStreamWidgetState createState() => _UnityRenderStreamWidgetState();
}

class _UnityRenderStreamWidgetState extends State<UnityRenderStreamWidget> {
  final _localRenderer = RTCVideoRenderer();
  RTCPeerConnection? _peerConnection;
  WebSocketChannel? _channel;

  @override
  void initState() {
    super.initState();
    _initializeRenderers();
    _connectToSignalingServer();
  }

  @override
  void dispose() {
    _localRenderer.dispose();
    _peerConnection?.close();
    _channel?.sink.close();
    super.dispose();
  }

  Future<void> _initializeRenderers() async {
    print("Initializing renderer");
    await _localRenderer.initialize();
    print("Renderer initialized");
  }

  void _connectToSignalingServer() async {
    final signalingServerUrl = widget.signalingServerUrl;
    print("Connecting to signaling server: $signalingServerUrl");

    try {
      _channel = WebSocketChannel.connect(
        Uri.parse(signalingServerUrl),
      );

      print("Connected to signaling server");

      _channel!.stream.listen((message) async {
        final data = jsonDecode(message);
        print("Received message: $data");

        if (data['type'] == 'offer') {
          print("Received offer: ${data['sdp']}");
          await _createPeerConnection();
          await _peerConnection?.setRemoteDescription(RTCSessionDescription(data['sdp'], data['type']));
          final answer = await _peerConnection?.createAnswer();
          await _peerConnection?.setLocalDescription(answer!);

          _channel!.sink.add(jsonEncode({
            'type': 'answer',
            'sdp': answer?.sdp ?? '',
          }));
        } else if (data['type'] == 'candidate') {
          print("Received candidate: ${data['candidate']}");
          await _peerConnection?.addCandidate(RTCIceCandidate(
            data['candidate'],
            data['sdpMid'],
            data['sdpMLineIndex'],
          ));
        }
      }, onError: (error) {
        print("WebSocket error: $error");
      });
    } catch (e) {
      print("Error connecting to signaling server: $e");
    }
  }

  Future<void> _createPeerConnection() async {
    final config = {
      'iceServers': [
        {'urls': 'stun:stun.l.google.com:19302'}
      ]
    };

    print("Creating peer connection");
    _peerConnection = await createPeerConnection(config);

    _peerConnection?.onAddStream = (stream) {
      print("Stream added: ${stream.id}");
      setState(() {
        _localRenderer.srcObject = stream;
      });
    };

    _peerConnection?.onIceCandidate = (candidate) {
      print("New ICE candidate: ${candidate.candidate}");
      _channel!.sink.add(jsonEncode({
        'type': 'candidate',
        'candidate': candidate.candidate,
        'sdpMid': candidate.sdpMid,
        'sdpMLineIndex': candidate.sdpMLineIndex,
      }));
    };

    _peerConnection?.onConnectionState = (state) {
      print("Connection state: $state");
    };

    _peerConnection?.onIceConnectionState = (state) {
      print("ICE connection state: $state");
    };
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 400,
      height: 320,
      child: Center(
        child: RTCVideoView(_localRenderer),
      ),
    );
  }
}
