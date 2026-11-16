# X16 PING / Python PONG

A Prog8 program using the pure x16net binary bindings sends ten numbered
`PING 01` through `PING 10` lines. Python responds with matching `PONG` lines.
The X16 verifies every reply byte, disconnects, and waits for a key.
This demonstrates application messages over TCP; it is not an ICMP ping utility.

Download into your emulator folder:

* [x16net-ping.prg](https://raw.githubusercontent.com/wiki/oodler577/x16-emulator/x16net-ping.prg)
* [pong-server.py](https://raw.githubusercontent.com/wiki/oodler577/x16-emulator/pong-server.py)
* [x16net.bin](https://github.com/retrodores/x16net/releases/download/v0.1.3/x16net.bin)

Stop the earlier echo server first: this server also uses 127.0.0.1:2323.
Run Python on the same Windows PC as the emulator:

```sh
py -3 pong-server.py
```

In a second Git Bash terminal, from the emulator folder:

```sh
./x16emu.exe -rom rom.bin -serialcard -scale 2 -fsroot . -prg x16net-ping.prg -run
```

The display should show alternating PING/PONG lines and then:

```text
PASS: 10 PING/PONG replies verified
```

The server logs each exchange. Press a key on the X16 to return to BASIC.
Restart the emulator to run another test. Stop Python with Ctrl+C.
For Linux, use `python3` and `./x16emu` instead.

[Prog8 source](https://raw.githubusercontent.com/wiki/oodler577/x16-emulator/x16net-ping.p8)
uses the standalone library at $8000, 115200/8N1 and UART $9FE0. The demo
pauses half a second between exchanges at normal emulator speed. All network
poll loops have bounds; a wrong server or missing reply prints a failure.
Build with Prog8 14.0-BETA3 and 64tass:

```sh
prog8c -target cx16 -srcdirs /path/to/x16net/prog8 x16net-ping.p8
```

Tested on the Linux VM with the released emulator: ten exact numbered requests
and replies, verified by both the guest and Python server. Real-card testing is
separate. Sources may be reused under the fork's BSD 2-Clause license.
Reference credits: David Murray's ROMTERM and
[TexElec's Commander X16 Serial & ESP32 Network Card](https://texelec.com/product/commander-x16-serial-network-card/).
