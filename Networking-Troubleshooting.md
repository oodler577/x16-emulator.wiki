# Networking troubleshooting

## The emulator rejects -serialcard

You are probably running the normal upstream executable or an older build.
Download the **serial-network** preview from this fork's Releases page and run
that executable. Check the full path if another x16emu is on your PATH.

## Windows says a DLL is missing

Preview 0.1.0 omitted `libz-1.dll`; a message naming that file is a packaging
bug. Download **serial-network-v0.2.0 or later** and extract the complete Windows
ZIP into a fresh folder. Add your compatible `rom.bin` and ROMTERM.PRG.
Keep all supplied DLLs beside x16emu.exe. Installing MSYS2 is not required.
Do not rename zlib1.dll to libz-1.dll; use the correctly bundled runtime.

## ROMTERM finds no card, or ATI gives no response

1. Confirm the launch command includes -serialcard.
2. Select $9FE0, 115200, 8N1 and RTS/CTS.
3. Use ASCII mode and start with local echo off.
4. Restart the emulator to return the virtual modem to its initial state.
5. Try the [BASIC modem probe](BASIC-Examples) to isolate UART setup from ROMTERM.

$9FE8 is the second UART, optionally attached with `-serial2-device` or `-serial2`.
The modem command interpreter is on $9FE0.

## I expected a Zimodem version banner

The emulator identifies **X16 host TCP modem - Zimodem command bridge 0.2**.
Its Wi-Fi configuration menu is explicitly a **MOCK**, using the host bridge.
It does not run an ESP32 firmware image or provide a firmware updater.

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

In preview 0.2.0, pause one second before and after `+++`. Then issue `ATH`,
or `ATC` for connection information. Unguarded plus signs remain stream data.
Older previews do not recognize the escape sequence. Programs may still use
DTR deassertion; the BASIC and Prog8 TCP examples show that path.

## A sample times out

Run the first manual tests at the default emulator clock without -warp. These
small examples count polls, so warp changes their wall-clock timeout. Confirm
the correct server is running, then restart and try again.

For the Prog8 library sample, also check that x16net.bin is in the emulator's
host-filesystem root and that the program reserves RAM beginning at $8000.

## TLS or SSH returns NO ANSWER

TLS verifies certificates and hostnames. Keep `curl-ca-bundle.crt` beside the
Windows executable, or set `X16_SERIAL_CA_FILE` for a private/test CA.
SSH requires the server's verified key in an OpenSSH `known_hosts` file; set
`X16_SERIAL_KNOWN_HOSTS` when it is not at the normal user location. See
[Extended networking](Extended-Networking) for commands and authentication.

## A different computer cannot reach my guest listener

Listeners default to **127.0.0.1**. Set `X16_SERIAL_BIND` to the desired host
interface before starting the emulator, and allow the port through the host
firewall. Start the listener with `ATAport`; use `ATA` to answer or enable S0
auto-answer. Only one connection is active at a time.

## Gopher cannot load x16net.bin

Keep the bundled `x16net.bin` and `x16net-gopher.prg` together and use the
`start-gopher` launcher, which sets the host filesystem root. The filename is
**x16net.bin**, not x16lib.bin. See [Gopher demo](Gopher-Demo) for its limits.
