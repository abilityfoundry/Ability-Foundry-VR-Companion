import cv2
import numpy as np
import socket
from threading import Thread, Lock
import queue

frame_queue = queue.Queue()
lock = Lock()

def receive_frames(sock):
    while True:
        data, addr = sock.recvfrom(65507)  # Buffer size to match expected packet size
        if data:
            frame_queue.put(data)

# Set up the socket
sock = socket.socket(socket.AF_INET, socket.SOCK_DGRAM)
sock.bind(('0.0.0.0', 8057))  # Replace with your port number

# Start the frame receiving thread
Thread(target=receive_frames, args=(sock,)).start()

while True:
    if not frame_queue.empty():
        data = frame_queue.get()
        nparr = np.frombuffer(data, np.uint8)
        img = cv2.imdecode(nparr, cv2.IMREAD_COLOR)

        # Check if the frame is not empty
        if img is not None:
            # Display the image
            cv2.imshow('UDP Video', img)

            # Press 'q' to quit
            if cv2.waitKey(1) & 0xFF == ord('q'):
                break

# Clean up
sock.close()
cv2.destroyAllWindows()
