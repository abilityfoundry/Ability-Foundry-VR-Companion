using System.Collections;
using System.Collections.Generic;
using UnityEngine;
using System.Net;
using System.Net.Sockets;
using System;
using System.Text;
using System.Threading.Tasks;

public class ScreenStreamerUDP : MonoBehaviour
{
    public int port = 8051;
    private UdpClient udpClient;
    private Texture2D capturedTexture;
    public Camera captureCamera; // Assign this in the Unity Editor
    public float captureInterval = 0.05f; // Capture every 0.05 seconds
    public int jpegQuality = 50; // JPEG quality (1-100)

    void Start()
    {
        udpClient = new UdpClient();
        udpClient.EnableBroadcast = true;

        // Initialize the Texture2D to a reduced size for better performance
        int width = captureCamera.pixelWidth / 2;
        int height = captureCamera.pixelHeight / 2;

        capturedTexture = new Texture2D(width, height, TextureFormat.RGB24, false);

        // Set up a RenderTexture
        RenderTexture renderTexture = new RenderTexture(width, height, 24);
        captureCamera.targetTexture = renderTexture;

        // Start the capture loop
        StartCoroutine(CaptureLoop());
    }

    IEnumerator CaptureLoop()
    {
        while (true)
        {
            yield return new WaitForEndOfFrame();
            StartCoroutine(CaptureAndSendCameraView());
            yield return new WaitForSeconds(captureInterval); // Wait for the capture interval
        }
    }

    IEnumerator CaptureAndSendCameraView()
    {
        // Capture the RenderTexture
        RenderTexture.active = captureCamera.targetTexture;
        capturedTexture.ReadPixels(new Rect(0, 0, capturedTexture.width, capturedTexture.height), 0, 0);
        capturedTexture.Apply();

        // Restore the active RenderTexture
        RenderTexture.active = null;

        // Encode the texture into JPEG format with specified quality
        byte[] bytes = ImageConversion.EncodeToJPG(capturedTexture, jpegQuality);

        //Debug.Log("Sending data, length: " + bytes.Length);

        // Send the image data over UDP asynchronously
        udpClient.SendAsync(bytes, bytes.Length, "255.255.255.255", port);

        yield return null;
    }

    void OnDestroy()
    {
        // Clean up
        udpClient.Close();
        if (captureCamera.targetTexture != null)
        {
            captureCamera.targetTexture.Release();
        }
    }
}
