# Set up emulator networking

Use a **serial-network preview release** from
[oodler577/x16-emulator](https://github.com/oodler577/x16-emulator/releases).
The ordinary upstream emulator and this fork's unchanged master branch do not
include this feature. The preview implements raw TCP through a modem-command
subset; it does not execute ESP32 firmware.

## Windows x86-64

1. Download **x16emu-serial-network-windows-x86_64.zip** from preview **0.1.1 or later** (0.1.0 omitted a required runtime DLL).
2. Extract the complete ZIP into a new folder. Keep its runtime DLLs beside
   x16emu.exe.
3. Copy your compatible **rom.bin** into that folder. The archive does not
   include an X16 ROM; the examples here were checked with R49.
4. Double-click **start-serial-network.bat**.

From PowerShell in that folder, the equivalent command is:

```powershell
.\x16emu.exe -rom rom.bin -serialcard
```

There is no need to install MSYS2 or a compiler just to run the release.

## Linux x86-64

Download **x16emu-serial-network-linux-x86_64.tar.gz** and extract it into its own
folder. This build targets Ubuntu 24.04-compatible x86-64 systems. Install SDL2
if needed:

```sh
sudo apt install libsdl2-2.0-0
tar -xzf x16emu-serial-network-linux-x86_64.tar.gz -C /path/to/new-folder
cd /path/to/new-folder
cp /path/to/your/rom.bin .
./start-serial-network.sh
```

The direct command is:

```sh
./x16emu -rom rom.bin -serialcard
```

If an extraction tool discarded executable permissions:

```sh
chmod +x x16emu start-serial-network.sh
```

## Settings for the first test

| Setting | Value |
|---|---|
| Card option | -serialcard |
| Modem/network UART | $9FE0 |
| Second UART | $9FE8; unattached except for local loopback |
| UART baud | 115200 |
| Baud divisor | 8 |
| Framing | 8 data bits, no parity, 1 stop bit |
| Flow control | RTS/CTS |
| Terminal text mode | ASCII |
| Initial emulator clock | Default; leave -warp off for manual testing |

Networking is disabled unless -serialcard is present. Start with the default
address. An alternate slot can be selected with -serialcard 9fc0, but all guest
software must then use that base. Avoid overlapping the MIDI card or emulator
registers.

## Which computer supplies networking?

The host running the emulator supplies DNS and TCP. When you run the Windows
emulator on your PC, **127.0.0.1 means that Windows PC**, not the Linux development
VM. Run the echo server on the same computer for the simplest test.

No Wi-Fi SSID, password, AT+CONFIG, NAT adapter, or VM bridge setup is involved.
Continue with the [ROMTERM manual test](ROMTERM-Manual-Test).
