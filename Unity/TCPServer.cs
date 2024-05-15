using System;
using System.Collections.Generic;
using System.Net;
using System.Net.Sockets;
using System.Text;
using System.Threading;
using UnityEngine;

[Serializable]


public class TCPServer : MonoBehaviour
{
    public int port = 8052;
    public List<string> Games = new List<string> { "Overwatch", "Valorant" };
    public List<GameControls> controls = new List<GameControls>
    {
        new GameControls { Keys = new List<string> { "Jump", "Sprint" } },
        new GameControls { Keys = new List<string> { "Jump", "Fire", "Aim" } }
    };
    public string CurrentPlaying = "Valorant";
    public List<string> Profiles = new List<string> { "Ray", "Chee", "Jim", "Sara" };
    public string CurrentProfiles = "Ray";

    private TcpListener tcpListener;
    private Thread tcpListenerThread;
    private TcpClient connectedTcpClient;
    private NetworkStream networkStream;

    void Start()
    {
        tcpListenerThread = new Thread(new ThreadStart(ListenForIncomingRequests));
        tcpListenerThread.IsBackground = true;
        tcpListenerThread.Start();
    }

    private void ListenForIncomingRequests()
    {
        tcpListener = new TcpListener(IPAddress.Any, port);
        tcpListener.Start();
        Debug.Log("Server is listening on port " + port);

        while (true)
        {
            using (connectedTcpClient = tcpListener.AcceptTcpClient())
            {
                networkStream = connectedTcpClient.GetStream();
                Debug.Log("Client connected. Sending game data.");
                SendGameData();  // Send game data right after the client connects

                byte[] bytes = new byte[1024];
                int length;

                // Loop to handle incoming messages
                while (true)  // This loop keeps running as long as the connection is open
                {
                    // Check if the client is still connected before trying to read
                    if (!connectedTcpClient.Connected)
                    {
                        Debug.Log("Client disconnected.");
                        break;  // Exit the loop if the client has disconnected
                    }

                    // Attempt to read data from the network stream
                    if ((length = networkStream.Read(bytes, 0, bytes.Length)) != 0)
                    {
                        var incomingData = new byte[length];
                        Array.Copy(bytes, 0, incomingData, 0, length);
                        string clientMessage = Encoding.ASCII.GetString(incomingData);
                        Debug.Log("Server Received message: " + clientMessage);

                        // Example of automatically sending a response back
                        // SendResponse("Echo: " + clientMessage);
                    }
                    else
                    {
                        // No data read from the stream; the client may have disconnected
                        Debug.Log("No data received; client may have disconnected.");
                        break;
                    }
                }
            }
        }
    }

    public void SendGameData()
    {
        if (connectedTcpClient != null && networkStream != null && networkStream.CanWrite)
        {
            try
            {
                GameData gameData = new GameData
                {
                    Games = Games,
                    Controls = controls,
                    CurrentPlaying = CurrentPlaying,
                    Profiles = Profiles,
                    CurrentProfiles = CurrentProfiles
                };

                string jsonData = JsonUtility.ToJson(gameData);
                byte[] data = Encoding.ASCII.GetBytes(jsonData);
                networkStream.Write(data, 0, data.Length);
                Debug.Log("Sent game data to client: " + jsonData);
            }
            catch (Exception ex)
            {
                Debug.Log("Error sending game data: " + ex.Message);
            }
        }
    }

    public void SendResponse(string message)
    {
        if (networkStream != null && networkStream.CanWrite)
        {
            byte[] serverMessageAsByteArray = Encoding.ASCII.GetBytes(message);
            networkStream.Write(serverMessageAsByteArray, 0, serverMessageAsByteArray.Length);
            Debug.Log("Server sent message to client: " + message);
        }
    }

    void OnApplicationQuit()
    {
        if (tcpListener != null)
        {
            tcpListener.Stop();
        }
        if (tcpListenerThread != null)
        {
            tcpListenerThread.Abort();
        }
        if (networkStream != null)
        {
            networkStream.Close();
        }
        if (connectedTcpClient != null)
        {
            connectedTcpClient.Close();
        }
    }
}
