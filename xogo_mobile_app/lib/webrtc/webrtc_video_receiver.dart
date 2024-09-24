import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_webrtc/flutter_webrtc.dart';
import 'package:provider/provider.dart';
import 'package:xogo_mobile_app/game_data.dart';
import 'package:xogo_mobile_app/tcp_client_helper.dart';

class WebRTCVideoReceiver extends StatefulWidget {
  const WebRTCVideoReceiver({super.key});

  @override
  _WebRTCVideoReceiverState createState() => _WebRTCVideoReceiverState();
}


class _WebRTCVideoReceiverState extends State<WebRTCVideoReceiver> {
  final _remoteRenderer = RTCVideoRenderer();
  late RTCPeerConnection _peerConnection;
  RTCDataChannel? _dataChannel;
  Timer? _timer;
  bool _hasStream = false; // Added to track if there's an active stream
  TcpClientHelper? tcpClient;

  @override
  void initState() {
    super.initState();
    _initRenderer();
    _initializeWebRTC();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      tcpClient = Provider.of<TcpClientHelper>(context, listen: false);
      tcpClient?.onDataReceived = _handleIncomingMessage ;
      tcpClient?.sendStartRTCSteamCommand("start");
    });
  }

@override
void dispose() {
  _cleanupEventListeners();

  // Remove the callback
  tcpClient?.onDataReceived = (_, ) {};

  _timer?.cancel();

  _dataChannel?.close();
  _peerConnection.close();
  _remoteRenderer.dispose();

  super.dispose();
}


  Future<void> _initRenderer() async {
    try {
      await _remoteRenderer.initialize();
      print("Renderer initialized successfully");
    } catch (e) {
      print("Error initializing renderer: $e");
    }
  }

 Future<void> _initializeWebRTC() async {
  try {
    final configuration = {
      'iceServers': [
        {'urls': 'stun:stun.l.google.com:19302'},
        {'urls': 'stun:stun1.l.google.com:19302'},
      ],
    };

    // Only close the connection if it has been previously initialized


    _peerConnection = await createPeerConnection(configuration);
    print("Peer connection created successfully");

    _peerConnection.onTrack = (RTCTrackEvent event) {
      if (event.streams.isNotEmpty) {
        print("Stream added to renderer: ${event.streams[0].id}");

        // Clear the previous stream and force update
        if (_remoteRenderer.srcObject != null) {
          _remoteRenderer.srcObject = null;
        }

        // Assign the new stream
        setState(() {
          _remoteRenderer.srcObject = event.streams[0];
          _hasStream = true; // Set true when there's a new stream
        });

        print("Renderer updated with new stream");
      } else {
        print("No streams found in track event.");
      }
    };

    _peerConnection.onIceCandidate = (RTCIceCandidate candidate) {
      if (candidate.candidate != null) {
        print("Sending ICE candidate: ${candidate.toMap()}");
        tcpClient?.sendIceCandidate(candidate);
      }
    };

    _peerConnection.onIceConnectionState = (RTCIceConnectionState state) {
      print("ICE Connection State: $state");
    };

    _peerConnection.onDataChannel = (RTCDataChannel dataChannel) {
      _dataChannel = dataChannel;
      print("Data Channel Received: ${dataChannel.label}");

      _dataChannel!.onMessage = (RTCDataChannelMessage message) {
        print("Received message from Unity: ${message.text}");
        // Handle the received message
      };

      // Now that the data channel is ready, start sending messages
      //_startSendingMessages();
    };
  } catch (e) {
    print("Error initializing WebRTC: $e");
  }
}

  void _cleanupEventListeners() {
    _peerConnection.onTrack = null;
    _peerConnection.onIceCandidate = null;
    _peerConnection.onIceConnectionState = null;
    _dataChannel?.onMessage = null;
  }

void _handleIncomingMessage(Map<String, dynamic> message) async {
  final gameData = Provider.of<GameData>(context, listen: false);

  try {
    if (message['MessageType'] == 'Offer') {
      await _handleOffer(message['Value']);
    } else if (message['MessageType'] == 'Candidate') {
      await _handleCandidate(jsonDecode(message['Value']));
    } else {
      gameData.updateFromMap(message);
    }
  } catch (e) {
    print("Error handling incoming message: $e");
  }
}




  Future<void> _handleOffer(String sdpJson) async {
    try {
      final offerData = jsonDecode(sdpJson);
      RTCSessionDescription offer =
          RTCSessionDescription(offerData['Sdp'], offerData['SessionType']);
      print("Setting remote description with offer: $offer");
      await _peerConnection.setRemoteDescription(offer);

      RTCSessionDescription answer = await _peerConnection.createAnswer();
      print("Created answer: $answer");
      await _peerConnection.setLocalDescription(answer);

      // Send the answer back to Unity through your TCP client
      if (answer.sdp != null) {
        tcpClient?.sendSDPAnswer(answer.sdp!);
        print("Sent SDP answer :" + answer.toMap());
      } else {
        print("Error: SDP in the answer is null");
      }
    } catch (e) {
      print("Error handling offer: $e");
    }
  }

  Future<void> _handleCandidate(Map<String, dynamic> candidate) async {
    try {
      RTCIceCandidate iceCandidate = RTCIceCandidate(
        candidate['candidate'],
        candidate['sdpMid'],
        candidate['sdpMLineIndex'],
      );
      print("Adding ICE candidate: $iceCandidate");
      await _peerConnection.addCandidate(iceCandidate);
    } catch (e) {
      print("Error handling candidate: $e");
    }
  }

  void _startSendingMessages() {
    _timer = Timer.periodic(Duration(seconds: 2), (timer) {
      _sendMessageToUnity("Hello from Flutter!");
    });
  }

  void _sendMessageToUnity(String message) {
    if (_dataChannel != null &&
        _dataChannel!.state == RTCDataChannelState.RTCDataChannelOpen) {
      _dataChannel!.send(RTCDataChannelMessage(message));
      print("Sent message to Unity: $message");
    } else {
      print("DataChannel is not open, message not sent.");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          width: 400,
          height: 320,
          child: Center(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(
                  20), // Adjust the radius for the rounded corners
              child: _hasStream
                  ? RTCVideoView(
                      _remoteRenderer,
                      objectFit:
                          RTCVideoViewObjectFit.RTCVideoViewObjectFitCover,
                    )
                  : Container(
                      color: Colors
                          .grey, // Gray background when no stream is available
                      child: const Center(
                        child: Text(
                          'No Signal', // Message when there is no stream
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
            ),
          ),
        ),
      ],
    );
  }
}
