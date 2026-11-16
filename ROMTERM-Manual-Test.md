# Manually test networking with ROMTERM

This procedure first checks UART communication, then a real TCP connection to
a server on the host computer.

## 1. Get ROMTERM

Download **ROMTERM.ZIP** from
[TexElec's Commander X16 Serial & ESP32 Network Card page](https://texelec.com/product/commander-x16-serial-network-card/).
Extract **ROMTERM.PRG**. ROMTERM was written by **David Murray**; it is not
bundled with this emulator release.

Start the emulator with the card enabled and ROMTERM loaded:

```powershell
.\x16emu.exe -rom rom.bin -serialcard -prg ROMTERM.PRG -run
```

Linux:

```sh
./x16emu -rom rom.bin -serialcard -prg /path/to/ROMTERM.PRG -run
```

The included launcher also accepts -prg ROMTERM.PRG -run as additional arguments.

## 2. Configure ROMTERM

ROMTERM opens its configuration screen and probes for UARTs. Use:

* **$9FE0** for the modem/network port; **$9FE8** is the second UART.
* **115200**, **RTS/CTS**, and **ASCII**.
* Local echo **off** initially.

Accept the settings with Enter. If settings need changing later, ROMTERM's
configuration shortcut is **Alt-T**.

Type the following and press Enter:

```text
ATI
```

Expected identification:

```text
X16 host TCP modem - Zimodem command bridge 0.2
MOCK Wi-Fi; networking uses the host connection
OK
```

This is the emulator's bridge identification, not an ESP32/Zimodem firmware
version. ATI verifies the UART and modem parser, but does not by itself prove
a TCP connection.

## 3. Start a local echo server

Save [host-echo-server.py](https://raw.githubusercontent.com/wiki/oodler577/x16-emulator/host-echo-server.py)
on the **same computer that runs the emulator**.

Windows, in another terminal:

```powershell
py -3 host-echo-server.py
```

Linux:

```sh
python3 host-echo-server.py
```

It listens only on **127.0.0.1:2323** and prints each received byte sequence.
If that port is already occupied, change 2323 in the script and in the dial
command below to another unused port.

## 4. Connect from ROMTERM

At the terminal, type this command using straight double quotes:

```text
ATD"127.0.0.1:2323"
```

Press Enter. Expect:

```text
CONNECT
HOST ECHO READY
```

Type **HELLO FROM ROMTERM** and press Enter. The text should return from the host
echo server. Its console should also show received bytes, for example
b'HELLO FROM ROMTERM' or several smaller chunks.

The bytes may arrive a few characters at a time; TCP does not preserve the
boundaries of keyboard input or writes. With ROMTERM local echo off, the text
you see is the server's reply.

To finish this manual session, close the emulator and stop the server with
Ctrl-C. Restart the emulator before trying another example.

## Additional commands in preview 0.2.0

* Use `ATD"host:port"` for raw TCP and `ATDT"host:port"` for Telnet negotiation.
* `AT+CONFIG` identifies its Wi-Fi setup as a **MOCK** using the host bridge.
* Pause one second, send `+++`, then pause one second to return to command mode.
  `ATC` shows connection information, `ATH` disconnects, and `ATO` resumes.
* Programs can still disconnect by dropping DTR.
* TLS, SSH, AT&G downloads, incoming calls and second-UART attachments are
  described in [Extended networking](Extended-Networking). UDP is a separately
  documented emulator extension. Firmware updates are not emulated.

The prior preview's ROMTERM path was manually exercised on Windows with a local
TCP echo server. New protocol behavior is tested with local native fixtures on
Linux and Windows; physical-card validation remains separate.
