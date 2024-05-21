import cv2
import numpy as np
import socket

# UDP configuration
UDP_IP = "0.0.0.0"
UDP_PORT = 8051
MAX_PACKET_SIZE = 1400

# Buffer size should be large enough to hold the entire image
BUFFER_SIZE = 65507

# Create a UDP socket
sock = socket.socket(socket.AF_INET, socket.SOCK_DGRAM)
sock.bind((UDP_IP, UDP_PORT))

# Function to receive UDP packets and reconstruct the image
def receive_and_display_udp_stream():
    packet_buffer = {}
    total_packets = None

    print(f"Listening for UDP packets on {UDP_IP}:{UDP_PORT}")

    while True:
        try:
            # Receive a packet
            packet, addr = sock.recvfrom(BUFFER_SIZE)
            print(f"Received packet from {addr}, size: {len(packet)}")

            if len(packet) < 3:
                print(f"Received invalid packet size: {len(packet)}")
                continue

            # Extract the packet index, total packets, and data
            packet_index = packet[0]
            total_packets = packet[1]
            data = packet[2:]

            print(f"Packet index: {packet_index}, Total packets: {total_packets}")

            # Add the packet to the buffer
            packet_buffer[packet_index] = data

            # Check if we have received all packets
            if total_packets and len(packet_buffer) == total_packets:
                print("Received all packets, reconstructing image")

                # Reconstruct the image from the buffered packets
                buffer = bytearray()
                for i in range(total_packets):
                    buffer.extend(packet_buffer[i])

                # Decode and display the image
                np_data = np.frombuffer(buffer, dtype=np.uint8)
                print(f"Buffer size: {len(buffer)}")
                image = cv2.imdecode(np_data, cv2.IMREAD_COLOR)

                if image is not None:
                    cv2.imshow('UDP Stream', image)
                    if cv2.waitKey(1) & 0xFF == ord('q'):
                        break
                else:
                    print("Failed to decode image")

                # Reset buffer and packet count for the next image
                packet_buffer.clear()
                total_packets = None

        except Exception as e:
            print(f"Error receiving packet: {e}")
            packet_buffer.clear()
            total_packets = None

    # Clean up
    sock.close()
    cv2.destroyAllWindows()

if __name__ == "__main__":
    receive_and_display_udp_stream()
