#!/usr/bin/env python3
"""Local echo fixture for manually testing the emulated modem with ROMTERM."""
import socket
with socket.socket(socket.AF_INET,socket.SOCK_STREAM) as listener:
    listener.setsockopt(socket.SOL_SOCKET,socket.SO_REUSEADDR,1)
    listener.bind(("127.0.0.1",2323))
    listener.listen(1)
    print("Listening on 127.0.0.1:2323; Ctrl+C stops the server.",flush=True)
    try:
        while True:
            peer,address=listener.accept()
            print("Connected:",address,flush=True)
            with peer:
                peer.sendall(b"HOST ECHO READY\r\n")
                while True:
                    data=peer.recv(4096)
                    if not data: break
                    print("Received:",repr(data),flush=True)
                    peer.sendall(data)
            print("Disconnected.",flush=True)
    except KeyboardInterrupt:
        print("\nStopped.")
