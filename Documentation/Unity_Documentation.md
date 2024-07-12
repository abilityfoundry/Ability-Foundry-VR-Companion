## ScreenStreamerUDP

### Overview
The `ScreenStreamerUDP` class manages the UDP-based screen streaming for a Unity application. It captures the camera view at a specified interval, encodes the image to JPEG format, and sends it over UDP to a specified port. It also broadcasts the unique identifier of the device at regular intervals.

### Properties

- `public int videoPort = 8051`
  - The port number for sending video data.
- `public int discoveryPort = 8888`
  - The port number for broadcasting the device identifier.
- `private UdpClient udpVideoClient`
  - The UDP client for sending video data.
- `private UdpClient udpDiscoveryClient`
  - The UDP client for broadcasting the device identifier.
- `private IPEndPoint discoveryEndPoint`
  - The endpoint for broadcasting the device identifier.
- `public string uniqueIdentifier = "OculusHeadset_1"`
  - The unique identifier for the device (must be exactly 16 bytes).
- `private Texture2D capturedTexture`
  - The texture used for capturing the camera view.
- `public Camera captureCamera`
  - The camera used for capturing the view (assign this in the Unity Editor).
- `public float captureInterval = 0.05f`
  - The interval (in seconds) at which the camera view is captured.
- `public int jpegQuality = 50`
  - The quality of the JPEG image (1-100).
- `public float broadcastInterval = 3f`
  - The interval (in seconds) at which the device identifier is broadcasted.
- `private const int MaxPacketSize = 1400`
  - The maximum size for each UDP packet.
- `private uint currentFrameId = 0`
  - The current frame identifier.

### Methods

#### `void SendBroadcast()`
Broadcasts the unique identifier of the device.

#### `IEnumerator CaptureLoop()`
Continuously captures the camera view at the specified interval.

#### `IEnumerator CaptureAndSendCameraView()`
Captures the camera view, encodes it to JPEG format, splits the data into packets, and sends the packets over UDP.



---


## TCPServer

### Overview
The `TCPServer` class manages a TCP server within a Unity application. It listens for incoming connections, handles client requests, and sends responses. The server can manage game data, profiles, todo list tasks, and other commands from connected clients.

### Properties

- `public bool needKeyboard = false`
  - Indicates whether a keyboard is needed.
- `public bool isEditingAAC = false`
  - Indicates whether AAC (Augmentative and Alternative Communication) is being edited.
- `public TMP_InputField inputField`
  - The input field for testing purposes.
- `public int port = 8052`
  - The port number for the TCP server.
- `public List<string> Games`
  - The list of available games.
- `public List<GameControls> controls`
  - The list of game controls.
- `public string CurrentPlaying`
  - The currently playing game.
- `public List<string> Profiles`
  - The list of profiles.
- `public string CurrentProfiles`
  - The current profile.
- `public List<string> TodoList`
  - The list of todo list items.
- `private TcpListener tcpListener`
  - The TCP listener for accepting client connections.
- `private Thread tcpListenerThread`
  - The thread for listening to incoming TCP requests.
- `private TcpClient connectedTcpClient`
  - The connected TCP client.
- `private NetworkStream networkStream`
  - The network stream for reading and writing data.
- `public string userVal`
  - The user value for testing purposes.

### Methods

#### `private void ListenForIncomingRequests()`
Listens for incoming client connections and handles incoming messages.

#### `private void HandleIncomingMessage(string message)`
Handles the incoming message from the client.
- Parameters:
  - `message`: The message received from the client.

#### `private void HandleKeyboardInput(string text)`
Handles keyboard input from the client.
- Parameters:
  - `text`: The text input received from the client.

#### `private void HandleGameSwitch(string gameId)`
Handles the game switch command from the client.
- Parameters:
  - `gameId`: The ID of the game to switch to.

#### `private void HandleProfileSwitch(string profileName)`
Handles the profile switch command from the client.
- Parameters:
  - `profileName`: The name of the profile to switch to.

#### `private void HandleOverrideProfile()`
Handles the override profile command from the client.

#### `private void HandleRecalibrate()`
Handles the recalibrate command from the client.

#### `private void HandleProfileCreate(string profileName)`
Handles the create profile command from the client.
- Parameters:
  - `profileName`: The name of the profile to be created.

#### `private void HandlePause()`
Handles the pause game command from the client.

#### `private void HandleRecenter()`
Handles the recenter game command from the client.

#### `private void HandleExit()`
Handles the exit game command from the client.

#### `private void HandleControlAction(string game, string control)`
Handles the control action command from the client.
- Parameters:
  - `game`: The name of the game.
  - `control`: The control action to be performed.

#### `public void SendGameData()`
Sends the current game data to the connected client.

#### `public void SendTodoListTask(string s)`
Sends a todo list task to the connected client.
- Parameters:
  - `s`: The todo list task to be sent.

#### `public void SendEditingTodoListTask(string s)`
Sends an editing todo list task notification to the connected client.
- Parameters:
  - `s`: The editing todo list task notification to be sent.

#### `public void SendMessage(MessageData messageData)`
Sends a message to the connected client.
- Parameters:
  - `messageData`: The message data to be sent.

#### `public void SendResponse(string message)`
Sends a response message to the connected client.
- Parameters:
  - `message`: The response message to be sent.

#### `void OnApplicationQuit()`
Cleans up resources when the application quits.

### Example Usage

```csharp
using UnityEngine;

public class ExampleUsage : MonoBehaviour
{
    private TCPServer tcpServer;

    void Start()
    {
        tcpServer = gameObject.AddComponent<TCPServer>();
        tcpServer.port = 8052;
        tcpServer.needKeyboard = true;
        tcpServer.isEditingAAC = false;
    }
}
```
