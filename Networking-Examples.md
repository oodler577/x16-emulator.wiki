# Sample networking programs

Start the emulator with **-serialcard** before running any sample. Use the
default **$9FE0** UART and restart the emulator between different programs.

| Language | Modem communication check | Actual TCP echo test |
|---|---|---|
| Prog8 | [Small UART probe](Prog8-Examples) | [Pure x16net binding client](Prog8-Examples) |
| BASIC | [Paste or load an ASCII listing](BASIC-Examples) | [BASIC TCP echo listing](BASIC-Examples) |
| 65C02 assembly | [Build and run the UART probe](Assembly-Example) | Dialing and DTR register notes on the same page |

The modem probes initialize 115200/8N1/RTS-CTS, issue ATI, and show the bridge's
identification. The TCP clients connect to the same
[local echo server used with ROMTERM](ROMTERM-Manual-Test), verify the echoed
text, and disconnect.

Source and compiled Prog8/assembly PRGs are linked from the individual pages.
The BASIC listings use -bas, not -prg, because they are plain ASCII source.
The examples were checked against the released Linux emulator with R49 ROM.
Windows and Linux emulator TCP paths also have automated native tests.

These small demonstrations have bounded waits. They are setup checks, not
general HTTP or Gopher clients. Payloads are ASCII in the text examples; the
transport itself also supports binary data.

Reference credits: **David Murray's ROMTERM** and **TexElec's**
[Commander X16 Serial & ESP32 Network Card](https://texelec.com/product/commander-x16-serial-network-card/).
The original ROMTERM program remains available from that page. These independent
example sources may be reused under the fork's
[BSD 2-Clause license](https://github.com/oodler577/x16-emulator/blob/serial-network/LICENSE).

Try the [X16 PING / Python PONG demo](Ping-Pong-Demo) for ten numbered request/reply exchanges using pure x16net bindings.

## Gopher browser

The [bundled Gopher demo](Gopher-Demo) uses the pure x16net Prog8 bindings for
menus, text, search and binary downloads. No separate Python server is needed
when browsing a reachable public Gopher service.
