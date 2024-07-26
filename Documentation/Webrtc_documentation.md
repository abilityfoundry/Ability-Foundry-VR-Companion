Unity package we use is: 
https://docs.unity3d.com/Packages/com.unity.webrtc@3.0/manual/index.html
https://github.com/Unity-Technologies/com.unity.webrtc.git

flutter webrtc:
https://pub.dev/packages/flutter_webrtc
https://github.com/flutter-webrtc/flutter-webrtc

free STUN servers:
https://gist.github.com/zziuni/3741933

install Websocket sharp in Unity:
https://github.com/sta/websocket-sharp

Build websocket-sharp.dll: Download and build the library if needed.
Import into Unity: Place the DLL into the Assets/Plugins folder.

TURN server:

Signaling Server:

-----------
WebRTC Connection
Signaling Server Setup:

Purpose: The signaling server is used to exchange signaling data (SDP and ICE candidates) between peers.
Implementation: You can use WebSocket, HTTP, or any other real-time communication protocol for signaling.
Servers: A WebSocket server can be set up to handle the signaling.
Creating Peer Connections:

Unity App: Instantiate a new RTCPeerConnection.
Flutter App: Instantiate a new RTCPeerConnection.
Exchange of Offer and Answer:

Unity App:
Create an offer using CreateOffer().
Set the local description using SetLocalDescription(offer).
Send the offer (SDP) to the Flutter app via the signaling server.
Flutter App:
Receive the offer (SDP) from the Unity app via the signaling server.
Set the remote description using SetRemoteDescription(offer).
Create an answer using CreateAnswer().
Set the local description using SetLocalDescription(answer).
Send the answer (SDP) to the Unity app via the signaling server.
Unity App:
Receive the answer (SDP) from the Flutter app via the signaling server.
Set the remote description using SetRemoteDescription(answer).
ICE Candidate Exchange:

Unity App:
Generate ICE candidates during the peer connection setup.
Send ICE candidates to the Flutter app via the signaling server.
Flutter App:
Generate ICE candidates during the peer connection setup.
Send ICE candidates to the Unity app via the signaling server.
Both Apps:
Receive ICE candidates from the signaling server.
Add received ICE candidates using AddIceCandidate(candidate).
Establishing Connection:

Once both peers have exchanged offers, answers, and ICE candidates, the WebRTC connection is established.
Media (audio, video) or data channels can now be used to communicate between the Unity and Flutter apps.
Detailed Steps with Servers Involved
Signaling Server Communication:

Unity and Flutter Apps: Connect to the signaling server (e.g., WebSocket server).
Usage: Exchange SDP and ICE candidates.
STUN/TURN Server Communication:

Purpose: STUN servers help discover the public IP addresses of the peers. TURN servers relay data when direct peer-to-peer communication is not possible.
Unity and Flutter Apps: Contact STUN server to obtain public IP addresses.
If Direct Connection Fails: Use TURN server to relay media/data.
Peer-to-Peer Connection:

Unity and Flutter Apps: Establish a direct peer-to-peer connection for media and data transmission.
Fallback: If a direct connection is not possible, data is relayed via the TURN server.