# Networking troubleshooting

## The emulator rejects -serialcard

You are probably running the normal upstream executable or an older build.
Download the **serial-network** preview from this fork's Releases page and run
that executable. Check the full path if another x16emu is on your PATH.

## Windows says a DLL is missing

Preview 0.1.0 omitted `libz-1.dll`; a message naming that file is a packaging
bug. Download **serial-network-v0.1.1 or later** and extract the complete Windows
ZIP into a fresh folder. Add your compatible `rom.bin` and ROMTERM.PRG.
Keep all supplied DLLs beside x16emu.exe. Installing MSYS2 is not required.
Do not rename zlib1.dll to libz-1.dll; use the correctly bundled runtime.

## ROMTERM finds no card, or ATI gives no response

1. Confirm the launch command includes -serialcard.
2. Select $9FE0, 115200, 8N1 and RTS/CTS.
3. Use ASCII mode and start with local echo off.
4. Restart the emulator to return the virtual modem to its initial state.
5. Try the [BASIC modem probe](BASIC-Examples) to isolate UART setup from ROMTERM.

$9FE8 is not the network port. It represents an unattached second UART.

## I expected a Zimodem version banner

The emulator should identify **X16 host TCP modem (Zimodem-compatible subset)**.
It does not run ESP32 firmware, so it has no installed Zimodem version, Wi-Fi
configuration menu or firmware updater.

## ATI works but the echo connection fails

ATI proves local communication only. Start host-echo-server.py on the same
computer as the emulator and check its listening message. Dial exactly:

```text
ATD"127.0.0.1:2323"
```

Use straight quotes. A server running on a remote Linux VM is not reached via
127.0.0.1 from a Windows emulator; use that server's reachable address instead.
If you changed the server's port, change the dial command too.

In verbose mode a refused dial returns NO ANSWER. Quiet clients suppress modem
messages and use carrier status or a bounded timeout instead.

## Characters appear twice

Turn ROMTERM's local echo off. Command-mode modem echo and server echo are
separate from ROMTERM's local echo.

## The connection works, but +++ or ATH does not disconnect

After CONNECT the UART carries stream data. +++ and ATH are sent to the remote
peer as data. For the manual ROMTERM test, close the emulator when done. Programs
use DTR deassertion; the BASIC and Prog8 TCP examples show that path.

## A sample times out

Run the first manual tests at the default emulator clock without -warp. These
small examples count polls, so warp changes their wall-clock timeout. Confirm
the correct server is running, then restart and try again.

For the Prog8 library sample, also check that x16net.bin is in the emulator's
host-filesystem root and that the program reserves RAM beginning at $8000.

## Can I use HTTPS or arbitrary Telnet BBS commands?

This preview implements raw TCP and a limited modem command set. It does not
implement TLS/HTTPS, Telnet negotiation, SSH, UDP, AT&G file fetching or inbound
listeners. A raw-TCP service or the local echo server is the appropriate first
test. Physical ESP32 firmware behavior must be tested separately on real hardware.
