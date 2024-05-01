## ScreenStreamerUDP.cs
This script is designed to run in the Unity game engine for capturing and streaming the viewport of a specified camera over UDP to a broadcast address. 

### Functionality:
Camera Capture: It captures the visual output of a camera in Unity (captureCamera), which you need to assign in the Unity Editor.

Image Compression and Transmission: The captured images are compressed to JPEG format and transmitted over a network using UDP (User Datagram Protocol).

Performance Settings: The script allows setting the JPEG quality and the frequency of captures.

### Guidance

 #### Preparing the Script
1. Add the Script: Place the ScreenStreamerUDP script you have into your Unity project’s script folder.

2. Create an Empty Game Object: Create an empty GameObject in the scene, name it like 'BroadcastManager'

3. Attach the Script: Drag the ScreenStreamerUDP script onto the GameObject you just created

####  Configuring the Script Parameters
1. Assign the Camera: In the Unity Editor, assign the captureCamera field of the ScreenStreamerUDP script to the camera you wish to stream.

2. Set Capture Interval: Adjust the captureInterval to control how frequently the camera captures frames (e.g., 0.05 for every 0.05 seconds).

3. JPEG Quality: Set the jpegQuality to a desired level between 1 (lowest quality) and 100 (highest quality), depending on your bandwidth and quality requirements.

#### Networking Setup
UDP Client Configuration: The script uses a default broadcast address (255.255.255.255) and port (8051). Ensure your network allows UDP broadcasting on this port, or change the port as needed in the script.

Network Permissions: Ensure your firewall and router settings allow UDP traffic on the specified port. This might involve configuring port forwarding on your router or adjusting firewall rules to allow outgoing and incoming UDP packets on that port.