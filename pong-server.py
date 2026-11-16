#!/usr/bin/env python3
"""Numbered PING/PONG server for the X16 pure-binding demo (Python 3)."""
import socket

with socket.socket() as server:
    server.setsockopt(socket.SOL_SOCKET, socket.SO_REUSEADDR, 1)
    server.bind(("127.0.0.1", 2323))
    server.listen()
    print("PONG server listening on 127.0.0.1:2323", flush=True)
    try:
        while True:
            client, address = server.accept()
            print("Connected:", address, flush=True)
            with client:
                client.settimeout(30)
                try:
                    reader = client.makefile("rb")
                    with reader:
                        while True:
                            line = reader.readline(65)
                            if not line:
                                break
                            if (len(line) != 9 or not line.startswith(b"PING ")
                                    or not line.endswith(b"\r\n")
                                    or not line[5:7].isdigit()):
                                client.sendall(b"ERROR\r\n")
                                break
                            reply = b"PONG " + line[5:7] + b"\r\n"
                            print(line.rstrip().decode(), "->", reply.rstrip().decode(), flush=True)
                            client.sendall(reply)
                except (ConnectionError, OSError) as error:
                    print("Connection ended:", error, flush=True)
            print("Disconnected.", flush=True)
    except KeyboardInterrupt:
        print("\nStopped.")
